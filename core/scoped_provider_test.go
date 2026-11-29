package core

import "testing"

func TestScopedProviderIdentityRejectsStaleOrDifferentProvider(t *testing.T) {
	view := &ExternalProvider{Name: "same", Type: "Proxy", Path: "cache.yaml"}
	request := ScopedProviderRequest{Name: view.Name, Type: view.Type, Path: view.Path, ScopeToken: "process:1:2"}
	if !scopedProviderMatches(request, request.ScopeToken, view) {
		t.Fatal("current snapshot refused")
	}
	if scopedProviderMatches(request, "process:1:3", view) ||
		scopedProviderMatches(request, "other:1:2", view) ||
		scopedProviderMatches(request, "", view) {
		t.Fatal("stale configuration admitted")
	}
	for _, changed := range []*ExternalProvider{
		{Name: "same", Type: "Rule", Path: "cache.yaml"},
		{Name: "same", Type: "Proxy", Path: "other.yaml"},
		{Name: "different", Type: "Proxy", Path: "cache.yaml"},
		nil,
	} {
		if scopedProviderMatches(request, request.ScopeToken, changed) {
			t.Fatal("different provider admitted")
		}
	}
}
