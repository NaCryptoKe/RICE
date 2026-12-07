# JINX — Development Roadmap (`ROADMAP.md`)

> Living project tracker for Project JINX.

---

## Current Status
- **Phase:** Phase 0 — Discovery, Feasibility & Design Approval
- **Target Device:** Motorola `moto g(7) power` (`ocean`, Android 10 / API 29, bootloader unlockable)
- **Current Milestone:** User approval of Technical Feasibility Report, Visual Direction, and Home Screen Mockup.

---

## Phases

### Phase 0: Discovery & Design Foundation (Current)
- [x] Inspect target device via ADB (`moto g(7) power`, Android 10, API 29, `oem_unlock_supported=1`)
- [x] Create `SKILLS.md` and `ROADMAP.md`
- [ ] Approve visual direction, color/typography tokens, and home screen mockup

### Phase 1: Core Design System & Custom Launcher Shell
- [ ] Scaffold modular Android Kotlin + Jetpack Compose project (Min SDK 29)
- [ ] Implement `:core:designsystem` (Jinx color tokens, 3-tier typography, chamfered/bolted `Canvas` containers)
- [ ] Implement `:core:motion` (mechanical springs, cyan glow, pink selection flash)
- [ ] Build custom Launcher (`CATEGORY_HOME`) with asymmetrical Home Screen & custom dock

### Phase 2: App Drawer & Iconography
- [ ] Build "Improvised Inventory" App Drawer with search, recents, and hand-drawn category labels
- [ ] Implement custom stenciled/industrial icon container system & launch animations

### Phase 3: Widgets & Mini-Gadgets
- [ ] Custom Clock & Date widget
- [ ] Mechanical Battery & Device Info (`ocean`) widget
- [ ] Music, Notes, and Network/Connectivity gadgets

### Phase 4: HexLink Local Ecosystem Sync
- [ ] BLE discovery + Wi-Fi Direct / local socket transport
- [ ] File transfer, clipboard sync, device status, and notification/media bridge with Arch (Hyprland) & Windows

### Phase 5: System Integration (Non-Root → Optional Root)
- [ ] `NotificationListenerService` + custom `TileService` Quick Settings tiles
- [ ] Shizuku/ADB enhancements
- [ ] *(Optional, if bootloader unlocked)* Magisk / LSPosed / SystemUI-level Lock Screen & Shade customization

---

## Known Blockers / Notes
- Android 10 (API 29) lacks `RenderEffect` (added in API 31); use custom `Canvas` gradients/shadows or pre-baked textures for glow/blur effects.
- `moto g(7) power` has mid-range 2019 hardware (Snapdragon 632, 3–4 GB RAM); keep idle animations lightweight and GPU-friendly.
