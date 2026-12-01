package core

import (
	"os"
	"path/filepath"
	"runtime"
	"slices"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/config"
)

const orderedProfile = `x-selector: &selector {type: select}
proxies:
  - {name: raw-node, type: direct}
proxy-groups:
  - {<<: *selector, name: Entry, proxies: [Leaf, Hidden]}
  - {<<: *selector, name: Hidden, proxies: [Leaf], hidden: true}
  - {<<: *selector, name: Leaf, include-all: true}
rules: ["MATCH,Entry"]
`

func TestProfileGroupOrderIsCapturedBeforeDependencySorting(t *testing.T) {
	raw, err := unmarshalRawConfig([]byte(orderedProfile))
	if err != nil {
		t.Fatal(err)
	}
	snapshot := captureProxyOrder(raw)
	if _, err = config.ParseRawConfig(raw); err != nil {
		t.Fatal(err)
	}
	if got, want := declaredNames(raw.ProxyGroup), []string{"Leaf", "Hidden", "Entry"}; !slices.Equal(got, want) {
		t.Fatalf("Mihomo dependency order = %v, want %v", got, want)
	}
	if got, want := snapshot.groups, []string{"Entry", "Hidden", "Leaf"}; !slices.Equal(got, want) {
		t.Errorf("saved group declaration order = %v, want %v", got, want)
	}
	if got, want := snapshot.proxies, []string{"raw-node"}; !slices.Equal(got, want) {
		t.Errorf("saved proxy order = %v, want %v", got, want)
	}
}

func TestWindowsAppliedProxyGroupOrderSurvivesRefreshAndRejection(t *testing.T) {
	if runtime.GOOS != "windows" {
		t.Skip("Windows preserves the applied profile when its replacement fails")
	}
	runningApplies(t)
	withCurrentConfig(t, nil)
	withTunnelProviders(t, nil, nil)
	previousOrder := proxyOrder.profileProxyOrder
	t.Cleanup(func() { publishProxyOrder(previousOrder) })
	publishProxyOrder(profileProxyOrder{})

	source := writeBaseProfile(t, orderedProfile)
	params := defaultSetupParams()
	params.Base = &SetupBase{Path: source, Overlay: "rules: [\"DOMAIN,example.test,DIRECT\"]"}

	checkAppliedOrder := func(groups []string) {
		t.Helper()
		data := handleGetProxies()
		if want := append([]string{"GLOBAL"}, groups...); !slices.Equal(data.All, want) {
			t.Errorf("IPC group order = %v, want %v", data.All, want)
		}
		if got, want := profileProxyNames(), append([]string{"raw-node"}, groups...); !slices.Equal(got, want) {
			t.Errorf("legacy proxy names = %v, want %v", got, want)
		}
		if slices.Contains(groups, "Hidden") {
			if hidden, ok := data.Proxies["Hidden"].(map[string]any); !ok || hidden["hidden"] != true {
				t.Errorf("hidden group metadata = %v", data.Proxies["Hidden"])
			}
		}
	}
	initial := []string{"Entry", "Hidden", "Leaf"}
	if err := applyConfig(params); err != nil {
		t.Fatal(err)
	}
	checkAppliedOrder(initial)

	// An invalid profile must not publish the captured order, even after the
	// sorter has inspected it and detected the cycle.
	invalid := strings.Replace(orderedProfile, "include-all: true", "proxies: [Entry]", 1)
	invalid = strings.ReplaceAll(invalid, "Hidden", "Rejected")
	if err := os.WriteFile(source, []byte(invalid), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := applyConfig(params); err == nil {
		t.Fatal("accepted a cyclic replacement")
	}
	checkAppliedOrder(initial)

	updated := strings.ReplaceAll(orderedProfile, ", Hidden", "")
	updated = strings.Replace(updated, "name: Hidden, proxies: [Leaf], hidden: true", "name: New, proxies: [Leaf]", 1)
	if err := os.WriteFile(source, []byte(updated), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := applyConfig(params); err != nil {
		t.Fatal(err)
	}
	checkAppliedOrder([]string{"Entry", "New", "Leaf"})

	// Recreate the order by reading the saved, merged config as a fresh
	// instance does. The original slice is never persisted as a separate file.
	publishProxyOrder(profileProxyOrder{})
	params.Base = nil
	if err := applyConfig(params); err != nil {
		t.Fatalf("reload %s: %v", filepath.Base(runningConfigPath()), err)
	}
	checkAppliedOrder([]string{"Entry", "New", "Leaf"})
}

func TestPreparingProfileDoesNotPublishGroupOrder(t *testing.T) {
	path := writeBaseProfile(t, orderedProfile)
	previous := proxyOrder.profileProxyOrder
	t.Cleanup(func() { publishProxyOrder(previous) })
	publishProxyOrder(profileProxyOrder{groups: []string{"Applied"}})
	profile, err := loadConfigPrepared(path, nil)
	if err != nil {
		t.Fatal(err)
	}
	if want := []string{"Entry", "Hidden", "Leaf"}; !slices.Equal(profile.order.groups, want) {
		t.Errorf("prepared group order = %v, want %v", profile.order.groups, want)
	}
	if got := profileGroupOrder(); !slices.Equal(got, []string{"Applied"}) {
		t.Errorf("prepared profile replaced the applied order with %v", got)
	}
}
