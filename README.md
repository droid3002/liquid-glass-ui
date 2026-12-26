# Liquid Glass UI

A fullscreen, iOS 26–inspired **liquid glass** alternative UI for jailbroken iOS, built with [Theos](https://github.com/theos/theos) and distributed as a `.deb`.

Frosted-glass panels, vivid blurred liquid blobs, a bento-grid tile layout, glossy specular highlights, a live clock, and vibrancy-styled text throughout.

## Project structure

```
LiquidGlassUI/
├── .github/workflows/build.yml   # GitHub Actions: compiles + packages the .deb
├── Makefile                      # Theos application makefile
├── control                       # Debian package metadata (DEBIAN/control)
├── main.m
├── AppDelegate.h / AppDelegate.m
├── LiquidGlassViewController.h / LiquidGlassViewController.m   # fullscreen glass UI
├── GlassPanelView.h / GlassPanelView.m                         # frosted glass panel
├── AppTileView.h / AppTileView.m                               # bento-grid app tile
├── BlobView.h / BlobView.m                                     # colored blurred blob
└── README.md
```

## Build locally (Theos)

Requires a working Theos toolchain with an iOS SDK.

```bash
# export THEOS to your theos installation, e.g.:
export THEOS=/opt/theos
export SDKROOT=iphoneos

make package
```

This produces `LiquidGlass_1.0.0-1_iphoneos-arm64.deb` (or `*.deb`) in the project folder.

## Install on a jailbroken device

Copy the `.deb` to the device and install with any package manager:

```bash
# via SSH / terminal on the device
dpkg -i LiquidGlass_1.0.0-1_iphoneos-arm64.deb
```

Or install via **Sileo / Cydia / Installer** by adding the deb to your repo or importing it directly. The app installs to `/Applications/LiquidGlass.app` and launches like any other fullscreen app.

> Note: on some jailbreaks unsigned `/Applications` apps require **AppSync Unified** (or a similar unsigned-app enabler) to launch. Signing the bundle with a valid identity/entitlements avoids this entirely.

## GitHub Actions CI

Push to `main` (or run the workflow manually) and the `build` job:

1. Selects the Xcode 16 SDK on a `macos-15` runner.
2. Clones Theos.
3. Runs `make package`.
4. Uploads the resulting `.deb` as a workflow artifact (`liquid-glass-ui-deb`).

Download the artifact from the Actions run page and install it on your device as shown above.

## Design notes (iOS 26 liquid glass)

- `UIVisualEffectView` with `systemUltraThinMaterial` / `systemMaterial` for frosted glass.
- Thin white borders + top-edge specular gradient for the "pane of glass" edge.
- Large corner radii (24–44 pt) for the soft, rounded look.
- Colorful `BlobView`s with backdrop blur behind the glass create the vivid liquid-blob depth.
- Bento-grid tile layout with a live clock and glass search bar.
- Fullscreen (`prefersStatusBarHidden = YES`), portrait-only.
