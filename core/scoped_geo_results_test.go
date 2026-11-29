package core

import (
	"strconv"
	"testing"
)

func TestScopedGeoResultRecoveryAndBoundedEviction(t *testing.T) {
	s := scopedGeoResultStore{items: make(map[string]scopedGeoResult)}
	active := ScopedGeoUpdateParams{Scope: geoScopeOriginal, Type: "MMDB", URL: "https://example.invalid/a", RequestID: "active"}
	if err := s.begin(active); err != nil {
		t.Fatal(err)
	}
	if err := s.begin(active); err == nil {
		t.Fatal("duplicate request ID accepted")
	}
	for i := 0; i < scopedGeoResultLimit+2; i++ {
		params := ScopedGeoUpdateParams{Scope: geoScopeProfile, ProfileID: 7, Type: "GEOIP", RequestID: strconv.Itoa(i)}
		if err := s.begin(params); err != nil {
			t.Fatal(err)
		}
		if got := s.get(params); got == nil || !got.Updating {
			t.Fatal("accepted request not recoverable")
		}
		status := ScopedGeoUpdateStatus{Scope: params.Scope, ProfileID: params.ProfileID, RequestID: params.RequestID,
			GeoUpdateStatus: GeoUpdateStatus{Type: params.Type, Skipped: true}, Pending: true}
		s.finish(params, status)
		if got := s.get(params); got == nil || *got != status {
			t.Fatalf("lost completion: %+v", got)
		}
	}
	if len(s.items) != scopedGeoResultLimit {
		t.Fatalf("unbounded store: %d", len(s.items))
	}
	if got := s.get(active); got == nil || !got.Updating {
		t.Fatal("active request evicted")
	}
	other := active
	other.URL = "https://example.invalid/b"
	if s.get(other) != nil {
		t.Fatal("foreign source retrieved a result")
	}
}
