package core

import (
	"errors"
	"testing"

	"github.com/metacubex/mihomo/config"
)

func TestGeoScopeAdmissionUsesActualModeAndExplicitSources(t *testing.T) {
	raw := config.DefaultRawConfig()
	raw.GeodataMode = true
	raw.GeoXUrl.GeoIp = "https://example.invalid/ip"
	params := &ProfileGeoSetup{ProfileID: 42, Sources: config.RawGeoXUrl{
		GeoIp: raw.GeoXUrl.GeoIp, Mmdb: "https://example.invalid/inactive",
	}}
	var state geoScopeAdmission
	calls := 0
	configure := func(identity geoScopeIdentity) error {
		calls++
		if !identity.mode || identity.profileID != 42 || identity.private.GeoIP != raw.GeoXUrl.GeoIp ||
			identity.private.MMDB != "" || identity.private.GeoSite != "" || identity.private.ASN != "" {
			t.Fatalf("incorrect identity: %+v", identity)
		}
		return nil
	}
	if err := state.prepare(params, raw, configure); err != nil {
		t.Fatal(err)
	}
	raw.GeoXUrl.Mmdb = "https://example.invalid/unused"
	if err := state.prepare(params, raw, configure); err != nil || calls != 1 {
		t.Fatalf("same scope should not be reconfigured: %v, %d", err, calls)
	}
}

func TestGeoScopeAdmissionRejectsChangesBeforeConfigure(t *testing.T) {
	raw := config.DefaultRawConfig()
	params := &ProfileGeoSetup{ProfileID: 1}
	var state geoScopeAdmission
	if err := state.prepare(params, raw, func(geoScopeIdentity) error { return nil }); err != nil {
		t.Fatal(err)
	}
	configure := func(geoScopeIdentity) error {
		t.Fatal("replacement tried to configure the running process")
		return nil
	}
	assertRestart := func(err error) {
		t.Helper()
		var method *MethodError
		if !errors.As(err, &method) || method.Code != "geo_scope_restart_required" {
			t.Fatalf("expected restart error, got %v", err)
		}
	}
	assertRestart(state.prepare(nil, raw, configure))
	assertRestart(state.prepare(&ProfileGeoSetup{ProfileID: 2}, raw, configure))
	raw.GeodataMode = !raw.GeodataMode
	assertRestart(state.prepare(params, raw, configure))
	raw.GeodataMode = !raw.GeodataMode
	raw.GeoXUrl.GeoSite = "https://example.invalid/new"
	assertRestart(state.prepare(params, raw, configure))
}

func TestGeoScopeAdmissionRejectsMismatchedExplicitURL(t *testing.T) {
	raw := config.DefaultRawConfig()
	var state geoScopeAdmission
	err := state.prepare(&ProfileGeoSetup{ProfileID: 1, Sources: config.RawGeoXUrl{
		GeoSite: "https://example.invalid/not-applied",
	}}, raw, func(geoScopeIdentity) error {
		t.Fatal("mismatched source reached path initialization")
		return nil
	})
	if err == nil || state.started {
		t.Fatal("mismatched scope was admitted")
	}
}

func TestGeoScopeAdmissionCannotUpgradeLegacyProcess(t *testing.T) {
	raw := config.DefaultRawConfig()
	var state geoScopeAdmission
	configure := func(geoScopeIdentity) error {
		t.Fatal("legacy process attempted to acquire private paths")
		return nil
	}
	if err := state.prepare(nil, raw, configure); err != nil {
		t.Fatal(err)
	}
	var method *MethodError
	if err := state.prepare(&ProfileGeoSetup{ProfileID: 1}, raw, configure); !errors.As(err, &method) || method.Code != "geo_scope_restart_required" {
		t.Fatalf("expected restart: %v", err)
	}
}

func TestGeoScopeAdmissionCanRetryFailedPreparation(t *testing.T) {
	var state geoScopeAdmission
	raw := config.DefaultRawConfig()
	params := &ProfileGeoSetup{ProfileID: 1}
	if err := state.prepare(params, raw, func(geoScopeIdentity) error { return errors.New("blocked") }); err == nil || state.started {
		t.Fatal("failed preparation became permanent")
	}
	if err := state.prepare(params, raw, func(geoScopeIdentity) error { return nil }); err != nil || !state.started {
		t.Fatalf("retry failed: %v", err)
	}
}

func TestGeoScopeAdmissionRejectsInvalidActiveExplicitURL(t *testing.T) {
	for _, source := range []string{" ", "file:///invalid", "https://"} {
		raw := config.DefaultRawConfig()
		raw.GeoXUrl.GeoSite = source
		var state geoScopeAdmission
		err := state.prepare(&ProfileGeoSetup{ProfileID: 7, Sources: config.RawGeoXUrl{
			GeoSite: source,
		}}, raw, func(geoScopeIdentity) error {
			t.Fatal("invalid URL reached scope configuration")
			return nil
		})
		if err == nil || state.started {
			t.Fatalf("invalid source admitted: %q", source)
		}
	}
}
