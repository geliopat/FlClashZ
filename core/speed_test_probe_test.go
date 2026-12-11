package core

import (
    "testing"
    "context"
    "io"
    "net/http/httptest"
    stdhttp "net/http"
    "strings"
    "time"
    "sync/atomic"
    "github.com/metacubex/http"
    "github.com/metacubex/mihomo/adapter"
    "github.com/metacubex/mihomo/adapter/outbound"
    "github.com/metacubex/mihomo/constant"
)

func TestChooseYandexSpeedURLs(t *testing.T) {
	down, up, err := chooseYandexSpeedURLs(
		[]yandexSpeedProbe{
			{URL: "https://other.invalid/50mb", Size: 999999999},
			{URL: "https://a.yandex.net/1mb", Size: 1024*1024},
			{URL: "https://a.yandex.net/50mb", Size: 50*1024*1024},
		},
		[]yandexSpeedProbe{{URL: "https://a.yandex.net/upload"}},
	)
	if err != nil || down != "https://a.yandex.net/50mb" || up != "https://a.yandex.net/upload" {
		t.Fatalf("unexpected choice: %q %q %v", down, up, err)
	}
}

func TestSpeedURLValidation(t *testing.T) {
	for _, raw := range []string{"file:///tmp/x", "https://user:pass@example.com/", "https://", "https://example.com/#x"} {
		if validSpeedURL(raw) { t.Errorf("accepted %q", raw) }
	}
	if !validSpeedURL("https://example.com/__up") { t.Fatal("valid URL rejected") }
}


func TestSpeedServiceNeverUsesYandexThroughVPN(t *testing.T) {
    if service, err := speedServiceForRoute(true, "custom"); err != nil || service != "yandex" {
        t.Fatal("DIRECT did not select Internetometer")
    }
    if _, err := speedServiceForRoute(false, "yandex"); err == nil {
        t.Fatal("VPN accepted Internetometer")
    }
    for _, service := range []string{"cloudflare", "cachefly", "custom"} {
        if actual, err := speedServiceForRoute(false, service); err != nil || actual != service {
            t.Fatalf("VPN rejected %s", service)
        }
    }
}

func TestSpeedSamplesCountActualBodiesAndRejectErrors(t *testing.T) {
    var received atomic.Int64
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter,r *stdhttp.Request) {
        switch r.URL.Path {
        case "/html":
            w.Header().Set("Content-Type","text/html")
            _,_ = io.WriteString(w,strings.Repeat("<html>error</html>",10000))
        case "/short":
            _,_ = io.WriteString(w,"short")
        case "/upload":
            n,_:=io.Copy(io.Discard,r.Body)
            received.Add(n)
            w.WriteHeader(200)
        default:
            w.Header().Set("Content-Type","application/octet-stream")
            _,_ = io.WriteString(w,strings.Repeat("x",131072))
        }
    }))
    defer server.Close()
    client:= &http.Client{}
    ctx,cancel:=context.WithTimeout(context.Background(),5*time.Second)
    defer cancel()
    down:=runSpeedSample(ctx,client,"custom",server.URL,200000,nil,false,false,"")
    if down.err!="" || down.bytes!=131072 { t.Fatalf("download sample: %+v",down) }
    for _,path:= range []string{"/html","/short"} {
        if got:=runSpeedSample(ctx,client,"custom",server.URL+path,200000,nil,false,false,""); got.err=="" || got.bytes!=0 {
            t.Fatalf("invalid body accepted: %+v",got)
        }
    }
    payload:=make([]byte,131072)
    upload:=runSpeedSample(ctx,client,"custom",server.URL+"/upload",int64(len(payload)),payload,true,false,"")
    if upload.err!="" || upload.bytes!=int64(len(payload)) || received.Load()!=upload.bytes {
        t.Fatalf("upload sample: %+v, server got %d",upload,received.Load())
    }
}
func TestSpeedOptionsAndEndpointCaps(t *testing.T) {
    opts:=normalizedSpeedOptions(&ProxySpeedRequest{Streams:99,Seconds:999,MaxMB:999})
    if opts.streams!=8 || opts.seconds!=25 || opts.maxBytes!=500000000 { t.Fatalf("invalid caps: %+v",opts) }
    url,size:=speedDownloadEndpoint("cloudflare","",100000000,"")
    if size!=99999999 || !strings.HasSuffix(url,"bytes=99999999") { t.Fatal(url,size) }
    url,size=speedDownloadEndpoint("cachefly","",50000000,"")
    if size!=50000000 || !strings.HasSuffix(url,"100mb.test") { t.Fatal(url,size) }
    // A sealed-token request targets the user's own server: the wave size
    // rides along as a size query so /download clears the server minimum.
    url,size=speedDownloadEndpoint("custom","https://speed.example.com/download",10000000,"tok")
    if size!=10000000 || url!="https://speed.example.com/download?size=10000000" { t.Fatal(url,size) }
    url,_=speedDownloadEndpoint("custom","https://speed.example.com/download?x=1",10000000,"tok")
    if url!="https://speed.example.com/download?x=1&size=10000000" { t.Fatal(url) }
    url,_=speedDownloadEndpoint("custom","https://speed.example.com/download",10000000,"")
    if url!="https://speed.example.com/download" { t.Fatal(url) }
}
type speedTestVPNAdapter struct { constant.ProxyAdapter }
func (a speedTestVPNAdapter) Type() constant.AdapterType { return constant.Vless }
func TestSpeedGroupResolvesSelectedLeafAndRejectsMixed(t *testing.T) {
    direct:=adapter.NewProxy(outbound.NewDirectWithOption(outbound.DirectOption{Name:"DIRECT"}))
    vpn:=adapter.NewProxy(speedTestVPNAdapter{outbound.NewDirectWithOption(outbound.DirectOption{Name:"VPN"})})
    selector:=selectorOver(t,"Selector",direct,vpn)
    leaf,isDirect,err:=resolveSpeedRoute(selector)
    if err!=nil || !isDirect || leaf.Name()!="DIRECT" { t.Fatal(leaf,isDirect,err) }
    mixed:=balanceOver(t,"Mixed",direct,vpn)
    if _,_,err:=resolveSpeedRoute(mixed);err==nil || err.Error()!="mixed-direct-group" { t.Fatal(err) }
    balance:=balanceOver(t,"VPNs",vpn)
    route,isDirect,err:=resolveSpeedRoute(balance)
    if err!=nil || isDirect || route.Name()!="VPNs" { t.Fatal(route,isDirect,err) }
}


