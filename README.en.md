<div align="center">
    <img width="120" height="120" src="assets/images/logo/logo.png">
    <h1>VellaPili</h1>
    <p>A third-party bilibili client, desktop first</p>
</div>

---

## What is this

VellaPili is a fork of [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) with the UI rebuilt for the desktop: a custom 64px rail, a split video page with a collapsible side panel, dark and light themes, and a platinum accent.

**Unofficial client.** Not affiliated with, endorsed by, or connected to bilibili. All video content belongs to its respective owners.

## What changed

- Custom 64px sidebar rail with Lucide icons, hover scale, spring-back selection pill, `]`-shaped edge line
- Video page: forced split layout on desktop, slide-out info panel (280ms, collapsed by default), rounded video card with shadow
- Two themes: dark, and a cream light theme (`#F8F2E2` background, `#EDE2C7` for cards and nested reply boxes)
- Accent: platinum `#E8E0CE` on dark, deep gold `#7A6224` on light
- New open-arc app icon across all platforms
- Upstream's version check disabled (it pointed users at a different project's releases)

## Build

Requires Flutter **3.47.9** (exact — the SDK needs patching) and VS2022 with the Desktop C++ workload.

```powershell
lib/scripts/patch.ps1 -platform windows
flutter pub get
flutter run -d windows
flutter build windows --release
```

## Download

See [Releases](https://github.com/Vellahira/VellaPili/releases).

## Credits & license

Based on [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus), licensed under GPL-3.0. This project is distributed under the same license; full source is in this repository.

```
Copyright (C) 2026 VellaPili contributors
Copyright (C) PiliPlus contributors
Licensed under the GNU General Public License v3.0 — see LICENSE
```
