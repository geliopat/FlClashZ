<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**Windows proxy client with a custom Mihomo-based core and Zapret2**

[Русский](README.md) · **English** · [中文](README_ZH.md)

[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases) ![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square) [![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[Installer (EXE)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) · [Portable (ZIP)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) · [Clash.Meta core](https://github.com/geliopat/Clash.Meta/releases/latest)

</div>

FlClashZ is an independent fork of FlClashX for Windows 10/11 x64, with Remnawave support, proxy routing and integrated Zapret2/Flowseal management.

## Quick start

1. Install the application or extract the portable package to its own directory and launch `FlClashZ.exe`.
2. Add a subscription or local YAML profile, then select a group and server.
3. Enable system proxy or TUN depending on the required traffic interception mode.

## Features

- TUN, system proxy, DNS, routing rules and proxy groups.
- Subscriptions and local profiles, YAML, overrides, scripts and backups.
- Adaptive dashboard, traffic statistics, latency and speed tests.
- Zapret2/Flowseal management, Lua/BAT strategies, automatic selection and recovery.
- Independently signed Clash.Meta core updates without reinstalling the client when compatibility is maintained.

### Networking and diagnostics

- Core protocols: VLESS, VMess, Shadowsocks, Trojan, Snell, TUIC and Hysteria.
- Automatic server selection, load balancing, fallback groups, connection monitoring and logs.
- Latency is measured by HTTP(S) URL tests rather than ICMP; separate speed tests are available.

### Zapret2 / Flowseal

Zapret can be controlled independently or started alongside the core. STRICT SPLIT and FULL BYPASS modes, strategy import, manual and automatic selection, test history and recovery are available. Results depend on the network and selected strategy.

## Updates

The client and core have separate versions. Updates are verified using signed manifests. Client prereleases use the `-dev` suffix; stable releases are published only after separate approval.

The installer is recommended for built-in updates. Portable builds are updated manually. When upgrading from 1.0.0, manually install a newer version over the old one.

## For providers

Remnawave and other panels supplying compatible subscriptions can provide profile names, remaining traffic allowance, expiry, announcements, support links and update intervals. When identifier sharing is enabled, the client sends HWID and device information; device-limit responses from the panel are supported.

| Purpose | HTTP headers |
| --- | --- |
| Appearance, widgets and provider mode | `flclashz-view`, `flclashz-widgets`, `flclashz-background`, `flclashz-special` |
| Branding and group information | `flclashz-servicename`, `flclashz-servicelogo`, `flclashz-serverinfo` |
| Renewal, traffic purchases and fallback hosts | `flclashz-buyplan`, `flclashz-buytraffic`, `flclashz-newdomain` |
| Settings and Zapret management | `flclashz-settings`, `flclashz-zapret` |
| Client update sources | `flclashz-update`, `flclashz-update-pre` |

Example HTTP response headers for a subscription download:

```http
profile-title: My VPN
flclashz-view: app.theme:dark;app.glass:standard
flclashz-widgets: profiles,networkSpeed,networkTakeover,zapret
flclashz-special: providermode
```

Send these headers in the HTTP response, not inside YAML. The `flclashz-` prefix takes precedence over compatible legacy `flclashx-*` headers. Settings apply to the selected subscription according to setting ownership rules.

To import a subscription into the installed client, use `flclashz://install-config?url=<URL-encoded subscription URL>`. The YAML fields `serverDescription`, `server-description` and `groupDescription` are also supported when supplied by the panel.

## Documentation

[Subscription headers](docs/headers.md) · [Zapret management](docs/flclashz-zapret-headers.md) · [Source synchronization](docs/upstream-sync.md)

## Upstream projects

[FlClashX](https://github.com/pluralplay/FlClashX) · [FlClash](https://github.com/chen08209/FlClash) · [Mihomo](https://github.com/MetaCubeX/mihomo) · [Zapret2](https://github.com/bol-van/zapret2) · [Flowseal](https://github.com/Flowseal/zapret-discord-youtube) · [zapret2-gui](https://github.com/mqclass/zapret2-gui) ([strategy fork](https://github.com/geliopat/zapret2-gui))

FlClashZ is not an official client of these projects. Third-party components retain their own licenses.
