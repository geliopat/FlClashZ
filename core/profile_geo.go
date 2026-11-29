package core

import (
	"fmt"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
)

// Access under configMu, before native config parsing. Never reset at
// Shutdown: Mihomo's global matchers and mapped readers survive that call.
var processGeoScope geoScopeAdmission

type geoScopeIdentity struct {
	profileID int64
	mode      bool
	private   constant.ProfileGeoSources
	effective config.RawGeoXUrl
}

type geoScopeAdmission struct {
	started  bool
	identity *geoScopeIdentity
	admittedAt time.Time
}

func geoScopeRestartRequired() error {
	return &MethodError{
		Code:    "geo_scope_restart_required",
		Message: "Profile geodata scope changed; restart the core process",
	}
}

// Validate the explicit URLs against the effective decoded configuration.
// Ignore the inactive IP format: it neither owns a file nor requires a new
// process if its unused URL changes.
func setupGeoIdentity(params *ProfileGeoSetup, raw *config.RawConfig) (geoScopeIdentity, error) {
	if params.ProfileID <= 0 {
		return geoScopeIdentity{}, fmt.Errorf("invalid geodata profile id")
	}
	explicit := params.Sources
	effective := raw.GeoXUrl
	if raw.GeodataMode {
		explicit.Mmdb, effective.Mmdb = "", ""
	} else {
		explicit.GeoIp, effective.GeoIp = "", ""
	}
	for _, entry := range []struct {
		name, explicit, effective string
	}{
		{"geoip", explicit.GeoIp, effective.GeoIp},
		{"mmdb", explicit.Mmdb, effective.Mmdb},
		{"geosite", explicit.GeoSite, effective.GeoSite},
		{"asn", explicit.ASN, effective.ASN},
	} {
		if entry.explicit != "" && (!validScopedGeoURL(entry.explicit) || entry.explicit != entry.effective) {
			return geoScopeIdentity{}, fmt.Errorf("invalid or mismatched explicit %s geodata URL", entry.name)
		}
	}
	return geoScopeIdentity{
		profileID: params.ProfileID,
		mode: raw.GeodataMode,
		private: constant.ProfileGeoSources{
			GeoIP: explicit.GeoIp, GeoSite: explicit.GeoSite, MMDB: explicit.Mmdb, ASN: explicit.ASN,
		},
		effective: effective,
	}, nil
}

func (s *geoScopeAdmission) prepare(params *ProfileGeoSetup, raw *config.RawConfig, configure func(geoScopeIdentity) error) error {
	if params == nil {
		if s.identity != nil {
			return geoScopeRestartRequired()
		}
		s.started = true
		return nil
	}
	candidate, err := setupGeoIdentity(params, raw)
	if err != nil {
		return err
	}
	if s.started {
		if s.identity == nil || *s.identity != candidate {
			return geoScopeRestartRequired()
		}
		return nil
	}
	if err := configure(candidate); err != nil {
		return err
	}
	// Once native parsing can begin, keep this identity even if parsing
	// fails. The next profile needs a fresh process, not a path reset.
	s.started = true
	s.identity = &candidate
	s.admittedAt = time.Now()
	return nil
}

func configureProcessGeoScope(identity geoScopeIdentity) error {
	if err := constant.ConfigureProfileGeoData(identity.profileID, identity.private, identity.mode); err != nil {
		return err
	}
	// Shared pending files were handled by initClash. Only promote private
	// MMDB/ASN here, before a matcher can map the new file.
	for _, kind := range []constant.GeoDataKind{constant.GeoDataMMDB, constant.GeoDataASN} {
		if path, ok := constant.ProfileGeoDataPath(kind); ok {
			installPendingGeoFile(path)
		}
	}
	return nil
}
