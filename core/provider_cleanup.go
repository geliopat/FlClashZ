package core

import (
	"errors"
	"os"
	"path/filepath"
	"strings"
)

// A provider cache can contain user-controlled paths. Never recursively
// remove a directory reached through a redirected profile/cache root.
func validateProviderCleanupPath(root, target string) error {
	for _, path := range []string{filepath.Dir(root), root, target} {
		info, err := os.Lstat(path)
		if os.IsNotExist(err) { return nil }
		if err != nil { return err }
		if !info.IsDir() || info.Mode()&os.ModeSymlink != 0 {
			return errors.New("invalid provider cleanup directory")
		}
		resolved, err := filepath.EvalSymlinks(path)
		if err != nil { return err }
		parent, err := filepath.EvalSymlinks(filepath.Dir(path))
		if err != nil { return err }
		if !strings.EqualFold(filepath.Clean(resolved), filepath.Join(parent, filepath.Base(path))) {
			return errors.New("redirected provider cleanup directory")
		}
	}
	return nil
}
