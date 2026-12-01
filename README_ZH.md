<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**集成自定义 Mihomo 内核与 Zapret2 的 Windows 代理客户端**

[Русский](README.md) · [English](README_EN.md) · **中文**

[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases) ![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square) [![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[安装版 (EXE)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) · [便携版 (ZIP)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) · [Clash.Meta 内核](https://github.com/geliopat/Clash.Meta/releases/latest)

</div>

FlClashZ 是 FlClashX 的独立分支，面向 Windows 10/11 x64，支持 Remnawave、代理路由和 Zapret2/Flowseal 管理。

## 功能

- TUN、系统代理、DNS、路由规则和代理组。
- 订阅与本地配置、YAML、配置覆盖、脚本和备份。
- 自适应仪表盘、流量统计、延迟与速度测试。
- Zapret2/Flowseal 管理、Lua/BAT 策略、自动选择与恢复。
- 独立签名的 Clash.Meta 内核，在兼容的情况下无需重新安装客户端即可更新。

## 更新

客户端和内核拥有独立版本，更新通过签名清单验证。客户端预发布版本使用 `-dev` 后缀，稳定版需单独确认后发布。

建议使用安装版进行内置更新，便携版需手动更新。从 1.0.0 升级时，请手动覆盖安装较新版本。

## 文档

[订阅响应头](docs/headers.md) · [Zapret 管理](docs/flclashz-zapret-headers.md) · [源码同步](docs/upstream-sync.md)

## 上游项目

[FlClashX](https://github.com/pluralplay/FlClashX) · [FlClash](https://github.com/chen08209/FlClash) · [Mihomo](https://github.com/MetaCubeX/mihomo) · [Zapret2](https://github.com/bol-van/zapret2) · [Flowseal](https://github.com/Flowseal/zapret-discord-youtube) · [zapret2-gui](https://github.com/mqclass/zapret2-gui) ([策略分支](https://github.com/geliopat/zapret2-gui))

FlClashZ 并非以上项目的官方客户端。第三方组件保留各自的许可证。
