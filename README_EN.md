<!-- README_SYNC: source=working-tree; updated=2026-12-23 -->
<p align="center"><a href="./README.md">简体中文</a> · English</p>

<div align="center">
<img src="docs/screenshots/icon.png" width="108" alt="P4CAN Companion icon">

# P4CAN Companion

A native iOS / iPadOS / macOS console for P4-CAN Universal and T2CAN Universal: live telemetry, CAN feature controls, a phone-as-cluster mode, and Live Activity / Dynamic Island vehicle status.

<a href="https://github.com/Kaiser-DMr/p4can-companion/stargazers"><img src="https://img.shields.io/github/stars/Kaiser-DMr/p4can-companion?style=flat-square&logo=github&label=Stars" alt="GitHub Stars"></a>
<a href="https://github.com/Kaiser-DMr/p4can-companion/releases/latest"><img src="https://img.shields.io/badge/release-v3.91%20(116)-34C759?style=flat-square" alt="Release 3.91"></a>
<img src="https://img.shields.io/badge/iOS-17%2B%20%2F%20macOS%2014%2B-007AFF?style=flat-square&logo=apple" alt="iOS 17+ / macOS 14+">
<a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-FF9500?style=flat-square" alt="License GPL-3.0"></a>
</div>

**If it makes your P4-CAN setup nicer to live with, a Star is appreciated and helps other owners find it. Bugs and ideas are welcome in Issues.**

> [!WARNING]
> Not affiliated with Tesla, Inc. The app sends frames through the firmware onto the vehicle CAN bus, which can cause errors or unexpected vehicle behavior. Test only while parked or on a closed course, and follow local laws. Use at your own risk.

<p align="center"><img src="docs/screenshots/status.png" width="230" alt="Status page"> <img src="docs/screenshots/features.png" width="230" alt="Features page"> <img src="docs/screenshots/lighting.png" width="230" alt="Lighting page"></p>

## Supported hardware

| Hardware | CAN buses | App support |
|---|---|---|
| **P4-CAN Universal** (ESP32-P4) | 3× TWAI: BODY / CHASSIS / PARTY | Everything: lighting, SmartShift, R79, GPIO, battery / TPMS / chip temperature, Wi-Fi relay / power, feature switch, reboot record and more |
| **T2CAN Universal** (LilyGO T-2Can) | 2×: MCP2515 (CAN A) + TWAI (CAN B) | Status, NAG, ISA, DMS, TLSSC, ALC, pedal map, preheat, R79, FSD, Service Mode, etc.; P4-only pages hide automatically |

The device family is detected from `/api/system/stats` (P4 via `chipModel`, T2 via `mcpReady`); no manual switching. Writes are read back to confirm the device state, and feature pages probe each firmware endpoint individually so missing APIs never leave dead entries.

## Download and install

