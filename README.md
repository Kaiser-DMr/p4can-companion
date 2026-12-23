<!-- README_SYNC: source=working-tree; updated=2026-12-23 -->
<p align="center">简体中文 · <a href="./README_EN.md">English</a></p>

<div align="center">
<img src="docs/screenshots/icon.png" width="108" alt="P4管家图标">

# P4管家 · P4CAN Companion

P4-CAN Universal 与 T2CAN Universal 的原生 iOS / iPadOS / macOS 控制台：看实时车况、改灯光与驾驶功能、把手机当码表，并在锁屏与灵动岛显示车辆状态。

<a href="https://github.com/Kaiser-DMr/p4can-companion/stargazers"><img src="https://img.shields.io/github/stars/Kaiser-DMr/p4can-companion?style=flat-square&logo=github&label=Stars" alt="GitHub Stars"></a>
<a href="https://github.com/Kaiser-DMr/p4can-companion/releases/latest"><img src="https://img.shields.io/badge/release-v3.91%20(116)-34C759?style=flat-square" alt="Release 3.91"></a>
<img src="https://img.shields.io/badge/iOS-17%2B%20%2F%20macOS%2014%2B-007AFF?style=flat-square&logo=apple" alt="iOS 17+ / macOS 14+">
<a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-FF9500?style=flat-square" alt="License GPL-3.0"></a>
</div>

**如果它让你的 P4-CAN 用起来顺手，欢迎点一个 Star 方便以后回来，也让更多同样玩这套硬件的朋友找到它；问题与建议直接提 Issue。**

> [!WARNING]
> 本项目与 Tesla, Inc. 无任何关联。App 会通过固件向车辆 CAN 总线注入报文，可能导致报错或功能异常；请只在驻车或封闭场地测试，并遵守当地法律法规。风险自负。

<p align="center"><img src="docs/screenshots/status.png" width="230" alt="状态页"> <img src="docs/screenshots/features.png" width="230" alt="功能页"> <img src="docs/screenshots/lighting.png" width="230" alt="灯光功能"></p>

## 支持什么硬件

| 硬件 | CAN 通道 | App 支持 |
|---|---|---|
| **P4-CAN Universal**（ESP32-P4） | 3 路 TWAI：BODY / CHASSIS / PARTY | 全部功能：灯光、SmartShift、R79、GPIO、电池/胎压/芯片温度、Wi-Fi 中继/电源、功能开关、重启记录等 |
| **T2CAN Universal**（LilyGO T-2Can） | 2 路：MCP2515（CAN A）+ TWAI（CAN B） | 状态、NAG、ISA、DMS、TLSSC、ALC、踏板、预热、R79、FSD、Service Mode 等；P4 专属页面自动隐藏 |

设备型号从 `/api/system/stats` 自动识别（P4 看 `chipModel`，T2 看 `mcpReady`），无需手动切换。所有写入操作都会回读设备状态确认；功能页按固件接口逐个探测，**没有的接口不会留下点进去报错的死入口**。

## 下载与安装

