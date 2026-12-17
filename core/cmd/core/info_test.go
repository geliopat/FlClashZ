//go:build !android

package main

import (
	"bytes"
	"encoding/json"
	"runtime"
	"testing"
)

func TestCoreInfoContract(t *testing.T) {
	var buf bytes.Buffer
	if err := writeCoreInfo(&buf); err != nil {
		t.Fatal(err)
	}
	var got coreInfo
	if err := json.Unmarshal(buf.Bytes(), &got); err != nil {
		t.Fatal(err)
	}
	if got.Product != "FlClashZ-core" || got.IPCRevision != IPCRevision ||
		got.OS != runtime.GOOS || got.Arch != runtime.GOARCH ||
		got.Version != releaseVersion || got.EngineRevision != engineRevision ||
		got.HostRevision != hostRevision {
		t.Fatalf("unexpected core info: %+v", got)
	}
}

func TestBundledCoreIdentityIsNotStandaloneRelease(t *testing.T) {
	oldRelease, oldEngine := releaseVersion, engineRevision
	defer func() { releaseVersion, engineRevision = oldRelease, oldEngine }()
	for _, tc := range []struct {
		version, engine, bundled string
	}{
		{"", "60e54c2047e0fc8cc08940189ded5b5842fa8d5b", "v1.19.34-z.5"},
		{"", "a8705078b99bcf60cbf4db283a19b5f3a836016b", "v1.19.35-z.1"},
		{"", "unknown", ""},
		{"v1.19.34-z.5", "60e54c2047e0fc8cc08940189ded5b5842fa8d5b", ""},
		{"v1.19.35-z.1", "a8705078b99bcf60cbf4db283a19b5f3a836016b", ""},
	} {
		releaseVersion, engineRevision = tc.version, tc.engine
		var buf bytes.Buffer
		if err := writeCoreInfo(&buf); err != nil { t.Fatal(err) }
		var got coreInfo
		if err := json.Unmarshal(buf.Bytes(), &got); err != nil { t.Fatal(err) }
		if got.Version != tc.version || got.BundledVersion != tc.bundled {
			t.Fatalf("unexpected identity for %+v: %+v", tc, got)
		}
	}
}
