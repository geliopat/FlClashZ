package core

import (
	"sync"
	"time"

	"github.com/metacubex/mihomo/config"
)

// Only report descriptions and looping dialers after successful parsing
// and any required persistence.
func captureProfileExtras(raw *config.RawConfig) {
	captureDescriptions(raw)
	for _, name := range dialerLoopsOf(raw) {
		reportDialerLoop(name)
	}
}

type profileProxyOrder struct {
	proxies []string
	groups  []string
}

var proxyOrder struct {
	sync.RWMutex
	profileProxyOrder
}

// ParseRawConfig topologically sorts ProxyGroup in place. Copy the declared
// names before parsing, keeping the proxy and group lists independent.
func captureProxyOrder(raw *config.RawConfig) profileProxyOrder {
	return profileProxyOrder{
		proxies: declaredNames(raw.Proxy),
		groups:  declaredNames(raw.ProxyGroup),
	}
}

func declaredNames(items []map[string]any) []string {
	names := make([]string, 0, len(items))
	for _, item := range items {
		if name, ok := item["name"].(string); ok && name != "" {
			names = append(names, name)
		}
	}
	return names
}

func publishProxyOrder(order profileProxyOrder) {
	proxyOrder.Lock()
	proxyOrder.profileProxyOrder = order
	proxyOrder.Unlock()
}

func profileProxyNames() []string {
	proxyOrder.RLock()
	defer proxyOrder.RUnlock()
	if proxyOrder.proxies == nil && proxyOrder.groups == nil {
		return nil
	}
	names := make([]string, 0, len(proxyOrder.proxies)+len(proxyOrder.groups))
	names = append(names, proxyOrder.proxies...)
	return append(names, proxyOrder.groups...)
}

func profileGroupOrder() []string {
	proxyOrder.RLock()
	defer proxyOrder.RUnlock()
	return proxyOrder.groups
}

// Blanks take the host's test URL, as mihomo would its own default: a selector
// borrowing a url-test group's URL tests through a route the user never chose.
func injectTestURL(raw *config.RawConfig) {
	url := currentTestURL()
	for _, group := range raw.ProxyGroup {
		if text, _ := group["url"].(string); text == "" {
			group["url"] = url
		}
	}
	for _, provider := range raw.ProxyProvider {
		check, _ := provider["health-check"].(map[string]any)
		if check == nil {
			continue
		}
		if text, _ := check["url"].(string); text == "" {
			check["url"] = url
		}
	}
}

// A dialer-proxy that leads, through other dialer-proxies and the members
// of groups, back to where it started would hang every dial through it.
func dialerLoopsOf(raw *config.RawConfig) []string {
	edges := map[string][]string{}
	for _, item := range raw.Proxy {
		name, _ := item["name"].(string)
		if dialer, _ := item["dialer-proxy"].(string); name != "" && dialer != "" {
			edges[name] = append(edges[name], dialer)
		}
	}
	for _, item := range raw.ProxyGroup {
		name, _ := item["name"].(string)
		if name == "" {
			continue
		}
		if dialer, _ := item["dialer-proxy"].(string); dialer != "" {
			edges[name] = append(edges[name], dialer)
		}
		if members, _ := item["proxies"].([]any); members != nil {
			for _, member := range members {
				if text, ok := member.(string); ok {
					edges[name] = append(edges[name], text)
				}
			}
		}
	}
	const (
		unseen = iota
		visiting
		acyclic
		reachesCycle
	)
	state := map[string]int{}
	var loops []string
	var visit func(name string) bool
	visit = func(name string) bool {
		switch state[name] {
		case visiting, reachesCycle:
			return true
		case acyclic:
			return false
		}
		state[name] = visiting
		looped := false
		for _, next := range edges[name] {
			if visit(next) {
				looped = true
			}
		}
		if looped {
			state[name] = reachesCycle
		} else {
			state[name] = acyclic
		}
		return looped
	}
	for _, item := range raw.Proxy {
		name, _ := item["name"].(string)
		if _, dials := edges[name]; dials && visit(name) {
			loops = append(loops, name)
		}
	}
	return loops
}

// Every dial through a looping dialer fails; one report stands for the burst.
const dialerLoopReportInterval = 3 * time.Second

var dialerLoopReports sync.Map

func reportDialerLoop(proxyName string) {
	now := time.Now()
	if last, ok := dialerLoopReports.Load(proxyName); ok && now.Sub(last.(time.Time)) < dialerLoopReportInterval {
		return
	}
	dialerLoopReports.Store(proxyName, now)
	logError("dialer-proxy loop through %q", proxyName)
	sendMessage(DialerLoopMessage, proxyName)
}