// Give the real body transfer a measurable interval on Windows and on
// runners with a coarse clock. Do not use a synthetic duration in production.
func writeTimedSpeedTestBody(w stdhttp.ResponseWriter) {
    w.Header().Set("Content-Type", "application/octet-stream")
    _, _ = io.WriteString(w, strings.Repeat("x", 128000))
    w.(stdhttp.Flusher).Flush()
    time.Sleep(30 * time.Millisecond)
    _, _ = io.WriteString(w, strings.Repeat("x", 128000))
}

func TestSpeedPhaseRetriesTransientWaveWithinBudget(t *testing.T) {
    var calls atomic.Int64
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter, r *stdhttp.Request) {
        if calls.Add(1) == 1 {
            w.WriteHeader(503)
            return
        }
        writeTimedSpeedTestBody(w)
    }))
    defer server.Close()
    rate, n, err := measureSpeedPhase(&http.Client{}, "custom", server.URL, false, false,
        speedOptions{streams: 1, seconds: 5, maxBytes: 512000})
    if rate == nil || n != 256000 || err != "" || calls.Load() != 2 {
        t.Fatalf("retry: rate=%v bytes=%d error=%q calls=%d", rate, n, err, calls.Load())
    }
}

func TestSpeedPhaseRejectsPartiallyFailedWave(t *testing.T) {
    var calls atomic.Int64
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter, r *stdhttp.Request) {
        if calls.Add(1) == 1 {
            w.WriteHeader(503)
            return
        }
        writeTimedSpeedTestBody(w)
    }))
    defer server.Close()
    rate, n, err := measureSpeedPhase(&http.Client{}, "custom", server.URL, false, false,
        speedOptions{streams: 2, seconds: 5, maxBytes: 1024000})
    if rate != nil || n != 0 || err != "http" || calls.Load() != 2 {
        t.Fatalf("partial wave: rate=%v bytes=%d error=%q calls=%d", rate, n, err, calls.Load())
    }
}

func TestSpeedPhaseRetryCannotExceedTrafficBudget(t *testing.T) {
    var calls atomic.Int64
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter, r *stdhttp.Request) {
        calls.Add(1)
        w.WriteHeader(503)
    }))
    defer server.Close()
    rate, n, err := measureSpeedPhase(&http.Client{}, "custom", server.URL, false, false,
        speedOptions{streams: 1, seconds: 5, maxBytes: 256000})
    if rate != nil || n != 0 || err != "http" || calls.Load() != 1 {
        t.Fatalf("budget: rate=%v bytes=%d error=%q calls=%d", rate, n, err, calls.Load())
    }
}

func TestSpeedCancellationIsScopedAndHandlesEarlyStop(t *testing.T) {
    var s speedCancellation
    s.stop("early")
    early, finish := s.begin("early")
    if early.Err() == nil { t.Fatal("early cancellation lost") }
    finish()
    next, finishNext := s.begin("next")
    defer finishNext()
    s.stop("early")
    if next.Err() != nil { t.Fatal("old stop cancelled new measurement") }
    s.stop("next")
    if next.Err() == nil { t.Fatal("active measurement not cancelled") }
}

