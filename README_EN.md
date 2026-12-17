<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**Mihomo + Zapret for Windows**

[![Windows x64](https://img.shields.io/badge/Windows-x64-0078D4?style=flat-square&logo=windows)](https://github.com/geliopat/FlClashZ/releases/latest)
[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square)](https://github.com/geliopat/FlClashZ/releases)
[![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[![Download installer](https://img.shields.io/badge/Download_installer-EXE-0078D4?style=for-the-badge)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) [![Download portable](https://img.shields.io/badge/Download_portable-ZIP-475569?style=for-the-badge)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip)

[Subscription headers](docs/headers.md) · [Zapret configuration](docs/flclashz-zapret-headers.md) · [Synchronization](docs/upstream-sync.md)

[Русский](README.md) · **English** · [中文](README_ZH.md)

</div>

FlClashZ is an independent fork of [FlClashX](https://github.com/pluralplay/FlClashX), combining a Mihomo-based proxy client with integrated Zapret2/Flowseal management. Its release target is Windows x64, with support for Remnawave subscriptions. It is not an official client of the upstream projects.

[Download](#download) · [Features](#features) · [Provider integration](#provider-integration) · [Updates](#updates) · [Build](#build-from-source)

## Download

Stable release [1.4.3](https://github.com/geliopat/FlClashZ/releases/tag/v1.4.3) is published. Both packages passed build, startup, installation, running-app upgrade and FlClashX isolation checks.

| Edition | Format | Download |
| --- | --- | --- |
| Windows x64 installer | EXE | [FlClashZ-windows-amd64-setup.exe](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) |
| Windows x64 portable | ZIP | [FlClashZ-windows-amd64.zip](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) |

Use the installer for normal use and built-in update installation. For portable use, extract the ZIP to its own directory and launch `FlClashZ.exe`; update it manually. Windows 10/11 x64 is the current target. Other inherited platforms are not current FlClashZ release targets.

## Features

FlClashZ adds what the current Mihomo and FlClashX releases do not have.

### Zapret2 and Flowseal

- Zapret2 service management from the app: start, stop and restart, plus the "Zapret status" card on the dashboard.
- Bundled Lua/BAT strategies and import of your own; automatic selection in three modes, check history and a fallback strategy after a series of failed checks.
- STRICT SPLIT, FULL BYPASS and GAMING modes, linked startup with Mihomo; availability diagnostics and list updates.
- The panel drives Zapret through the `flclashz-zapret` header: autostart, mode, automatic selection and recovery. FlClashX has no such header.

### Panel and subscription

- `flclashz-*` headers: the proxies page look and tabs, dashboard cards, background, app switches, the service name and logo, plan renewal and traffic top-up, fallback addresses.
- Missing from FlClashX: `flclashz-testurl` (the panel's latency test URL), `clientmode:full|simple` (the client shape), `bootvpn:off|logon|boot` (VPN autostart through the Helper service) and `flclashz-update-core` (the core manifest source).
- Remnawave: standard subscription headers, HWID and server descriptions.

### Managed settings

- The lock on a row shows its origin: closed while the subscription controls the row, open once the user overrides the value.
- A taken-over setting goes back to the provider from the row's context menu.

### Windows x64

- The only release target is Windows 10/11 x64.
- The Helper service: VPN autostart before or after sign-in, independent signed core updates with compatibility checks.
- Dedicated data directories and import protocols: FlClashZ and FlClashX install side by side without conflicts.

## Provider integration

Remnawave subscription headers, HWID and YAML fields `serverDescription`, `server-description` and `groupDescription` are supported when provided by the panel. The primary custom header prefix is `flclashz-`; inherited `flclashx-*` headers remain compatible, with the new names taking precedence.

```http
flclashz-view: app.theme:dark;app.dashboard-columns:2
flclashz-widgets: profiles;networkSpeed;networkTakeover;zapret
flclashz-zapret: autostart;mode:fullbypass;autofallback;autotune;tunemode:fast;tuneonfail
```

- [All subscription headers (Russian)](docs/headers.md)
- [Zapret configuration headers (Russian)](docs/flclashz-zapret-headers.md)

Installed-client import URI:

```text
flclashz://install-config?url=<URL-encoded subscription URL>
```

## Updates

Stable releases use tags such as `v1.4.3`. The default stable update source is the signed [latest manifest](https://github.com/geliopat/FlClashZ/releases/latest/download/manifest.json). It includes the version, asset URLs, SHA-256 hashes and an Ed25519 signature. Version-specific manifests are available under `releases/download/v<version>/manifest.json`.

The installer is designed to stop the running application before replacing files and preserve settings. Windows CI checks portable startup, installation, upgrade while running and FlClashX isolation before release publication.

> [!IMPORTANT]
> When upgrading from 1.0.0, install 1.0.1 or a newer version manually over the existing installation: the old build had no embedded manifest verification key. The key is included from 1.0.1 onward. In-app updates are independent of upstream source synchronization.

## Components

| Component | Version in 1.4.3 | Source |
| --- | --- | --- |
| FlClashX (base) | `0.5.12` | [pluralplay/FlClashX](https://github.com/pluralplay/FlClashX) |
| Mihomo (via FlClashX) | `v1.19.35-z.1` | [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) |
| Zapret2 (winws2 engine) | in the Flowseal 2.0.0 archive | [bol-van/zapret2](https://github.com/bol-van/zapret2) |
| Flowseal | `2.0.0` | [Flowseal/zapret-discord-youtube](https://github.com/Flowseal/zapret-discord-youtube) |
| Lua/BAT strategies | `8dd17fcbcca4` | [geliopat/zapret2-gui](https://github.com/geliopat/zapret2-gui/tree/8dd17fcbcca405a50f497a6e2346ca263901d775) |

## Development and synchronization

**Manual synchronization only.** `main` is a clean FlClashX mirror; `fix/zapret2-stability` is the FlClashZ development branch. Mihomo is integrated exclusively through FlClashX, including its core patches and dependencies.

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
- [Mihomo](https://github.com/MetaCubeX/mihomo)
- [Zapret2](https://github.com/bol-van/zapret2)
- [Flowseal](https://github.com/Flowseal/zapret-discord-youtube)
- [zapret2-gui](https://github.com/mqclass/zapret2-gui) / [strategy fork](https://github.com/geliopat/zapret2-gui)

[GPL-3.0](LICENSE). Third-party components retain their own licensing terms.

[Issues](https://github.com/geliopat/FlClashZ/issues) · [Release history](https://github.com/geliopat/FlClashZ/releases)

Star the repository if you find it useful.
