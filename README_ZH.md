<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**适用于 Windows 的 Mihomo + Zapret 客户端**

[![Windows x64](https://img.shields.io/badge/Windows-x64-0078D4?style=flat-square&logo=windows)](https://github.com/geliopat/FlClashZ/releases/latest)
[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square)](https://github.com/geliopat/FlClashZ/releases)
[![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[![下载安装版](https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD%E5%AE%89%E8%A3%85%E7%89%88-EXE-0078D4?style=for-the-badge)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) [![下载便携版](https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD%E4%BE%BF%E6%90%BA%E7%89%88-ZIP-475569?style=for-the-badge)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip)

[订阅响应头](docs/headers.md) · [Zapret 设置](docs/flclashz-zapret-headers.md) · [同步](docs/upstream-sync.md)

[Русский](README.md) · [English](README_EN.md) · **中文**

</div>

FlClashZ 是 [FlClashX](https://github.com/pluralplay/FlClashX) 的独立分支，将基于 Mihomo 的代理客户端与 Zapret2 / Flowseal 管理集成在同一个应用中。当前面向 Windows x64，并兼容 Remnawave 订阅。它不是上游项目的官方客户端。

## 下载

稳定版 [1.5.0](https://github.com/geliopat/FlClashZ/releases/tag/v1.5.0) 已发布。安装版和便携版均已通过构建、启动、安装、运行中升级及与 FlClashX 隔离检查。

| 版本 | 格式 | 下载 |
| --- | --- | --- |
| Windows x64 安装版 | EXE | [FlClashZ-windows-amd64-setup.exe](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) |
| Windows x64 便携版 | ZIP | [FlClashZ-windows-amd64.zip](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) |

建议使用安装版，以便通过应用安装更新。便携版解压到独立目录后运行 `FlClashZ.exe`，手动更新。当前发布目标为 Windows 10/11 x64，其他继承的平台不是当前发布目标。

## 功能

FlClashZ 在当前版本的 Mihomo 和 FlClashX 之上增加了它们没有的能力。

### Zapret2 和 Flowseal

- 在应用内管理 Zapret2 服务：启动、停止和重启，以及仪表盘上的「Zapret 状态」卡片。
- 内置 Lua/BAT 策略并支持导入；三种模式的自动选择、检查历史，以及连续检查失败后的备用策略。
- STRICT SPLIT、FULL BYPASS 和 GAMING 模式，与 Mihomo 联动启动；可用性诊断和列表更新。
- 面板通过 `flclashz-zapret` 标题管理 Zapret：自动启动、模式、自动选择和恢复。FlClashX 没有这个标题。

### 面板和订阅

- `flclashz-*` 标题：代理页面外观和标签、仪表盘卡片、背景、应用开关、服务名称和标志、续费与流量购买，以及备用地址。
- FlClashX 没有的新增项：`flclashz-testurl`（面板的延迟测试 URL）、`clientmode:full|simple`（客户端形态）、`bootvpn:off|logon|boot`（通过 Helper 服务自动启动 VPN）、`flclashz-update-core`（核心清单的来源）。
- Remnawave：标准订阅标题、HWID 和服务器描述。

### 托管设置

- 行上的锁显示它的来源：关闭表示由订阅管理，打开表示用户已覆盖该值。
- 接管的设置可以从行的上下文菜单还给提供商。

### Windows x64

- 唯一的发布目标是 Windows 10/11 x64。
- Helper 服务：在登录前或登录后自动启动 VPN，以及带兼容性检查的独立签名核心更新。
- 独立的数据目录和导入协议：FlClashZ 和 FlClashX 可以并存安装，互不冲突。

## 服务商集成

支持 Remnawave 标准订阅响应头、HWID，以及面板提供的 YAML 字段 `serverDescription`、`server-description` 和 `groupDescription`。自定义响应头使用 `flclashz-` 前缀，同时兼容旧的 `flclashx-*`，新名称优先。

```http
flclashz-view: app.theme:dark;app.dashboard-columns:2
flclashz-widgets: profiles;networkSpeed;networkTakeover;zapret
flclashz-zapret: autostart;mode:fullbypass;autofallback;autotune;tunemode:fast;tuneonfail
```

- [全部订阅响应头（俄语）](docs/headers.md)
- [Zapret 响应头（俄语）](docs/flclashz-zapret-headers.md)

安装版的订阅导入链接：

```text
flclashz://install-config?url=<URL 编码后的订阅地址>
```

## 更新

稳定版标签形如 `v1.5.0`。默认通过 [Latest 签名清单](https://github.com/geliopat/FlClashZ/releases/latest/download/manifest.json) 检查稳定版更新，其中包含版本、文件 URL、SHA-256 及 Ed25519 签名。指定版本的清单位于 `releases/download/v<版本>/manifest.json`。

安装程序在替换文件前结束正在运行的 FlClashZ，并保留设置。Windows CI 在发布前检查便携版启动、安装、运行中升级以及与 FlClashX 的隔离。

> [!IMPORTANT]
> 从 1.0.0 升级时，请手动覆盖安装 1.0.1 或更新版本：旧版本没有内置清单验证公钥。自 1.0.1 起已内置公钥。应用内更新与上游源码同步相互独立。

## 组件

| 组件 | 1.5.0 中的版本 | 来源 |
| --- | --- | --- |
| FlClashX（基础） | `0.5.12` | [pluralplay/FlClashX](https://github.com/pluralplay/FlClashX) |
| Mihomo（随 FlClashX 集成） | `v1.19.35-z.1` | [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) |
| Zapret2（winws2 引擎） | 包含于 Flowseal 2.0.0 压缩包 | [bol-van/zapret2](https://github.com/bol-van/zapret2) |
| Flowseal | `2.0.0` | [Flowseal/zapret-discord-youtube](https://github.com/Flowseal/zapret-discord-youtube) |
| Lua/BAT 策略 | `8dd17fcbcca4` | [geliopat/zapret2-gui](https://github.com/geliopat/zapret2-gui/tree/8dd17fcbcca405a50f497a6e2346ca263901d775) |

## 开发与同步

**仅手动同步。** `main` 是 FlClashX 的纯镜像；`fix/zapret2-stability` 是 FlClashZ 的开发分支。Mihomo 仅随 FlClashX 集成，包括其内核补丁和依赖。

[手动同步](https://github.com/geliopat/FlClashZ/actions/workflows/flclashz-upstream-sync.yml) 创建独立的 `sync/flclashz-*` 候选分支，检查 Zapret2 和 Flowseal 的固定版本，对本项目分支中的策略进行三方合并并记录冲突。无变化时跳过构建。合并和发布均由维护者另行决定。

[同步文档（俄语）](docs/upstream-sync.md) · [Windows 验证](https://github.com/geliopat/FlClashZ/actions/workflows/zapret-windows-validation.yml) · [发布工作流](https://github.com/geliopat/FlClashZ/actions/workflows/flclashz-release.yml)

## 从源码构建

需要 Flutter 3.47.6、Go 1.27.1、Rust（rustup）、带 C++ 桌面开发组件的 Visual Studio 以及 Inno Setup 6。

```powershell
git clone --branch fix/zapret2-stability https://github.com/geliopat/FlClashZ.git
cd FlClashZ
flutter pub get
./scripts/setup_zapret.ps1
dart setup.dart windows --env stable --arch amd64 --targets zip,exe -v
```

软件包位于 `dist/`。本地构建如需验证签名更新，需要通过 `FLCLASHZ_UPDATE_PUBLIC_KEY` 提供可信公钥。私钥保存在 GitHub Actions secrets 中，不进入源码。

[Windows 验证](https://github.com/geliopat/FlClashZ/actions/workflows/zapret-windows-validation.yml) · [发布工作流](https://github.com/geliopat/FlClashZ/actions/workflows/flclashz-release.yml)

## 致谢与许可证

分支维护者：[geliopat](https://github.com/geliopat)。保留上游作者及许可证信息：

- [FlClashX](https://github.com/pluralplay/FlClashX) — upstream client, pluralplay.
- [FlClash](https://github.com/chen08209/FlClash) — original client, chen08209.
- [Mihomo](https://github.com/MetaCubeX/mihomo)
- [Zapret2](https://github.com/bol-van/zapret2)
- [Flowseal](https://github.com/Flowseal/zapret-discord-youtube)
- [zapret2-gui](https://github.com/mqclass/zapret2-gui) / [strategy fork](https://github.com/geliopat/zapret2-gui)

[GPL-3.0](LICENSE)。第三方组件遵循其各自的许可条款。

[问题反馈](https://github.com/geliopat/FlClashZ/issues) · [版本历史](https://github.com/geliopat/FlClashZ/releases)

欢迎为项目点亮 ⭐。