- 从 [Releases](https://github.com/Kaiser-DMr/p4can-companion/releases/tag/v3.91) 下载 ad-hoc IPA，用 AltStore / Sideloadly 等方式以你自己的 Apple ID 重签安装。
- 要求 **iOS / iPadOS 17.0+**；Mac 版为 Mac Catalyst，需 **macOS 14+**。不支持 iOS 15/16（强装会启动闪退）。
- 锁屏 / 灵动岛实时活动要求主 App 与 Widget 使用**同一 Team 签名**。
- App 回到前台时会检查本仓库 Release（每 6 小时最多一次），有新版可跳转更新或忽略该版本。

## 功能

- **状态页**：车辆图、挡位 / AP / NOA / 扭矩、三路 CAN 在线与收发计数、固件版本、电池信息与健康度趋势；支持把手机横放当**仪表台**使用。
- **9 种码表样式**：时空隧道、Plaid 弹射、光爆、环形、极简、赛道、全息座舱、风洞、粒子核心；由真实车速 / 挡位 / 扭矩 / 电量驱动，离线无缓存时不会混入假数据。
- **锁屏 / 灵动岛实时活动**：车图、挡位、电量续航、AP / NOA、总线在线与每秒帧数；App 后台时用静音音频保活继续更新，设备离线或关闭后自动停止。
- **功能页**：灯光（AP 强制远光、动态刹车灯、远光 / 后雾灯爆闪与触发参数、氛围灯）、SmartShift、NAG、ISA、DMS、TLSSC、BlinkA、召唤、ALC、踏板、电池预热、座椅（记忆 / 腰托 / 按摩）、无限距离召唤、胎压、芯片温度、Wi-Fi 中继 / 电源、功能开关（模块总开关）、重启记录、Service Mode、R79 与实验工具等；页面按固件能力显示。
- **S3XY 蓝牙**：按键扫描、配对、连接、单击 / 双击 / 长按动作设置、自动重连与日志导出。
- **TSL9 蓝牙（只读）**：读取另一家 TSL9 模块的车速、挡位、电量、里程、温度与前后备箱状态，也可作为仪表台数据源；不包含任何车控写入。
- **外观与语言**：多车型车图、6 种 App 图标配色；App 界面支持简体中文 / 繁體中文 / English，设备网页语言可单独切换。
- **系统工具**：OTA 固件升级、CAN GPIO 查看与修改、诊断导出、重启、两级重置、恢复出厂设置等。

<p align="center"><img src="docs/screenshots/live-activity.jpg" width="230" alt="锁屏实时活动"> <img src="docs/screenshots/cluster-tunnel.jpg" width="340" alt="时空隧道码表"> <img src="docs/screenshots/cluster-holo.jpg" width="340" alt="全息座舱码表"></p>

## 固件兼容

| 固件 | 支持情况 |
|---|---|
| **本仓库 v3.39.0 基线**（推荐） | 上游 v3.39.0 多语言单包 + 全部自研移植：新版灯光、SmartShift v6、座椅、开门双闪、R79 Hardcore / Summon Test、DCAS、电池 / 胎压 / 芯片温度 / Wi-Fi 中继 / 功能开关 / 重启记录 / SRU 强化。下载：[fw-v3.39.0](https://github.com/Kaiser-DMr/p4can-firmware-ban-reboot-fix/releases/tag/fw-v3.39.0)；源码与文档：[固件仓库](https://github.com/Kaiser-DMr/p4can-firmware-ban-reboot-fix) |
| 本仓库 v3.35.3 各包 | 封禁重启修复 eapnr7 + 爆闪 + 电池 + SRU / 扩展功能；保留用于回滚，旧「前大灯 / 后雾灯爆闪」页仅在这些旧包上出现 |
| baicyber v3.29.3 分支 | 通过 `/api/feifan/*` 兼容「更多功能」与座椅（`feifan/status.seat`） |
| 官方 T2CAN v3.30.x | 两路 CAN、Model S/X 车型与 T2CAN 专属接口 |

App 3.91 起座椅页同时支持新固件的 `/api/seat/stats|config` 与 baicyber 的 `feifan/status.seat`；灯光页对齐 `/api/lighting/stats|update`，不再依赖旧的 `/api/headlight-strobe/*`、`/api/rear-fog-strobe/*`。

## 快速开始

1. 给 P4-CAN / T2CAN 刷好固件，手机连上设备热点 `192.168.4.1`（或同一网络）。
2. 安装并打开 App，自动识别设备家族并拉取 `/api/snapshot`。
3. 默认接线（P4）：`BODY 20/21、CHASSIS 22/23、PARTY 26/27`；X179 线束为 `BODY 4/5、CHASSIS 2/3、PARTY 26/27`。如线束反接，在「系统 → CAN GPIO」调整并确认三路 RX 在线。
4. 需要网页 OTA 时在 App「设置 → 固件升级」选择对应 `.bin`；**不要选 `.merged.bin`**。

## 构建 App

要求 Xcode 16+、iOS 17+ / macOS 14+（Mac Catalyst），无 SPM / CocoaPods 依赖：

```bash
git clone https://github.com/Kaiser-DMr/p4can-companion.git
cd p4can-companion
open P4CANCompanion.xcodeproj
```

- Scheme：`P4CANCompanion`；真机需在 Signing & Capabilities 选择自己的 Team。
- Release 可导出 ad-hoc IPA，用 AltStore / Sideloadly 自签安装。

## 安全与边界

- CAN 注入有风险：错误报文可能让车辆报错或动作异常；**只在驻车或封闭场地使用**，不要在公共道路使用爆闪、强制远光或自动换挡等功能。
- 座椅、换挡、召唤、灯光等会让车辆实际动作，首次使用请在 P 挡并确认周围安全。
- 实时活动保活会额外耗电；车辆离线或关闭实时活动后自动停止。
- 不绕过任何法律法规或车辆安全机制；无任何明示或暗示担保。

## 许可与声明

GPL-3.0，见 [`LICENSE`](LICENSE)。固件基于 [P4can-universal-unlock](https://github.com/06066060606060/P4can-universal-unlock)（GPL-3.0）；第三方组件与素材见 [`NOTICE.md`](NOTICE.md)。车辆图与截图归各自权利人所有，Tesla 商标归 Tesla, Inc. 所有。

**如果这个 App 对你有用，欢迎点 Star；想跟进新版本可 Watch Releases，遇到问题请开 [Issue](https://github.com/Kaiser-DMr/p4can-companion/issues)。**