- Grab the ad-hoc IPA from [Releases](https://github.com/Kaiser-DMr/p4can-companion/releases/tag/v3.91) and re-sign with your own Apple ID via AltStore / Sideloadly or similar.
- Requires **iOS / iPadOS 17.0+**; the Mac build is Mac Catalyst and needs **macOS 14+**. iOS 15/16 is unsupported (forced installs crash on launch).
- Live Activity / Dynamic Island requires the main app and the Widget to be signed by the **same Team**.
- When returning to the foreground, the app checks this repo's latest Release (at most once every 6 hours) and offers update / skip / ignore this version.

## Features

- **Status**: vehicle render, gear / AP / NOA / torque, three-bus CAN online state and counters, firmware version, battery info and health trend; also serves as the entry to the **Cluster** mode.
- **9 cluster skins**: Time Tunnel, Plaid Launch, Light Burst, Ring, Minimal, Track, Holo Deck, Wind Tunnel and Particle Core, driven by real speed / gear / torque / battery data; no fake values are blended in while online.
- **Live Activity / Dynamic Island**: vehicle image, gear, battery and range, AP / NOA, bus online state and frames per second. While backgrounded the app keeps polling with silent audio and stops automatically when the device goes offline or the activity is disabled.
- **Features**: lighting (AP forced high beam, dynamic brake light, high-beam / rear-fog strobes with trigger parameters, ambient), SmartShift, NAG, ISA, DMS, TLSSC, BlinkA, summon, ALC, pedal map, battery preheat, seats (memory / lumbar / massage), unlimited summon, TPMS, chip temperature, Wi-Fi relay / power, feature switch (module master switch), reboot record, Service Mode, R79 and lab tools, shown only when the firmware exposes them.
- **S3XY Bluetooth**: scan, pair, connect, single / double / long-press action mapping, auto-reconnect and log export.
- **TSL9 Bluetooth (read-only)**: reads speed, gear, battery, odometer, temperatures and frunk/trunk from a TSL9 module and can feed the cluster; no vehicle-control writes.
- **Appearance and language**: multiple vehicle renders, six app icon colorways; UI in Simplified Chinese / Traditional Chinese / English, with a separate device web language switch.
- **System tools**: OTA firmware update, CAN GPIO view/edit, diagnostics export, reboot, two reset levels and factory reset.

<p align="center"><img src="docs/screenshots/live-activity.jpg" width="230" alt="Lock screen Live Activity"> <img src="docs/screenshots/cluster-tunnel.jpg" width="340" alt="Time Tunnel cluster"> <img src="docs/screenshots/cluster-holo.jpg" width="340" alt="Holo Deck cluster"></p>

## Firmware compatibility

| Firmware | Support |
|---|---|
| **This repo's v3.39.0 baseline** (recommended) | Upstream v3.39.0 multilingual image + all custom ports: new lighting, SmartShift v6, seats, door hazards, R79 Hardcore / Summon Test, DCAS, battery / TPMS / chip temperature / Wi-Fi relay / feature switch / reboot record / SRU hardening. Download: [fw-v3.39.0](https://github.com/Kaiser-DMr/p4can-firmware-ban-reboot-fix/releases/tag/fw-v3.39.0); source and docs: [firmware repo](https://github.com/Kaiser-DMr/p4can-firmware-ban-reboot-fix) |
| This repo's v3.35.3 packages | eapnr7 no-reboot + strobes + battery + SRU / extended features; kept for rollback. The legacy Headlight Strobe / Rear Fog Strobe pages appear only on these older builds |
| baicyber v3.29.3 branch | Compatibility for the extra features and seats (`feifan/status.seat`) via `/api/feifan/*` |
| Official T2CAN v3.30.x | Two CAN buses, Model S/X profiles and T2CAN-specific APIs |

Since app 3.91 the seat page supports both the new firmware's `/api/seat/stats|config` and baicyber's `feifan/status.seat`; lighting uses `/api/lighting/stats|update` and no longer depends on the old `/api/headlight-strobe/*` or `/api/rear-fog-strobe/*` endpoints.

## Quick start

1. Flash your P4-CAN / T2CAN firmware, then join the device hotspot `192.168.4.1` (or the same network).
2. Install and open the app; it detects the device family and reads `/api/snapshot` automatically.
3. Default wiring (P4): `BODY 20/21, CHASSIS 22/23, PARTY 26/27`; X179 harness `BODY 4/5, CHASSIS 2/3, PARTY 26/27`. For a reversed harness, adjust under System → CAN GPIO and confirm all three RX buses come online.
4. For web OTA, pick the matching `.bin` under Settings → Firmware update; **do not select `.merged.bin`**.

## Build the app

Requires Xcode 16+, iOS 17+ / macOS 14+ (Mac Catalyst); no SPM or CocoaPods dependencies:

```bash
git clone https://github.com/Kaiser-DMr/p4can-companion.git
cd p4can-companion
open P4CANCompanion.xcodeproj
```

- Scheme: `P4CANCompanion`; for a physical device pick your team under Signing & Capabilities.
- Release builds can be exported as an ad-hoc IPA and re-signed with AltStore / Sideloadly.

## Safety and limits

- CAN injection is risky: malformed frames can cause vehicle errors or unexpected movement. **Use only while parked or on a closed course**; do not use strobes, forced high beam or automatic shifting on public roads.
- Seats, shifting, summon and lighting can physically move the vehicle; test first in Park and check the surroundings.
- Live Activity keep-alive costs extra battery; it stops automatically when the vehicle goes offline or the activity is turned off.
- Nothing here bypasses laws or vehicle safety mechanisms; no warranty of any kind.

## License and notices

GPL-3.0, see [`LICENSE`](LICENSE). Firmware is based on [P4can-universal-unlock](https://github.com/06066060606060/P4can-universal-unlock) (GPL-3.0); third-party components and assets are listed in [`NOTICE.md`](NOTICE.md). Vehicle imagery and screenshots belong to their respective owners; Tesla is a trademark of Tesla, Inc.

**If this app is useful to you, a Star is appreciated; Watch Releases to follow new builds, and open an [Issue](https://github.com/Kaiser-DMr/p4can-companion/issues) when something breaks.**
