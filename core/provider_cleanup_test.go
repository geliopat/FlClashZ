package core

import (
	"os"
	"path/filepath"
	"testing"
)

func TestProviderCleanupRejectsRedirectedRoot(t *testing.T) {
	home := t.TempDir()
	profiles := filepath.Join(home, "profiles")
	if err := os.Mkdir(profiles, 0o755); err != nil { t.Fatal(err) }
	outside := t.TempDir()
	root := filepath.Join(profiles, "providers")
	if err := os.Symlink(outside, root); err != nil { t.Skip("symlink unavailable", err) }
	if err := validateProviderCleanupPath(root, filepath.Join(root, "1")); err == nil {
		t.Fatal("redirected root admitted")
	}
}
