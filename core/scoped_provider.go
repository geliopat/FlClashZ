package core

import (
	"errors"
	"fmt"
	"time"

	cp "github.com/metacubex/mihomo/constant/provider"
)

// Under configMu. The process nonce also invalidates old snapshots after
// a restart, even if the same profile and path are selected again.
var providerProcessNonce = time.Now().UnixNano()
var providerApplyRevision uint64

func scopedProviderTokenLocked() string {
	if processGeoScope.identity == nil || currentConfig == nil || !isInit.Load() {
		return ""
	}
	return fmt.Sprintf("%d:%d:%d", providerProcessNonce, processGeoScope.identity.profileID, providerApplyRevision)
}

type ScopedProviderRequest struct {
	Name string `json:"name"`
	Type string `json:"type"`
	Path string `json:"path"`
	ScopeToken string `json:"scope-token"`
	Data *string `json:"data,omitempty"`
	AcceptInitialCheck bool `json:"accept-initial-check,omitempty"`
}

func scopedProviderMatches(request ScopedProviderRequest, token string, view *ExternalProvider) bool {
	return token != "" && request.ScopeToken == token && view != nil &&
		request.Name == view.Name && request.Type == view.Type && request.Path == view.Path
}

func scopedProviderLocked(request ScopedProviderRequest) (cp.Provider, error) {
	var p cp.Provider
	switch request.Type {
	case "Rule":
		p = ruleProvidersSnapshot()[request.Name]
	case "Proxy":
		p = providersSnapshot()[request.Name]
	}
	if p != nil {
		view, err := toExternalProvider(p)
		if err == nil && scopedProviderMatches(request, scopedProviderTokenLocked(), view) {
			return p, nil
		}
	}
	return nil, providerError("provider_replaced", request.Name, errors.New("external provider snapshot is obsolete"))
}

func handleUpdateScopedExternalProvider(request ScopedProviderRequest) (*ExternalProvider, error) {
	configMu.Lock()
	p, err := scopedProviderLocked(request)
	if err != nil {
		configMu.Unlock()
		return nil, err
	}
	key := providerUpdateScope + request.Type + ":" + request.Name
	if !claimUpdate(key) {
		configMu.Unlock()
		return nil, providerError("provider_updating", request.Name, errors.New("external provider is updating"))
	}
	configMu.Unlock()
	defer releaseUpdate(key)

	if request.Data != nil {
		err = sideUpdateExternalProvider(p, []byte(*request.Data))
	} else {
		credited := false
		if request.AcceptInitialCheck && p.VehicleType() == cp.HTTP {
			if fetcher, ok := p.(interface{ ConsumeInitialRemoteCheck() bool }); ok {
				credited = fetcher.ConsumeInitialRemoteCheck()
			}
		}
		if !credited {
			err = p.Update()
		}
	}
	if err != nil {
		return nil, providerUpdateError(request.Name, err)
	}
	configMu.Lock()
	defer configMu.Unlock()
	current, err := scopedProviderLocked(request)
	if err != nil {
		return nil, err
	}
	if current != p {
		return nil, providerError("provider_replaced", request.Name, errors.New("external provider instance was replaced"))
	}
	view, err := toExternalProvider(p)
	if err != nil {
		return nil, err
	}
	view.ScopeToken = scopedProviderTokenLocked()
	refreshRoute()
	return view, nil
}
