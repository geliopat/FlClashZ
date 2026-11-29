package core

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

func TestScopedGeoTargetSeparatesOriginalAndPrivate(t *testing.T) {
	identity := &geoScopeIdentity{profileID: 7, mode: true, private: constant.ProfileGeoSources{
		GeoIP: "https://profile.invalid/ip", MMDB: "https://profile.invalid/unused",
	}}
	private := func(kind constant.GeoDataKind) (string, bool) {
		if kind != constant.GeoDataIP { t.Fatal("unexpected private kind") }
		return "private", true
	}
	original := func(kind constant.GeoDataKind) (string, error) { return "original", nil }
	p, u, _, err := resolveScopedGeoTarget(ScopedGeoUpdateParams{Scope: geoScopeOriginal,
		Type: "GEOIP", URL: "https://client.invalid/ip"}, identity, private, original)
	if err != nil || p != "original" || u != "https://client.invalid/ip" {
		t.Fatalf("original: %s %s %v", p, u, err)
	}
	p, u, _, err = resolveScopedGeoTarget(ScopedGeoUpdateParams{Scope: geoScopeProfile,
		Type: "GEOIP", ProfileID: 7}, identity, private, original)
	if err != nil || p != "private" || u != "https://profile.invalid/ip" {
		t.Fatalf("private: %s %s %v", p, u, err)
	}
}

func TestScopedGeoTargetRejectsInactiveInheritedAndForeignRequests(t *testing.T) {
	identity := &geoScopeIdentity{profileID: 7, mode: false, private: constant.ProfileGeoSources{
		GeoIP: "https://profile.invalid/inactive", MMDB: "https://profile.invalid/ip",
	}}
	private := func(constant.GeoDataKind) (string, bool) { t.Fatal("unexpected private access"); return "", false }
	original := func(constant.GeoDataKind) (string, error) { t.Fatal("unexpected original access"); return "", nil }
	for _, request := range []ScopedGeoUpdateParams{
		{Scope: geoScopeProfile, Type: "GEOIP", ProfileID: 7},
		{Scope: geoScopeProfile, Type: "GEOSITE", ProfileID: 7},
		{Scope: geoScopeProfile, Type: "MMDB", ProfileID: 8},
		{Scope: geoScopeProfile, Type: "MMDB", ProfileID: 7, URL: "https://override.invalid"},
		{Scope: geoScopeOriginal, Type: "MMDB", ProfileID: 7, URL: "https://client.invalid"},
		{Scope: geoScopeOriginal, Type: "MMDB", URL: "file:///database"},
		{Scope: "unknown", Type: "MMDB"},
	} {
		if _, _, _, err := resolveScopedGeoTarget(request, identity, private, original); err == nil {
			t.Fatalf("accepted invalid request: %+v", request)
		}
	}
}

func TestScopedGeoCheckKeysSeparateOwnership(t *testing.T) {
	keys := map[string]bool{}
	for _, request := range []ScopedGeoUpdateParams{
		{Scope: geoScopeOriginal, Type: "GEOIP"},
		{Scope: geoScopeProfile, Type: "GEOIP", ProfileID: 1},
		{Scope: geoScopeProfile, Type: "GEOIP", ProfileID: 2},
		{Scope: geoScopeProfile, Type: "MMDB", ProfileID: 1},
	} {
		key := scopedGeoCheckKey(request)
		if keys[key] { t.Fatal("check state collision") }
		keys[key] = true
	}
}

func TestScopedGeoDownloadDoesNotStartAfterCancellation(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	resource := geoResource{update: func() error {
		t.Fatal("canceled update started")
		return nil
	}}
	if err := resource.runContext(ctx); !errors.Is(err, context.Canceled) {
		t.Fatalf("expected cancellation: %v", err)
	}
}

func TestScopedGeoTimerCancellationDoesNotCancelSession(t *testing.T) {
	session, cancelSession := context.WithCancel(context.Background())
	defer cancelSession()
	timer, cancelTimer := context.WithCancel(context.Background())
	cancelTimer()
	path := filepath.Join(t.TempDir(), "GeoIP.dat")
	job := scopedGeoJob{
		ctx: session,
		params: ScopedGeoUpdateParams{Scope: geoScopeProfile, ProfileID: 91, Type: "GEOIP"},
		resource: geoResource{
			path: func() string { return path },
			url: func() string { return "https://unused.invalid/geo" },
		},
		install: func(context.Context, []byte) error {
			t.Fatal("canceled timer installed a database")
			return nil
		},
	}
	if err := runScopedGeoTimerJob(timer, job); !errors.Is(err, context.Canceled) {
		t.Fatalf("timer error = %v; want cancellation", err)
	}
	if session.Err() != nil {
		t.Fatal("timer cancellation canceled the native session")
	}
}

