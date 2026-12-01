<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**Mihomo + Zapret for Windows**

[![Windows x64](https://img.shields.io/badge/Windows-x64-0078D4?style=flat-square&logo=windows)](https://github.com/geliopat/FlClashZ/releases/latest)
[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square)](https://github.com/geliopat/FlClashZ/releases)
[![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[![Download installer](https://img.shields.io/badge/Download_installer-EXE-0078D4?style=for-the-badge)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) [![Download portable](https://img.shields.io/badge/Download_portable-ZIP-475569?style=for-the-badge)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip)

[![Core release](https://img.shields.io/github/v/release/geliopat/Clash.Meta?style=flat-square&label=Core)](https://github.com/geliopat/Clash.Meta/releases/latest)

[Subscription headers](docs/headers.md) · [Zapret configuration](docs/flclashz-zapret-headers.md) · [Synchronization](docs/upstream-sync.md)

[Русский](README.md) · **English** · [中文](README_ZH.md)

</div>

FlClashZ is an independent fork of [FlClashX](https://github.com/pluralplay/FlClashX), combining a proxy client with its own Mihomo-based [Clash.Meta core](https://github.com/geliopat/Clash.Meta) and integrated Zapret2/Flowseal management. Its release target is Windows x64, with support for Remnawave subscriptions. It is not an official client of the upstream projects.

[Download](#download) · [Features](#features) · [Provider integration](#provider-integration) · [Updates](#updates) · [Build](#build-from-source)

## О проекте / About

Клиент Windows x64 с независимым подписанным ядром на базе Mihomo, поддержкой Remnawave и интеграцией Zapret2/Flowseal.

Windows x64 proxy client with an independently signed Mihomo-based core, Remnawave support and Zapret2/Flowseal integration.

## Download

Current stable releases as of December 1, 2026: client [1.2.1](https://github.com/geliopat/FlClashZ/releases/tag/v1.2.1) and independent core [Z6](https://github.com/geliopat/Clash.Meta/releases/tag/flclashz-core-v1.19.34-z.6). The client is available as an installer and portable package; the core is updated separately through a compatible client. Future versions: [client releases](https://github.com/geliopat/FlClashZ/releases) · [core releases](https://github.com/geliopat/Clash.Meta/releases).

| Edition | Format | Download |
| --- | --- | --- |
| Windows x64 installer | EXE | [FlClashZ-windows-amd64-setup.exe](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) |
| Windows x64 portable | ZIP | [FlClashZ-windows-amd64.zip](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) |

Use the installer for normal use and built-in update installation. For portable use, extract the ZIP to its own directory and launch `FlClashZ.exe`; update it manually. Windows 10/11 x64 is the current target. Other inherited platforms are not current FlClashZ release targets.

## Features

| Mihomo | Zapret |
| --- | --- |
| Subscription and local profiles; YAML editor | Integrated Zapret2 and Flowseal management |
| TUN, system proxy and routing rules | Start, stop and restart controls |
| Proxy groups, DNS, connections and logs | Bundled Lua/BAT strategies and import |
| Automatic latency checks for nodes and groups | Automatic strategy selection, history and fallback |
| Overrides, scripts and backups | Availability diagnostics and list updates |

Mihomo handles proxy routing and DNS. Zapret follows the selected mode and the strategy's capabilities. STRICT SPLIT, FULL BYPASS, linked startup, automatic selection and recovery are configurable.

Windows interface: customizable dashboard, themes, glass cards and acrylic tray menu; separate Mihomo and Zapret controls, dedicated application data, Helper service and import protocols. The disclaimer acceptance is stored with application settings.

### What's new in 1.2.1

- Adaptive dashboard, compact proxy groups, dedicated traffic statistics with history, and per-profile group ordering.
- Unified client and core update checks with separate versions and one installation confirmation; cancellation of core downloads before activation.
- Active speed-test cancellation with a compatible core (Z5 or newer); copying saved Mihomo, Zapret and Helper logs.
- Settings, window design, stability and error-handling improvements. See the [1.2.1 release notes](https://github.com/geliopat/FlClashZ/releases/tag/v1.2.1).

## Provider integration

Remnawave subscription headers, HWID and YAML fields `serverDescription`, `server-description` and `groupDescription` are supported when provided by the panel. The primary custom header prefix is `flclashz-`; inherited `flclashx-*` headers remain compatible, with the new names taking precedence.

```http
flclashz-view: app.theme:dark;app.glass:standard
flclashz-widgets: profiles,networkSpeed,networkTakeover,zapret
flclashz-zapret: autostart,mode:fullbypass,autofallback,autotune,tunemode:fast,tuneonfail
```

- [All subscription headers (Russian)](docs/headers.md)
- [Zapret configuration headers (Russian)](docs/flclashz-zapret-headers.md)

Installed-client import URI:

```text
flclashz://install-config?url=<URL-encoded subscription URL>
```

## Updates

The independent core has its own revisions (`Z5`, `Z6`, etc.) and a signed [core-manifest.json](https://github.com/geliopat/Clash.Meta/releases/latest/download/core-manifest.json). Current revision Z6 (`flclashz-core-v1.19.34-z.6`) integrates Mihomo Alpha `faf5a5e0` with Z5 changes, retaining IPC revision 1 and compatibility with the 1.2.1 client adapter. The core build, IPC smoke test and selected Go tests passed; the Z6 release did not include a full client/installer build or manual Windows acceptance. [Build](https://github.com/geliopat/Clash.Meta/actions/runs/46614370276) · [Signing and publication](https://github.com/geliopat/FlClashZ/actions/runs/46614761112).

Future client release policy: publish a `-dev` prerelease first, then obtain project-owner acceptance; publish a stable release only after separate approval. Version numbers reflect the scope of changes. This is the release policy, not a claim that dev builds are automatically promoted.

Stable releases use tags such as `v1.2.1`. The default stable update source is the signed [latest manifest](https://github.com/geliopat/FlClashZ/releases/latest/download/manifest.json). It includes the version, asset URLs, SHA-256 hashes and an Ed25519 signature. Version-specific manifests are available under `releases/download/v<version>/manifest.json`.

The installer is designed to stop the running application before replacing files and preserve settings. Windows CI checks portable startup, installation, upgrade while running and FlClashX isolation before release publication.

> [!IMPORTANT]
> When upgrading from 1.0.0, install 1.0.1 or a newer version manually over the existing installation: the old build had no embedded manifest verification key. The key is included from 1.0.1 onward. In-app updates are independent of upstream source synchronization.

## Components

The current primary component is [Clash.Meta / FlClashZ Core](https://github.com/geliopat/Clash.Meta), with Z6 as the current release. The table below records historical component versions in client 1.0.1, not the current release composition.

| Component | Version in 1.0.1 | Source |
| --- | --- | --- |
| FlClashX (base) | `0.5.8` | [pluralplay/FlClashX](https://github.com/pluralplay/FlClashX) |
| Mihomo (via FlClashX) | `v1.19.34` | [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) |
| Zapret2 | `v1.0.8` | [bol-van/zapret2](https://github.com/bol-van/zapret2) |
| Flowseal | `1.10.4` | [Flowseal/zapret-discord-youtube](https://github.com/Flowseal/zapret-discord-youtube) |
| Lua/BAT strategies | `8dd17fcbcca4` | [geliopat/zapret2-gui](https://github.com/geliopat/zapret2-gui/tree/8dd17fcbcca405a50f497a6e2346ca263901d775) |

## Development and synchronization

**Manual upstream client synchronization only.** `main` is the FlClashX mirror; `fix/zapret2-stability` is the default branch and `develop` is used for development and validation. The core is developed and released independently in [geliopat/Clash.Meta](https://github.com/geliopat/Clash.Meta); a compatible core update does not require a new client release.

[Manual synchronization](https://github.com/geliopat/FlClashZ/actions/workflows/flclashz-upstream-sync.yml) prepares an isolated `sync/flclashz-*` candidate, checks pinned Zapret2 and Flowseal releases, merges strategies from our fork with a three-way merge and records conflicts. Unchanged components do not trigger a build. Merging and releasing require a separate maintainer decision.

[Sync documentation (Russian)](docs/upstream-sync.md) · [Windows validation](https://github.com/geliopat/FlClashZ/actions/workflows/zapret-windows-validation.yml) · [Release workflow](https://github.com/geliopat/FlClashZ/actions/workflows/flclashz-release.yml)

## Build from source

Windows prerequisites: Flutter 3.47.6, Go 1.27.1, Rust (rustup), Visual Studio with Desktop development with C++, and Inno Setup 6.

```powershell
git clone --branch fix/zapret2-stability https://github.com/geliopat/FlClashZ.git
cd FlClashZ
flutter pub get
./scripts/setup_zapret.ps1
dart setup.dart windows --env stable --arch amd64 --targets zip,exe -v
```

Packages are written to `dist/`. Signed-update verification in local builds requires a trusted public key via `FLCLASHZ_UPDATE_PUBLIC_KEY`. The private signing key belongs in GitHub Actions secrets, never in the source tree.

[Windows validation](https://github.com/geliopat/FlClashZ/actions/workflows/zapret-windows-validation.yml) · [Release workflow](https://github.com/geliopat/FlClashZ/actions/workflows/flclashz-release.yml)

## Credits and license

Fork maintained by [geliopat](https://github.com/geliopat). Upstream authors and licenses remain credited:

- [FlClashX](https://github.com/pluralplay/FlClashX) — upstream client, pluralplay.
- [FlClash](https://github.com/chen08209/FlClash) — original client, chen08209.
- [Clash.Meta / FlClashZ Core](https://github.com/geliopat/Clash.Meta)
- [Mihomo](https://github.com/MetaCubeX/mihomo)
- [Zapret2](https://github.com/bol-van/zapret2)
- [Flowseal](https://github.com/Flowseal/zapret-discord-youtube)
- [zapret2-gui](https://github.com/mqclass/zapret2-gui) / [strategy fork](https://github.com/geliopat/zapret2-gui)

[GPL-3.0](LICENSE). Third-party components retain their own licensing terms.

[Issues](https://github.com/geliopat/FlClashZ/issues) · [Release history](https://github.com/geliopat/FlClashZ/releases)

Star the repository if you find it useful.
