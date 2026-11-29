package core

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"

	"github.com/metacubex/mihomo/log"
)

const geoDeleteMarkerPrefix = ".deleted-"

// Do not traverse a redirected profiles/geodata root when executing a
// deletion from a privileged native process. The home itself is the
// configured application data root and can be an intentional junction.
func geoCleanupRoot(home string) (string, error) {
	if home == "" {
		return "", errors.New("empty geodata cleanup home")
	}
	root := home
	for _, part := range []string{"profiles", "geodata"} {
		root = filepath.Join(root, part)
		info, err := os.Lstat(root)
		if err != nil {
			return "", err
		}
		if !info.IsDir() || info.Mode()&os.ModeSymlink != 0 {
			return "", fmt.Errorf("invalid geodata cleanup directory: %s", part)
		}
		resolved, err := filepath.EvalSymlinks(root)
		if err != nil {
			return "", err
		}
		parent, err := filepath.EvalSymlinks(filepath.Dir(root))
		if err != nil {
			return "", err
		}
		if !strings.EqualFold(filepath.Clean(resolved), filepath.Join(parent, part)) {
			return "", fmt.Errorf("redirected geodata cleanup directory: %s", part)
		}
	}
	return root, nil
}

func cleanupDeletedGeoProfile(home string, id int64, active *geoScopeIdentity) error {
	if id <= 0 {
		return errors.New("invalid geodata cleanup profile id")
	}
	if active != nil && active.profileID == id {
		return nil // mapped files and native jobs live until process replacement
	}
	root, err := geoCleanupRoot(home)
	if os.IsNotExist(err) {
		return nil
	}
	if err != nil {
		return err
	}
	name := strconv.FormatInt(id, 10)
	marker := filepath.Join(root, geoDeleteMarkerPrefix+name)
	info, err := os.Lstat(marker)
	if os.IsNotExist(err) {
		return nil // clearEffect alone is not proof of committed deletion
	}
	if err != nil {
		return err
	}
	if !info.Mode().IsRegular() || info.Size() != 0 {
		return errors.New("invalid geodata deletion marker")
	}
	target := filepath.Join(root, name)
	if info, err := os.Lstat(target); err == nil {
		if !info.IsDir() || info.Mode()&os.ModeSymlink != 0 {
			return errors.New("invalid geodata cleanup target")
		}
		resolved, err := filepath.EvalSymlinks(target)
		if err != nil {
			return err
		}
		resolvedRoot, err := filepath.EvalSymlinks(root)
		if err != nil {
			return err
		}
		if !strings.EqualFold(filepath.Clean(resolved), filepath.Join(resolvedRoot, name)) {
			return errors.New("redirected geodata cleanup target")
		}
		if err := os.RemoveAll(target); err != nil {
			return err
		}
	} else if !os.IsNotExist(err) {
		return err
	}
	// The marker also covers provider caches deferred while active.
	// Retain the marker when either cleanup fails so startup can retry.
	if err := removeProfileProviderCache(home, id); err != nil {
		return err
	}
	return os.Remove(marker)
}

// Only run before the first native parse in a fresh process.
func cleanupDeletedGeoProfiles(home string) {
	root, err := geoCleanupRoot(home)
	if os.IsNotExist(err) {
		return
	}
	if err != nil {
		log.Warnln("[GEO] cleanup: %v", err)
		return
	}
	entries, err := os.ReadDir(root)
	if err != nil {
		log.Warnln("[GEO] cleanup: %v", err)
		return
	}
	for _, entry := range entries {
		name := entry.Name()
		if !strings.HasPrefix(name, geoDeleteMarkerPrefix) {
			continue
		}
		value := strings.TrimPrefix(name, geoDeleteMarkerPrefix)
		id, err := strconv.ParseInt(value, 10, 64)
		if err != nil || id <= 0 || strconv.FormatInt(id, 10) != value {
			continue
		}
		if err := cleanupDeletedGeoProfile(home, id, nil); err != nil {
			log.Warnln("[GEO] cleanup profile %d: %v", id, err)
		}
	}
}
