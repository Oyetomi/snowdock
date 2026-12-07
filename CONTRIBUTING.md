# Contributing to SnowDock ❄️

Contributions of all sizes are welcome! SnowDock is intentionally kept lightweight, dependency-free, and pure Swift so anyone with macOS Command Line Tools can hack on it in seconds.

## Local Development

```bash
git clone https://github.com/Oyetomi/snowdock.git
cd snowdock
make run
```

Every edit to `Sources/SnowDock/*.swift` compiles in ~2 seconds with `make build` (or `make run` to rebuild and relaunch).

## Easy Ways to Contribute

### 1. Add Support for Another IDE or Terminal
Open `Sources/SnowDock/WindowTracker.swift` and add a `KnownIDE` entry to `WindowTracker.supportedIDEs` with its bundle identifier prefix, app name keyword, and bottom status bar height in points (`0` for terminals without a bottom bar).

### 2. Add a New Dog Breed or Winter Animal
- Add a new breed case in `Sources/SnowDock/WinterDogs.swift` (`DogBreed`).
- Define its coat palette, ear silhouette, and tail style in `Sources/SnowDock/DogArt.swift`.

### 3. Add New Winter Sculptures or Animations
Check `Sources/SnowDock/WinterArt.swift` and `Sources/SnowDock/SnowOverlayView.swift` — all props are drawn using CoreGraphics paths & gradients and scale cleanly with the bottom strip height.

## Pull Request Checklist
- Keep SnowDock dependency-free (no CocoaPods/SPM packages required to compile via `scripts/build.sh`).
- Verify `make build` succeeds with zero warnings or errors.
- Keep the overlay strictly non-activating (`ignoresMouseEvents = true`) and docked cleanly to the bottom strip so user code remains unobstructed.
