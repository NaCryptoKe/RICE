# JINX — Custom Android Environment (`SKILLS.md`)

> Living technical & design reference for Project JINX. Updated as architecture, tokens, and platform decisions evolve.

---

## 1. Target Hardware & Environment
- **Device:** Motorola `moto g(7) power` (codename: `ocean`)
- **OS:** Android 10 (API 29), Build `QPOS30.52-29-7-6`
- **Bootloader:** Unlockable (`ro.oem_unlock_supported=1`, `sys.oem_unlock_allowed=1`), currently locked
- **Strategy:** Build **non-root first** (custom Launcher + Widgets + Companion App + Shizuku/ADB where needed). Bootloader unlock / Magisk root reserved only for Phase 4+ if deep SystemUI/Lockscreen replacement is desired.
- **Ecosystem (HexLink):** Arch Linux (Hyprland) + Windows + Android (`ocean`), local-only P2P (BLE + Wi-Fi Direct / mDNS / local sockets), zero cloud.

---

## 2. Visual Design System & Color Tokens

| Token Name | Hex | Semantic Role |
|---|---|---|
| `JinxBgPrimary` | `#10131D` | Midnight Ink — main background |
| `JinxBgSurface` | `#1C202B` | Deep Zaun — secondary surfaces, cards, drawers |
| `JinxPanel` | `#343B48` | Gunmetal — panels, borders, mechanical plates |
| `JinxAccentPrimary` | `#238BD2` | Jinx Blue — primary interactive accent |
| `JinxHighlightActive` | `#63D8F2` | Electric Cyan — active, connected, energized states |
| `JinxAccentSecondaryBlue` | `#8EBCE5` | Powder Blue — secondary blue details |
| `JinxAccentPink` | `#E84B91` | Hot Pink — contrast, personality, secondary accent |
| `JinxSelectedDetail` | `#B82F78` | Neon Magenta — selected/pressed details |
| `JinxTextPrimary` | `#E6E1E2` | Dirty White — primary text & numerals |
| `JinxTextSecondary` | `#8E929E` | Muted Grey — secondary labels, metadata |
| `JinxWarning` | `#E58A42` | Warning Orange — warnings, caution labels |
| `JinxSpecial` | `#A6C84B` | Toxic Green — special indicators (sparingly) |

**Rules:**
- Dark backgrounds dominate; never make every element glow.
- Cyan = active/connected/energized; Pink = contrast/selection/personality.
- Intentional irregularity (chamfered corners, slight rotation `±1.5°`, bolts/wires) must never compromise touch targets (`>= 48dp`) or text legibility.

---

## 3. Typography System
1. **Display:** *Rubik Glitch* / *Chakra Petch* / *Black Ops One* (Google Fonts, OFL-1.1) — Clock, large headings, widget numerals.
2. **Interface:** *Space Grotesk* or *Inter* (Google Fonts, OFL-1.1) — App labels, settings, notifications, system info.
3. **Handwritten:** *Permanent Marker* or *Caveat* (Google Fonts, OFL-1.1) — Small annotations, graffiti notes, widget captions only. Never for system info or paragraphs.

---

## 4. Architecture & Tech Stack
- **Language:** Kotlin
- **UI:** Jetpack Compose (Material 3 stripped/overridden with custom Jinx theme & `Canvas` drawing)
- **Min SDK:** 29 (Android 10 — matches `ocean` natively)
- **Target SDK:** 34+ (while respecting API 29 runtime behavior)
- **Modules (Planned):**
  - `:app` — Launcher (`HOME` intent), Home Screen, App Drawer
  - `:core:designsystem` — Color tokens, typography, custom `Canvas` shapes (bolts, wires, chamfered plates, spray-paint)
  - `:core:motion` — Mechanical springs, flicker/flash specs, performance guards
  - `:feature:widgets` — Custom Compose & `AppWidgetProvider` gadgets
  - `:feature:hexlink` — BLE discovery, Wi-Fi Direct / local socket transport, clipboard/file/notification sync
  - `:feature:system` — NotificationListenerService, Shizuku/ADB bridges, Quick Settings tiles

---

## 5. Android API & Platform Boundaries (API 29)
- **Standard APIs:** Custom Launcher (`CATEGORY_HOME`), App Drawer, Home Widgets, `TileService` (custom QS tiles), `NotificationListenerService` (read/sync notifications), BLE (`BluetoothLeScanner`), Wi-Fi Direct (`WifiP2pManager`).
- **ADB / Shizuku (No Root):** Grant `WRITE_SECURE_SETTINGS`, `DUMP`, `PACKAGE_USAGE_STATS`, immersive mode, animation scale tweaks.
- **Root / Custom ROM Only:** Replacing AOSP `SystemUI` (real Lock Screen, real Notification Shade & built-in QS panel styling), system-wide font/icon-pack injection without launcher.
