package core

import (
	"os"
	"path/filepath"
	"testing"
)

func TestDeletedGeoProfileCleanupIsExplicitAndDeferred(t *testing.T) {
	home := t.TempDir()
	root := filepath.Join(home, "profiles", "geodata")
	for _, name := range []string{"1", "2", "3"} {
		providerPath := filepath.Join(home, "profiles", "providers", name)
		if err := os.MkdirAll(providerPath, 0o755); err != nil { t.Fatal(err) }
		if err := os.WriteFile(filepath.Join(providerPath, "cache.yaml"), []byte("provider"), 0o600); err != nil { t.Fatal(err) }
		path := filepath.Join(root, name)
		if err := os.MkdirAll(path, 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(filepath.Join(path, "ASN.mmdb.pending"), []byte("database"), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	for _, name := range []string{"1", "2"} {
		if err := os.WriteFile(filepath.Join(root, geoDeleteMarkerPrefix+name), nil, 0o600); err != nil {
			t.Fatal(err)
		}
	}
	if err := os.WriteFile(filepath.Join(home, "ASN.mmdb"), []byte("original"), 0o600); err != nil {
		t.Fatal(err)
	}
	active := &geoScopeIdentity{profileID: 1}
	if err := cleanupDeletedGeoProfile(home, 1, active); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(root, "1")); err != nil {
		t.Fatal("active profile removed", err)
	}
	if _, err := os.Stat(filepath.Join(home, "profiles", "providers", "1")); err != nil {
		t.Fatal("active provider cache removed", err)
	}
	if err := cleanupDeletedGeoProfile(home, 2, active); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(root, "2")); !os.IsNotExist(err) {
		t.Fatal("inactive deleted profile retained", err)
	}
	if err := cleanupDeletedGeoProfile(home, 3, active); err != nil {
		t.Fatal(err)
	}
	cleanupDeletedGeoProfiles(home)
	for _, name := range []string{"1", geoDeleteMarkerPrefix+"1", geoDeleteMarkerPrefix+"2"} {
		if _, err := os.Stat(filepath.Join(root, name)); !os.IsNotExist(err) {
			t.Fatalf("deleted profile residue %s: %v", name, err)
		}
	}
	for _, id := range []string{"1", "2"} {
		if _, err := os.Stat(filepath.Join(home, "profiles", "providers", id)); !os.IsNotExist(err) {
			t.Fatalf("deleted provider cache %s remains: %v", id, err)
		}
	}
	for _, path := range []string{filepath.Join(root, "3"), filepath.Join(home, "ASN.mmdb"), filepath.Join(home, "profiles", "providers", "3")} {
		if _, err := os.Stat(path); err != nil {
			t.Fatalf("unmarked resource was removed: %s: %v", path, err)
		}
	}
}

func TestGeoCleanupRejectsRedirectedRoot(t *testing.T) {
	home, outside := t.TempDir(), t.TempDir()
	if err := os.MkdirAll(filepath.Join(home, "profiles"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(filepath.Join(outside, "1"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(outside, geoDeleteMarkerPrefix+"1"), nil, 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink(outside, filepath.Join(home, "profiles", "geodata")); err != nil {
		t.Skip("symlink unavailable:", err)
	}
	if err := cleanupDeletedGeoProfile(home, 1, nil); err == nil {
		t.Fatal("redirected cleanup accepted")
	}
	if _, err := os.Stat(filepath.Join(outside, "1")); err != nil {
		t.Fatal("external directory removed", err)
	}
}
