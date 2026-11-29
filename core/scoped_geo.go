package core

import (
	"context"
	"errors"
	"fmt"
	"net/url"
	"path/filepath"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/geodata"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

const (
	geoScopeOriginal = "original"
	geoScopeProfile = "profile"
)

type ScopedGeoUpdateParams struct {
	Scope string `json:"scope"`
	ProfileID int64 `json:"profile-id,omitempty"`
	Type string `json:"type"`
	URL string `json:"url,omitempty"`
	RequestID string `json:"request-id,omitempty"`
}

type ScopedGeoUpdateStatus struct {
	GeoUpdateStatus
	Scope string `json:"scope"`
	ProfileID int64 `json:"profile-id,omitempty"`
	RequestID string `json:"request-id,omitempty"`
	Pending bool `json:"pending,omitempty"`
}

type ProfileGeoResourceInfo struct {
	Type string `json:"type"`
	Path string `json:"path"`
	URL string `json:"url"`
	Pending bool `json:"pending"`
}

type ProfileGeoDataInfo struct {
	ProfileID int64 `json:"profile-id"`
	GeodataMode bool `json:"geodata-mode"`
	Resources []ProfileGeoResourceInfo `json:"resources"`
}

// Managed under configMu; cancellation does not reopen a scoped process.
var scopedGeoContext context.Context
var cancelScopedGeo context.CancelFunc

func scopedGeoContextLocked() context.Context {
	if scopedGeoContext == nil || scopedGeoContext.Err() != nil {
		scopedGeoContext, cancelScopedGeo = context.WithCancel(context.Background())
	}
	return scopedGeoContext
}

func stopScopedGeoLocked() {
	if cancelScopedGeo != nil {
		cancelScopedGeo()
	}
	scopedGeoContext, cancelScopedGeo = nil, nil
}

type scopedGeoJob struct {
	ctx context.Context
	params ScopedGeoUpdateParams
	resource geoResource
	install func(context.Context, []byte) error
	active bool
	admittedAt time.Time
}

// Scope ownership is not inferred from global geodata URLs, which have
// already been merged. Only the frozen explicit sources confer ownership.
func privateGeoURL(identity *geoScopeIdentity, kind constant.GeoDataKind) string {
	if identity == nil {
		return ""
	}
	switch kind {
	case constant.GeoDataIP:
		if identity.mode { return identity.private.GeoIP }
	case constant.GeoDataMMDB:
		if !identity.mode { return identity.private.MMDB }
	case constant.GeoDataSite:
		return identity.private.GeoSite
	case constant.GeoDataASN:
		return identity.private.ASN
	}
	return ""
}

func scopedGeoKind(name string) (constant.GeoDataKind, bool) {
	switch name {
	case "GEOIP": return constant.GeoDataIP, true
	case "GEOSITE": return constant.GeoDataSite, true
	case "MMDB": return constant.GeoDataMMDB, true
	case "ASN": return constant.GeoDataASN, true
	default: return 0, false
	}
}

var scopedGeoNames = []string{"GEOIP", "MMDB", "GEOSITE", "ASN"}

func validScopedGeoURL(value string) bool {
	u, err := url.Parse(value)
	return err == nil && u.Hostname() != "" && (u.Scheme == "https" || u.Scheme == "http")
}

func resolveScopedGeoTarget(params ScopedGeoUpdateParams, identity *geoScopeIdentity,
	privatePath func(constant.GeoDataKind) (string, bool),
	originalPath func(constant.GeoDataKind) (string, error),
) (path, source string, kind constant.GeoDataKind, err error) {
	kind, ok := scopedGeoKind(params.Type)
	if !ok {
		err = fmt.Errorf("unknown geodata resource: %s", params.Type)
		return
	}
	switch params.Scope {
	case geoScopeOriginal:
		if params.ProfileID != 0 || !validScopedGeoURL(params.URL) {
			err = errors.New("original geodata requires an application URL and no profile ID")
			return
		}
		path, err = originalPath(kind)
		source = params.URL
	case geoScopeProfile:
		if identity == nil || identity.profileID != params.ProfileID || params.URL != "" {
			err = errors.New("profile geodata requires the applied profile ID and no URL override")
			return
		}
		source = privateGeoURL(identity, kind)
		if !validScopedGeoURL(source) {
			err = errors.New("resource is inherited, inactive, or has an invalid source")
			return
		}
		var found bool
		path, found = privatePath(kind)
		if !found {
			err = errors.New("private geodata path unavailable")
			return
		}
	default:
		err = errors.New("unknown geodata scope")
	}
	if err == nil && path == "" {
		err = errors.New("geodata path unavailable")
	}
	return
}

// configMu must be held; the resulting job never consults mutable profile
// URL/path state again. A single kind claim serializes originals and private
// work too, avoiding concurrent changes to native reader/cache state.
func makeScopedGeoJobLocked(params ScopedGeoUpdateParams) (scopedGeoJob, error) {
	if !isInit.Load() || currentConfig == nil {
		return scopedGeoJob{}, errNotInitialized
	}
	identity := processGeoScope.identity
	path, source, kind, err := resolveScopedGeoTarget(params, identity,
		constant.ProfileGeoDataPath, constant.OriginalGeoDataPath)
	if err != nil { return scopedGeoJob{}, err }
	activePath := geoResources[params.Type].path()
	samePath := activePath != "" && strings.EqualFold(filepath.Clean(path), filepath.Clean(activePath))
	active := samePath
	if identity != nil && ((kind == constant.GeoDataIP && !identity.mode) ||
		(kind == constant.GeoDataMMDB && identity.mode)) {
		active = false
	}
	// Even in DAT mode, an original MMDB can have been mapped by another
	// native consumer. Treat a matching mapped-file path conservatively.
	mayBeMapped := samePath && (kind == constant.GeoDataMMDB || kind == constant.GeoDataASN)
	ctx := scopedGeoContextLocked()
	var validateBaseline func([]byte) error
	if kind == constant.GeoDataMMDB || kind == constant.GeoDataASN {
		validateBaseline = validateMaxMindBaseline
	}
	return scopedGeoJob{
		ctx: ctx,
		params: params,
		active: active,
		admittedAt: processGeoScope.admittedAt,
		resource: geoResource{
			path: func() string { return path },
			url: func() string { return source },
			requireTunnel: true,
			validateBaseline: validateBaseline,
		},
		install: func(ctx context.Context, data []byte) error {
			// Serialize the validated install against native apply/shutdown.
			// Downloads and conditional reads remain outside configMu.
			configMu.Lock()
			defer configMu.Unlock()
			if err := ctx.Err(); err != nil {
				return err
			}
			if !isInit.Load() || currentConfig == nil {
				return errNotInitialized
			}
			return installScopedGeoFile(kind, path, data, active, mayBeMapped)
		},
	}, nil
}

func installScopedGeoFile(kind constant.GeoDataKind, path string, data []byte, active, mayBeMapped bool) error {
	noop := func() {}
	switch kind {
	case constant.GeoDataIP:
		clear := noop
		if active { clear = geodata.ClearGeoIPCache }
		return installGeodata(data, path, func(loader geodata.Loader, buf []byte) error {
			_, err := loader.LoadIPByBytes(buf, "cn")
			return err
		}, clear)
	case constant.GeoDataSite:
		clear := noop
		if active { clear = geodata.ClearGeoSiteCache }
		return installGeodata(data, path, func(loader geodata.Loader, buf []byte) error {
			_, err := loader.LoadSiteByBytes(buf, "cn")
			return err
		}, clear)
	case constant.GeoDataMMDB, constant.GeoDataASN:
		reload := noop
		if active {
			if kind == constant.GeoDataMMDB { reload = mmdb.ReloadIP } else { reload = mmdb.ReloadASN }
		}
		// Do not stage an unused original: its mapped reader belongs to a
		// different path. A pre-existing pending file is still promoted by
		// normal process initialization, or replaced below.
		if !active && !mayBeMapped && !fileExists(pendingGeoPath(path)) {
			return replaceGeoFile(path, data, validateMaxMindFile, noop, noop)
		}
		return installMaxMind(data, path, reload)
	default:
		return errors.New("unknown geodata kind")
	}
}

type OriginalGeoResourceInfo struct {
	Type string `json:"type"`
	Path string `json:"path"`
	Pending bool `json:"pending"`
}

// Always resolve shared paths through the engine, not through the current
// profile or a second alias table in the desktop UI.
func handleGetOriginalGeoData() []OriginalGeoResourceInfo {
	configMu.Lock()
	defer configMu.Unlock()
	result := []OriginalGeoResourceInfo{}
	if !isInit.Load() { return result }
	for _, name := range scopedGeoNames {
		kind, _ := scopedGeoKind(name)
		path, err := constant.OriginalGeoDataPath(kind)
		if err != nil {
			log.Warnln("[GEO] original %s: %v", name, err)
			continue
		}
		result = append(result, OriginalGeoResourceInfo{
			Type: name, Path: path, Pending: fileExists(pendingGeoPath(path)),
		})
	}
	return result
}

func handleGetProfileGeoData() *ProfileGeoDataInfo {
	configMu.Lock()
	defer configMu.Unlock()
	identity := processGeoScope.identity
	if !isInit.Load() || currentConfig == nil || identity == nil { return nil }
	result := &ProfileGeoDataInfo{ProfileID: identity.profileID, GeodataMode: identity.mode,
		Resources: []ProfileGeoResourceInfo{}}
	for _, name := range scopedGeoNames {
		kind, _ := scopedGeoKind(name)
		source := privateGeoURL(identity, kind)
		path, ok := constant.ProfileGeoDataPath(kind)
		if !ok || source == "" { continue }
		result.Resources = append(result.Resources, ProfileGeoResourceInfo{
			Type: name, Path: path, URL: source, Pending: fileExists(pendingGeoPath(path)),
		})
	}
	return result
}

func validateExplicitScopedGeoRequest(params ScopedGeoUpdateParams) error {
	if strings.TrimSpace(params.RequestID) == "" || len(params.RequestID) > 128 {
		return errors.New("invalid scoped geodata request ID")
	}
	return nil
}

func handleUpdateScopedGeoData(params ScopedGeoUpdateParams) error {
	if err := validateExplicitScopedGeoRequest(params); err != nil {
		return err
	}
	configMu.Lock()
	defer configMu.Unlock()
	job, err := makeScopedGeoJobLocked(params)
	if err != nil { return err }
	if !claimGeoUpdate(params.Type) {
		return &MethodError{Code: "geo_update_busy", Message: "Geodata update already in progress"}
	}
	if err := scopedGeoResults.begin(params); err != nil {
		releaseGeoUpdate(params.Type)
		return err
	}
	safeGo("updateScopedGeoData("+params.Type+")", func() {
		defer releaseGeoUpdate(params.Type)
		_ = runScopedGeoJob(job)
	})
	return nil
}

func runScopedGeoJob(job scopedGeoJob) error {
	status := ScopedGeoUpdateStatus{Scope: job.params.Scope, ProfileID: job.params.ProfileID,
		RequestID: job.params.RequestID, GeoUpdateStatus: GeoUpdateStatus{Type: job.params.Type, Updating: true}}
	// safeGo logs panics, but the accepted request still needs a terminal
	// status; otherwise it permanently occupies a result registry slot.
	defer func() {
		if recovered := recover(); recovered != nil {
			status.Updating = false
			status.Skipped = false
			status.Error = "Geodata update interrupted by an internal error"
			scopedGeoResults.finish(job.params, status)
			sendMessage(ScopedGeoUpdateMessage, status)
			panic(recovered)
		}
	}()
	sendMessage(ScopedGeoUpdateMessage, status)
	before := job.resource.stamp()
	if job.install != nil {
		job.resource.install = func(data []byte) error {
			return job.install(job.ctx, data)
		}
	}
	err := job.resource.runContext(job.ctx)
	// An obsolete session cannot advance a later session's check clock.
	if job.ctx.Err() == nil {
		recordGeoCheck(scopedGeoCheckKey(job.params), job.resource.url(), err == nil)
	}
	status.Updating = false
	status.Skipped = err == nil && before == job.resource.stamp()
	status.Pending = fileExists(pendingGeoPath(job.resource.path()))
	if err != nil {
		status.Error = err.Error()
		log.Warnln("[GEO] %s %s: %v", job.params.Scope, job.params.Type, err)
	} else if !status.Skipped && job.active && !status.Pending && job.ctx.Err() == nil {
		changeRoute(routeMoved)
	}
	// Retain the result before sending the best-effort event.
	scopedGeoResults.finish(job.params, status)
	scheduleReclaimOwnership()
	sendMessage(ScopedGeoUpdateMessage, status)
	return err
}

func scopedGeoCheckKey(params ScopedGeoUpdateParams) string {
	return fmt.Sprintf("%s:%d:%s", params.Scope, params.ProfileID, params.Type)
}

func activePrivateGeoJobs() (bool, []scopedGeoJob) {
	configMu.Lock()
	defer configMu.Unlock()
	identity := processGeoScope.identity
	if identity == nil { return false, nil }
	if !isInit.Load() || currentConfig == nil { return true, nil }
	var jobs []scopedGeoJob
	for _, name := range scopedGeoNames {
		kind, _ := scopedGeoKind(name)
		if privateGeoURL(identity, kind) == "" { continue }
		job, err := makeScopedGeoJobLocked(ScopedGeoUpdateParams{
			Scope: geoScopeProfile, ProfileID: identity.profileID, Type: name,
		})
		if err == nil { jobs = append(jobs, job) }
	}
	return true, jobs
}

// The application owns the initial selection/subscription check. Native
// periodic checks start one configured interval after scope admission, not
// immediately beside the application's first request.
func scopedPeriodicCheckDue(now, admittedAt, modified time.Time, last geoCheck, source string, interval time.Duration) bool {
	if last.at.IsZero() && !admittedAt.IsZero() && !now.Before(admittedAt) {
		return now.Sub(admittedAt) >= interval
	}
	return geoCheckDue(now, modified, last, source, interval)
}

func runScopedGeoChecks(ctx context.Context, interval time.Duration) bool {
	scoped, jobs := activePrivateGeoJobs()
	for _, job := range jobs {
		if ctx.Err() != nil { break }
		// Claim first, then recheck the clock: a manual check may have
		// completed between timer selection and the claim.
		if !claimGeoUpdate(job.params.Type) { continue }
		func() {
			defer releaseGeoUpdate(job.params.Type)
			key := scopedGeoCheckKey(job.params)
			geoChecks.Lock()
			last := geoChecks.items[key]
			geoChecks.Unlock()
			if !scopedPeriodicCheckDue(time.Now(), job.admittedAt,
				job.resource.stamp().modTime, last, job.resource.url(), interval) {
				return
			}
			_ = runScopedGeoTimerJob(ctx, job)
		}()
	}
	return scoped
}

// A timer reconfiguration cancels its own network request without canceling
// explicit updates that belong to the same native session.
func runScopedGeoTimerJob(timerCtx context.Context, job scopedGeoJob) error {
	ctx, cancel := context.WithCancel(job.ctx)
	stop := context.AfterFunc(timerCtx, cancel)
	defer func() {
		stop()
		cancel()
	}()
	if timerCtx.Err() != nil {
		cancel()
	}
	job.ctx = ctx
	return runScopedGeoJob(job)
}

func updateActivePrivateGeoResources() (bool, error) {
	scoped, jobs := activePrivateGeoJobs()
	var errs []error
	for _, job := range jobs {
		if !claimGeoUpdate(job.params.Type) { continue }
		func() {
			defer releaseGeoUpdate(job.params.Type)
			errs = append(errs, runScopedGeoJob(job))
		}()
	}
	return scoped, errors.Join(errs...)
}