func TestSpeedCancellationStopsActiveBodyRead(t *testing.T) {
    started := make(chan struct{})
    stopped := make(chan struct{})
    release := make(chan struct{})
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter, r *stdhttp.Request) {
        w.Header().Set("Content-Type", "application/octet-stream")
        _, _ = io.WriteString(w, strings.Repeat("x", 1024))
        w.(stdhttp.Flusher).Flush()
        close(started)
        select {
        case <-r.Context().Done():
            close(stopped)
        case <-release:
        }
    }))
    defer server.Close()
    defer close(release)
    var s speedCancellation
    ctx, finish := s.begin("active")
    defer finish()
    done := make(chan string, 1)
    go func() {
        _, _, reason := measureSpeedPhaseContext(ctx, &http.Client{}, "custom",
            server.URL, false, false, speedOptions{1, 25, 1000000, "download", ""})
        done <- reason
    }()
    select {
    case <-started:
    case <-time.After(5*time.Second):
        t.Fatal("measurement did not start")
    }
    s.stopCurrent()
    select {
    case reason := <-done:
        if reason != "cancelled" { t.Fatalf("unexpected result: %s", reason) }
    case <-time.After(5*time.Second):
        t.Fatal("active body read was not cancelled")
    }
    select {
    case <-stopped:
    case <-time.After(5*time.Second):
        t.Fatal("HTTP request remained active after cancellation")
    }
}

func TestSpeedPhaseAlreadyCancelled(t *testing.T) {
    ctx, cancel := context.WithCancel(context.Background())
    cancel()
    rate, n, reason := measureSpeedPhaseContext(ctx, &http.Client{}, "custom",
        "http://127.0.0.1:1", false, false, speedOptions{1, 25, 1000000, "download", ""})
    if rate != nil || n != 0 || reason != "cancelled" {
        t.Fatalf("unexpected cancelled result: %v %d %s", rate, n, reason)
    }
}

// The sealed-token server refuses /download below 10 MB and gates every
// request on X-API-Token. The wave must therefore start at the minimum,
// shrink the stream count until each request still clears it, and stop
// before a wave that would fall below the floor.
func TestSealedTokenWaveClearsServerMinimum(t *testing.T) {
    var calls atomic.Int64
    var badToken atomic.Int64
    var badSize atomic.Int64
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter, r *stdhttp.Request) {
        calls.Add(1)
        if r.Header.Get("X-API-Token") != "test-token" { badToken.Add(1) }
        if r.URL.Query().Get("size") != "10000000" { badSize.Add(1) }
        w.Header().Set("Content-Type", "application/octet-stream")
        _, _ = io.WriteString(w, strings.Repeat("x", 131072))
    }))
    defer server.Close()

    rate, n, reason := measureSpeedPhase(&http.Client{}, "custom", server.URL, false, false,
        speedOptions{streams: 1, seconds: 5, maxBytes: 20000000, direction: "download", token: "test-token"})
    if reason != "" || rate == nil {
        t.Fatalf("sealed wave: rate=%v reason=%q", rate, reason)
    }
    if n != 262144 { t.Fatalf("expected two 131072-byte bodies, got %d", n) }
    // 20 MB budget at a 10 MB floor: one wave of 10 MB, then the remaining
    // 10 MB is exactly one more wave; a third would fall below the floor.
    if calls.Load() != 2 || badToken.Load() != 0 || badSize.Load() != 0 {
        t.Fatalf("calls=%d badToken=%d badSize=%d", calls.Load(), badToken.Load(), badSize.Load())
    }
}

func TestSealedTokenWaveShrinksStreamsAndStopsBelowFloor(t *testing.T) {
    var calls atomic.Int64
    server := httptest.NewServer(stdhttp.HandlerFunc(func(w stdhttp.ResponseWriter, r *stdhttp.Request) {
        calls.Add(1)
        if r.Header.Get("X-API-Token") != "test-token" {
            w.WriteHeader(401)
            return
        }
        w.Header().Set("Content-Type", "application/octet-stream")
        _, _ = io.WriteString(w, strings.Repeat("x", 131072))
    }))
    defer server.Close()

    rate, _, reason := measureSpeedPhase(&http.Client{}, "custom", server.URL, false, false,
        speedOptions{streams: 4, seconds: 5, maxBytes: 25000000, direction: "download", token: "test-token"})
    if reason != "" || rate == nil {
        t.Fatalf("shrunk wave: rate=%v reason=%q", rate, reason)
    }
    // 25 MB at a 10 MB floor: 4 streams clamp to 2 (2 * 10 MB <= 25 MB),
    // one wave of two requests, then the remaining 5 MB cannot form a
    // wave, so the loop stops instead of requesting an invalid size.
    if calls.Load() != 2 {
        t.Fatalf("expected 2 clamped requests, got %d", calls.Load())
    }
}
