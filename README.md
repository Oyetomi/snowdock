<div align="center">

# ❄️ SnowDock

**A cozy, native macOS winter village docked at the bottom of your IDE.**

Falling crystalline snowflakes, sculpted 3D snowbanks, a snowman, a candlelit snow castle, an igloo, frosted pines — and a **Siberian Husky** & **Golden Retriever** playing in the snow while you code.

*Zero Electron • Zero dependencies • 100% click-through • Leaves your code area completely clear*

[![Build macOS](https://github.com/Oyetomi/snowdock/actions/workflows/ci.yml/badge.svg)](https://github.com/Oyetomi/snowdock/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-e5aa72.svg)](LICENSE)
[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-85bdf2.svg)](#requirements)
[![Pure Swift](https://img.shields.io/badge/Swift-AppKit%20%2B%20CoreGraphics-c5a5e9.svg)](#architecture)

<br />

<img src="assets/demo.gif" alt="SnowDock live animation showing Husky and Golden Retriever playing in the snow at the bottom of an IDE" width="900" />

</div>

---

## ✨ Features

- **Strictly docked at the bottom** — Hugs only the bottom strip of your IDE right above the status bar, with a smooth feathered fade so your code editor stays 100% unobstructed.
- **100% click-through & non-activating** — Never steals keyboard focus, never blocks a click, scroll, drag, or hover. Automatically hides the instant you switch away from your IDE (~0.4% idle CPU).
- **Works across 17+ macOS IDEs & terminals** — Automatically detects and aligns to each editor's bottom status bar height (Zed, VS Code, Cursor, Windsurf, Xcode, JetBrains, Ghostty, iTerm2, Warp, and more).
- **Real winter village diorama** — Sculpted multi-layer 3D snowbanks with diamond-dust glints, a cozy Snowman (fluttering knit scarf, waving twig arm, snow-topped hat), a 3-tower candlelit Snow Castle with fluttering pennants, an ice-block Igloo with warm lantern glow, swaying snow-laden alpine pines, and rotating 6-point ice crystal snowflakes.
- **Siberian Husky & Golden Retriever playing in the snow** — Autonomous, coordinated dog behaviors right along the snowdrifts:
  - Trotting & full-speed **snow zoomies** following the exact hill slopes, leaving fading paw prints and frosty breath wisps
  - **Snow-dive fox pounces** (leaping nose-first into the snowbank with wagging tail & kicking paws sticking out, popping up with snow on their nose!)
  - **Play bows**, **snow digging**, **leaping to catch snowflakes**, **wet-dog shake-offs**, **sniffing the Snowman**, **snowball fetch**, **Husky "awoo~" howls** (`♪`), and **cozy snow naps** (curled Husky snow-donut & Golden belly rest).

<div align="center">
  <img src="assets/poses.png" alt="Husky and Golden Retriever snow poses" width="760" />
</div>

---

## 🚀 Quick Install

### Requirements
- **macOS 13+** (Apple Silicon or Intel)
- **macOS Command Line Tools** (`xcode-select --install` if you don't already have `swiftc`)

### One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/Oyetomi/snowdock/main/install.sh | bash
```

### Or build from source

```bash
git clone https://github.com/Oyetomi/snowdock.git
cd snowdock
make install
```

This compiles `SnowDock.app` natively into `~/Applications/SnowDock.app`, installs the `snowdock` CLI wrapper to `~/.local/bin/snowdock`, and launches it right away. Look for **`❄`** in your macOS menu bar and focus your IDE!

### Uninstall

```bash
./uninstall.sh
# or: make uninstall
```

---

## 💻 Supported IDEs & Terminals

SnowDock runs in **Auto** mode by default — it follows you seamlessly between any of these apps and adapts to their bottom status bar height:

| Category | Apps Supported Out of the Box |
| :--- | :--- |
| **Editors & IDEs** | Zed, VS Code, VS Code Insiders, VSCodium, Cursor, Windsurf, Antigravity, Xcode, JetBrains (IntelliJ IDEA, GoLand, PyCharm, WebStorm, RustRover, CLion, Rider, PhpStorm, DataGrip, RubyMine, Android Studio, Fleet), Sublime Text, Nova, Neovide |
| **Terminals** | Ghostty, iTerm2, Warp, Kitty, WezTerm, Alacritty, macOS Terminal |
| **Custom** | Pin to a single IDE or attach to **Every macOS App Window** via **`❄` → Attach To** |

---

## 🎛️ Menu Bar Controls (`❄`)

Click the **`❄`** icon in your macOS menu bar anytime:

- **Snow Enabled** — Toggle visibility with a smooth fade
- **Play with the Dogs** — `⚪ Throw Snowball (Fetch!)`, `💨 Snow Zoomies!`, `🐾 Snow Dive (Fox Pounce!)`, `🎵 Husky Awoo! (Howl)`, `💤 Cozy Snow Nap`
- **Attach To** — Auto (All IDEs & Terminals), a specific IDE only, or every macOS window
- **Bottom Strip Height** — `Compact (105px)` / `Cozy (136px)` / `Tall (190px)`
- **Snowfall Intensity** — `Light Flurry` / `Cozy Snow` / `Heavy Snowfall` / `Blizzard`
- **Lighting Style** — `Auto (Match IDE / System)` / `Crisp Winter Night (Dark)` / `Frosted Daylight (Light)`
- **Toggles** — Husky & Golden Retriever, Winter Sculptures, Cursor Wind Swirl

---

## ⌨️ Optional IDE Shortcut Setup

Running `snowdock` (or `open -g -n -a ~/Applications/SnowDock.app`) starts SnowDock if it isn't running, or cleanly toggles it on/off if it already is.

<details>
<summary><b>Zed</b> — Toggle with <code>Option+S</code></summary>

Add to `~/.config/zed/tasks.json`:
```json
{
  "label": "SnowDock: Toggle Winter Snow",
  "command": "open",
  "args": ["-g", "-n", "-a", "$HOME/Applications/SnowDock.app"],
  "use_new_terminal": false,
  "allow_concurrent_runs": false,
  "reveal": "never",
  "hide": "always"
}
```

Add to `~/.config/zed/keymap.json`:
```json
{
  "context": "Workspace",
  "bindings": {
    "alt-s": ["task::Spawn", { "task_name": "SnowDock: Toggle Winter Snow" }]
  }
}
```

</details>

<details>
<summary><b>VS Code / Cursor / Windsurf</b> — Run via Task</summary>

Add a user task (`Cmd+Shift+P` → `Tasks: Open User Tasks`):
```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "SnowDock: Toggle Winter Snow",
      "type": "shell",
      "command": "open -g -n -a ~/Applications/SnowDock.app",
      "presentation": { "reveal": "never", "panel": "shared" }
    }
  ]
}
```

</details>

<details>
<summary><b>CLI Usage</b></summary>

```bash
snowdock            # Launch or toggle visibility
snowdock --quit     # Quit running SnowDock
snowdock --version  # Print version
```

</details>

---

## 🏗️ Architecture

SnowDock is written in pure Swift (~1,400 lines) with zero third-party packages — only Apple's `AppKit`, `CoreGraphics`, `QuartzCore`, and `Foundation`:

```
Sources/SnowDock/
├── main.swift             # Single-instance guard, CLI flags & launch entrypoint
├── AppDelegate.swift      # Non-activating click-through NSPanel, 30 FPS loop & menu bar
├── WindowTracker.swift    # Multi-IDE CGWindowList tracker & light/dark detection
├── SnowEngine.swift       # Multi-depth snowfall physics, wind, & sculpted drift curves
├── WinterArt.swift        # Snowbanks, crystalline flake sprites, Snowman, Castle, Igloo & Pines
├── WinterDogs.swift       # Husky & Golden Retriever autonomous behavior & snow-puff physics
├── DogArt.swift           # Retina vector art for both dogs, paw prints, breath & snowball
└── SnowOverlayView.swift  # Layered compositor with rounded window-corner clipping
```

---

## 🤝 Contributing

Ideas and PRs are super welcome! New dog breeds (Corgi, Samoyed, Shiba Inu?), new winter props (cozy cabin, lantern post, sled?), more IDEs, or Linux/Windows ports — check out [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

---

## 📄 License

MIT © 2026 [Abiodun Oyetomi](https://github.com/Oyetomi) — see [LICENSE](LICENSE).
