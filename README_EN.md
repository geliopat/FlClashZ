<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**Windows proxy client with a custom Mihomo-based core and Zapret2**

[Русский](README.md) · **English** · [中文](README_ZH.md)

[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases) ![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square) [![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[Installer (EXE)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) · [Portable (ZIP)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) · [Clash.Meta core](https://github.com/geliopat/Clash.Meta/releases/latest)

</div>

FlClashZ is an independent fork of FlClashX for Windows 10/11 x64, with Remnawave support, proxy routing and integrated Zapret2/Flowseal management.

## Features

- TUN, system proxy, DNS, routing rules and proxy groups.
- Subscriptions and local profiles, YAML, overrides, scripts and backups.
- Adaptive dashboard, traffic statistics, latency and speed tests.
- Zapret2/Flowseal management, Lua/BAT strategies, automatic selection and recovery.
- Independently signed Clash.Meta core updates without reinstalling the client when compatibility is maintained.

## Updates

The client and core have separate versions. Updates are verified using signed manifests. Client prereleases use the `-dev` suffix; stable releases are published only after separate approval.

The installer is recommended for built-in updates. Portable builds are updated manually. When upgrading from 1.0.0, manually install a newer version over the old one.

## Documentation

[Subscription headers](docs/headers.md) · [Zapret management](docs/flclashz-zapret-headers.md) · [Source synchronization](docs/upstream-sync.md)

## Upstream projects

[FlClashX](https://github.com/pluralplay/FlClashX) · [FlClash](https://github.com/chen08209/FlClash) · [Mihomo](https://github.com/MetaCubeX/mihomo) · [Zapret2](https://github.com/bol-van/zapret2) · [Flowseal](https://github.com/Flowseal/zapret-discord-youtube) · [zapret2-gui](https://github.com/mqclass/zapret2-gui) ([strategy fork](https://github.com/geliopat/zapret2-gui))

FlClashZ is not an official client of these projects. Third-party components retain their own licenses.