func TestScopedGeoTimerCancelsInFlightDownload(t *testing.T) {
	started := make(chan struct{}, 1)
	release := make(chan struct{})
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		started <- struct{}{}
		select {
		case <-r.Context().Done():
		case <-release:
		}
	}))
	defer server.Close()
	defer close(release)
	session, cancelSession := context.WithCancel(context.Background())
	defer cancelSession()
	timer, cancelTimer := context.WithCancel(context.Background())
	defer cancelTimer()
	path := filepath.Join(t.TempDir(), "GeoIP.dat")
	job := scopedGeoJob{
		ctx: session,
		params: ScopedGeoUpdateParams{Scope: geoScopeProfile, ProfileID: 92, Type: "GEOIP"},
		resource: geoResource{
			path: func() string { return path },
			url: func() string { return server.URL },
		},
		install: func(context.Context, []byte) error {
			return errors.New("unexpected installation")
		},
	}
	done := make(chan error, 1)
	go func() { done <- runScopedGeoTimerJob(timer, job) }()
	select {
	case <-started:
	case err := <-done:
		t.Fatalf("download exited before the request: %v", err)
	case <-time.After(5 * time.Second):
		t.Fatal("download did not start")
	}
	cancelTimer()
	select {
	case err := <-done:
		if !errors.Is(err, context.Canceled) {
			t.Fatalf("timer error = %v; want cancellation", err)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("canceled download did not return")
	}
	if session.Err() != nil {
		t.Fatal("timer cancellation canceled the native session")
	}
}

func TestExplicitScopedGeoRequestRequiresCorrelationID(t *testing.T) {
	for _, id := range []string{"", " ", strings.Repeat("x", 129)} {
		if err := validateExplicitScopedGeoRequest(ScopedGeoUpdateParams{RequestID: id}); err == nil {
			t.Fatalf("invalid request ID accepted: %q", id)
		}
	}
	if err := validateExplicitScopedGeoRequest(ScopedGeoUpdateParams{RequestID: "client-1"}); err != nil {
		t.Fatal(err)
	}
}

func TestScopedPeriodicChecksDoNotDuplicateInitialSelection(t *testing.T) {
	now := time.Now()
	admitted := now.Add(-time.Minute)
	interval := time.Hour
	source := "https://example.invalid/geo"
	if scopedPeriodicCheckDue(now, admitted, time.Time{}, geoCheck{}, source, interval) {
		t.Fatal("native timer duplicated initial client check")
	}
	if !scopedPeriodicCheckDue(admitted.Add(interval), admitted, time.Time{}, geoCheck{}, source, interval) {
		t.Fatal("native timer never became due without an initial client check")
	}
	if scopedPeriodicCheckDue(now, admitted, time.Time{}, geoCheck{url: source, at: now, ok: true}, source, interval) {
		t.Fatal("native timer repeated a completed explicit check")
	}
	if !scopedPeriodicCheckDue(now, admitted, time.Time{}, geoCheck{url: source, at: now.Add(-5*time.Minute), ok: false}, source, interval) {
		t.Fatal("failed explicit check did not permit periodic retry")
	}
}

func TestScopedGeoPanicSettlesAcceptedRequest(t *testing.T) {
	params := ScopedGeoUpdateParams{Scope: geoScopeProfile, ProfileID: 93, Type: "GEOIP", RequestID: "panic-regression"}
	if err := scopedGeoResults.begin(params); err != nil { t.Fatal(err) }
	job := scopedGeoJob{ctx: context.Background(), params: params,
		resource: geoResource{path: func() string { panic("test") }}}
	func() {
		defer func() {
			if recover() == nil { t.Fatal("panic was suppressed") }
		}()
		_ = runScopedGeoJob(job)
	}()
	status := scopedGeoResults.get(params)
	if status == nil || status.Updating || status.Error == "" {
		t.Fatalf("interrupted request did not settle: %+v", status)
	}
}
