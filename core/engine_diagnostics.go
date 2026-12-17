package core

import (
	"runtime"
	"sync"
	"time"

	"github.com/metacubex/mihomo/component/proxydialer"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

// These are process-local, opt-in diagnostics. The engine owns the bounded
// rings; the adapter never holds live trackers or introduces another history.
type engineDiagnosticsSettings struct {
	ClosedFlowCapacity int  `json:"closedFlowCapacity"`
	ChainDiagnostics   bool `json:"chainDiagnostics"`
}

type engineDiagnosticsSnapshot struct {
	Settings engineDiagnosticsSettings          `json:"settings"`
	Closed   []statistic.ClosedFlow              `json:"closed"`
	Chains   []proxydialer.ChainDialObservation  `json:"chains"`
}

// Build identity is set exactly once by the desktop entrypoint before IPC starts.
var buildIdentity struct {
	Version string `json:"version"`
	BundledVersion string `json:"bundledVersion"`
	EngineRevision string `json:"engineRevision"`
	HostRevision string `json:"hostRevision"`
}

// BundledReleaseVersion is shared by the IPC and command-line identity.
// An adapter-only release may retain the same engine pin as its predecessor.
// An unknown engine is never assigned a reviewed bundled revision.
// The Dart mirror (bundledCoreReleaseBaselines) answers for identities that
// carry no bundledVersion field at all; the two tables are reviewed together.
func BundledReleaseVersion(version, engine string) string {
	if version != "" {
		return ""
	}
	switch engine {
	case "60e54c2047e0fc8cc08940189ded5b5842fa8d5b":
		return "v1.19.34-z.5"
	case "a8705078b99bcf60cbf4db283a19b5f3a836016b":
		return "v1.19.35-z.1"
	}
	return ""
}

func SetBuildIdentity(version, engine, host string) {
	buildIdentity.Version = version
	buildIdentity.BundledVersion = BundledReleaseVersion(version, engine)
	buildIdentity.EngineRevision = engine
	buildIdentity.HostRevision = host
}

func handleCoreIdentity() any { return buildIdentity }

var engineDiagnostics struct {
	sync.Mutex
	settings engineDiagnosticsSettings
}

func handleCoreCapabilities() []string {
	capabilities := []string{"closed-flow-history-v1", "chain-diagnostics-v1", "dns-stages-v1", "core-identity-v1", "adaptive-balance-v1"}
	if runtime.GOOS == "windows" {
		capabilities = append(capabilities, "atomic-profile-apply-v1", "profile-geodata-v1", "speed-test-cancel-v1")
	}
	if chainHealthAvailable() { capabilities = append(capabilities, "chain-health-v1") }
	return capabilities
}

const closedFlowNotificationCapacity = 128

// The native manager owns both the bounded history and its event stream.
func configureClosedFlowDiagnostics(historyCapacity int) error {
	manager := statistic.DefaultManager
	if err := manager.SetClosedFlowHistoryCapacity(historyCapacity); err != nil {
		return err
	}
	eventCapacity := 0
	if historyCapacity > 0 {
		eventCapacity = closedFlowNotificationCapacity
	}
	subscription, err := manager.SubscribeClosedFlows(eventCapacity)
	if err != nil {
		return err
	}
	if subscription != nil {
		safeGo("closed flow notifications", func() { watchClosedFlowChanges(subscription) })
	}
	return nil
}

func handleSetEngineDiagnostics(settings engineDiagnosticsSettings) (engineDiagnosticsSettings, error) {
	engineDiagnostics.Lock()
	defer engineDiagnostics.Unlock()
	old := engineDiagnostics.settings
	if settings.ClosedFlowCapacity != old.ClosedFlowCapacity {
		if err := configureClosedFlowDiagnostics(settings.ClosedFlowCapacity); err != nil {
			return old, err
		}
	}
	if settings.ChainDiagnostics != old.ChainDiagnostics {
		proxydialer.EnableChainDiagnostics(settings.ChainDiagnostics)
	}
	engineDiagnostics.settings = settings
	return settings, nil
}

func handleGetEngineDiagnostics() engineDiagnosticsSnapshot {
	engineDiagnostics.Lock()
	defer engineDiagnostics.Unlock()
	return engineDiagnosticsSnapshot{
		Settings: engineDiagnostics.settings,
		Closed: statistic.DefaultManager.ClosedFlowHistory(),
		Chains: proxydialer.ChainDiagnosticsSnapshot(),
	}
}

func resetEngineDiagnostics() {
	_, _ = handleSetEngineDiagnostics(engineDiagnosticsSettings{})
}

 // Notify the host at most once per second. The ring snapshot is the
 // authoritative history, so dropped events never become fabricated counters.
func watchClosedFlowChanges(subscription *statistic.ClosedFlowSubscription) {
	ticker := time.NewTicker(time.Second)
	defer ticker.Stop()
	dirty := false
	var dropped uint64
	for {
		select {
		case _, open := <-subscription.Events():
			if !open { return }
			dirty = true
		case <-ticker.C:
			next := subscription.Dropped()
			dirty = dirty || next != dropped
			dropped = next
			if dirty && hostWantsEvents() {
				if sendMessage(ClosedFlowChangedMessage, nil) { dirty = false }
			}
		}
	}
}
