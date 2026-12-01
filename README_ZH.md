<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**集成自定义 Mihomo 内核与 Zapret2 的 Windows 代理客户端**

[Русский](README.md) · [English](README_EN.md) · **中文**

[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases) ![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square) [![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[安装版 (EXE)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) · [便携版 (ZIP)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) · [Clash.Meta 内核](https://github.com/geliopat/Clash.Meta/releases/latest)

</div>

FlClashZ 是 FlClashX 的独立分支，面向 Windows 10/11 x64，支持 Remnawave、代理路由和 Zapret2/Flowseal 管理。

## 快速开始

1. 安装应用，或将便携版解压到独立目录并运行 `FlClashZ.exe`。
2. 添加订阅或本地 YAML 配置，选择代理组和节点。
3. 根据流量接管需求启用系统代理或 TUN。

## 功能

- TUN、系统代理、DNS、路由规则和代理组。
- 订阅与本地配置、YAML、配置覆盖、脚本和备份。
- 自适应仪表盘、流量统计、延迟与速度测试。
- Zapret2/Flowseal 管理、Lua/BAT 策略、自动选择与恢复。
- 独立签名的 Clash.Meta 内核，在兼容的情况下无需重新安装客户端即可更新。

### 网络与诊断

- 内核协议：VLESS、VMess、Shadowsocks、Trojan、Snell、TUIC 和 Hysteria。
- 自动节点选择、负载均衡、故障转移组、连接监控和日志。
- 延迟使用 HTTP(S) URL 测试而非 ICMP；支持单独测速。

### Zapret2 / Flowseal

支持独立控制或与内核联动启动，提供 STRICT SPLIT、FULL BYPASS、策略导入、手动与自动选择、测试历史和故障恢复。实际效果取决于网络与策略。

## 更新

客户端和内核拥有独立版本，更新通过签名清单验证。客户端预发布版本使用 `-dev` 后缀，稳定版需单独确认后发布。

建议使用安装版进行内置更新，便携版需手动更新。从 1.0.0 升级时，请手动覆盖安装较新版本。

## 面向服务商

Remnawave 和其他兼容订阅面板可提供配置名称、剩余流量、到期时间、公告、支持链接和更新间隔。允许发送设备标识时，客户端会发送 HWID 和设备信息，并支持面板返回的设备数量限制。

| 用途 | HTTP 响应头 |
| --- | --- |
| 外观、组件与服务商模式 | `flclashz-view`, `flclashz-widgets`, `flclashz-background`, `flclashz-special` |
| 品牌与分组信息 | `flclashz-servicename`, `flclashz-servicelogo`, `flclashz-serverinfo` |
| 续费、流量购买与备用地址 | `flclashz-buyplan`, `flclashz-buytraffic`, `flclashz-newdomain` |
| 设置与 Zapret 管理 | `flclashz-settings`, `flclashz-zapret` |
| 客户端更新来源 | `flclashz-update`, `flclashz-update-pre` |

订阅下载 HTTP 响应头示例：

```http
profile-title: My VPN
flclashz-view: app.theme:dark;app.glass:standard
flclashz-widgets: profiles,networkSpeed,networkTakeover,zapret
flclashz-special: providermode
```

响应头通过 HTTP 响应传递，而非 YAML。`flclashz-` 优先于兼容的旧版 `flclashx-*` 响应头，设置按所选订阅及设置所有权规则应用。

使用 `flclashz://install-config?url=<URL-encoded subscription URL>` 导入订阅。支持面板提供的 YAML 字段 `serverDescription`、`server-description` 和 `groupDescription`。

## 文档

[订阅响应头](docs/headers.md) · [Zapret 管理](docs/flclashz-zapret-headers.md) · [源码同步](docs/upstream-sync.md)

## 上游项目

[FlClashX](https://github.com/pluralplay/FlClashX) · [FlClash](https://github.com/chen08209/FlClash) · [Mihomo](https://github.com/MetaCubeX/mihomo) · [Zapret2](https://github.com/bol-van/zapret2) · [Flowseal](https://github.com/Flowseal/zapret-discord-youtube) · [zapret2-gui](https://github.com/mqclass/zapret2-gui) ([策略分支](https://github.com/geliopat/zapret2-gui))

FlClashZ 并非以上项目的官方客户端。第三方组件保留各自的许可证。
