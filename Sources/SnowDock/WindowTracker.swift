import AppKit
import CoreGraphics
import Foundation

struct KnownIDE: Equatable {
    let id: String
    let displayName: String
    let bundlePrefixes: [String]
    let nameKeywords: [String]
    let statusBarHeight: CGFloat

    func matches(bundleID: String, appName: String) -> Bool {
        let b = bundleID.lowercased()
        let n = appName.lowercased()
        for prefix in bundlePrefixes where !prefix.isEmpty {
            if b.hasPrefix(prefix.lowercased()) { return true }
        }
        for kw in nameKeywords where !kw.isEmpty {
            if n == kw.lowercased() || n.contains(kw.lowercased()) { return true }
        }
        return false
    }
}

enum TargetMode: Equatable {
    case allSupportedIDEs
    case specificIDE(String)
    case anyApp

    var storageValue: String {
        switch self {
        case .allSupportedIDEs: return "auto_ide"
        case .specificIDE(let id): return "ide:\(id)"
        case .anyApp: return "any_app"
        }
    }

    static func from(storageValue: String) -> TargetMode {
        if storageValue == "any_app" { return .anyApp }
        if storageValue.hasPrefix("ide:") {
            return .specificIDE(String(storageValue.dropFirst(4)))
        }
        return .allSupportedIDEs
    }
}

struct TrackedWindowState {
    let isActive: Bool
    let frameAppKit: CGRect?
    let appName: String
    let bundleID: String
    let statusBarHeight: CGFloat
}

enum WindowTracker {
    /// Built-in IDE & terminal catalog with calibrated bottom status bar offsets.
    static let supportedIDEs: [KnownIDE] = [
        KnownIDE(id: "zed", displayName: "Zed", bundlePrefixes: ["dev.zed.Zed"], nameKeywords: ["zed"], statusBarHeight: 27),
        KnownIDE(id: "vscode", displayName: "VS Code", bundlePrefixes: ["com.microsoft.VSCode", "com.vscodium"], nameKeywords: ["visual studio code", "code - insiders", "vscodium"], statusBarHeight: 22),
        KnownIDE(id: "cursor", displayName: "Cursor", bundlePrefixes: ["com.todesktop.230313mzl4w4u92"], nameKeywords: ["cursor"], statusBarHeight: 22),
        KnownIDE(id: "windsurf", displayName: "Windsurf", bundlePrefixes: ["com.exafunction.windsurf"], nameKeywords: ["windsurf"], statusBarHeight: 22),
        KnownIDE(id: "antigravity", displayName: "Antigravity", bundlePrefixes: ["com.google.antigravity"], nameKeywords: ["antigravity"], statusBarHeight: 24),
        KnownIDE(id: "xcode", displayName: "Xcode", bundlePrefixes: ["com.apple.dt.Xcode"], nameKeywords: ["xcode"], statusBarHeight: 26),
        KnownIDE(id: "jetbrains", displayName: "JetBrains IDEs", bundlePrefixes: ["com.jetbrains.", "com.google.android.studio"], nameKeywords: ["intellij", "goland", "pycharm", "webstorm", "rustrover", "clion", "rider", "phpstorm", "datagrip", "rubymine", "android studio", "fleet"], statusBarHeight: 26),
        KnownIDE(id: "sublime", displayName: "Sublime Text", bundlePrefixes: ["com.sublimetext."], nameKeywords: ["sublime text"], statusBarHeight: 24),
        KnownIDE(id: "nova", displayName: "Nova", bundlePrefixes: ["com.panic.Nova"], nameKeywords: ["nova"], statusBarHeight: 24),
        KnownIDE(id: "neovide", displayName: "Neovide", bundlePrefixes: ["com.neovide.neovide"], nameKeywords: ["neovide"], statusBarHeight: 0),
        KnownIDE(id: "ghostty", displayName: "Ghostty", bundlePrefixes: ["com.mitchellh.ghostty"], nameKeywords: ["ghostty"], statusBarHeight: 0),
        KnownIDE(id: "iterm", displayName: "iTerm2", bundlePrefixes: ["com.googlecode.iterm2"], nameKeywords: ["iterm2", "iterm"], statusBarHeight: 0),
        KnownIDE(id: "warp", displayName: "Warp", bundlePrefixes: ["dev.warp.Warp"], nameKeywords: ["warp"], statusBarHeight: 0),
        KnownIDE(id: "kitty", displayName: "Kitty", bundlePrefixes: ["net.kovidgoyal.kitty"], nameKeywords: ["kitty"], statusBarHeight: 0),
        KnownIDE(id: "wezterm", displayName: "WezTerm", bundlePrefixes: ["com.github.wez.wezterm"], nameKeywords: ["wezterm"], statusBarHeight: 0),
        KnownIDE(id: "alacritty", displayName: "Alacritty", bundlePrefixes: ["org.alacritty"], nameKeywords: ["alacritty"], statusBarHeight: 0),
        KnownIDE(id: "terminal", displayName: "macOS Terminal", bundlePrefixes: ["com.apple.Terminal"], nameKeywords: ["terminal"], statusBarHeight: 0),
    ]

    /// Finds the frontmost visible window of the active target IDE/app and converts CG -> AppKit coordinates.
    static func currentWindowState(targetMode: TargetMode) -> TrackedWindowState {
        guard let front = NSWorkspace.shared.frontmostApplication else {
            return TrackedWindowState(isActive: false, frameAppKit: nil, appName: "", bundleID: "", statusBarHeight: 24)
        }

        let selfPID = ProcessInfo.processInfo.processIdentifier
        if front.processIdentifier == selfPID {
            return TrackedWindowState(isActive: false, frameAppKit: nil, appName: "", bundleID: "", statusBarHeight: 24)
        }

        let frontName = front.localizedName ?? ""
        let frontBundle = front.bundleIdentifier ?? ""

        let matchedIDE = supportedIDEs.first { $0.matches(bundleID: frontBundle, appName: frontName) }

        let shouldAttach: Bool
        let barHeight: CGFloat
        switch targetMode {
        case .allSupportedIDEs:
            shouldAttach = matchedIDE != nil
            barHeight = matchedIDE?.statusBarHeight ?? 24
        case .specificIDE(let wantedID):
            shouldAttach = matchedIDE?.id == wantedID
            barHeight = matchedIDE?.statusBarHeight ?? 24
        case .anyApp:
            // Avoid attaching to Finder desktop or Dock
            let excluded = frontBundle == "com.apple.finder" || frontBundle == "com.apple.dock"
            shouldAttach = !excluded
            barHeight = matchedIDE?.statusBarHeight ?? 0
        }

        guard shouldAttach else {
            return TrackedWindowState(isActive: false, frameAppKit: nil, appName: frontName, bundleID: frontBundle, statusBarHeight: barHeight)
        }

        let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]] else {
            return TrackedWindowState(isActive: false, frameAppKit: nil, appName: frontName, bundleID: frontBundle, statusBarHeight: barHeight)
        }

        let primaryScreenHeight = NSScreen.screens.first?.frame.height ?? 1080
        let targetPID = front.processIdentifier

        // CGWindowListCopyWindowInfo returns windows in front-to-back order; pick the frontmost normal window for this PID
        for entry in list {
            guard let pid = entry[kCGWindowOwnerPID as String] as? pid_t, pid == targetPID else { continue }
            let layer = entry[kCGWindowLayer as String] as? Int ?? -1
            guard layer == 0 else { continue }
            guard let boundsDict = entry[kCGWindowBounds as String] as? NSDictionary,
                  let cgRect = CGRect(dictionaryRepresentation: boundsDict) else { continue }
            guard cgRect.width >= 320, cgRect.height >= 200 else { continue }

            let appKitY = primaryScreenHeight - (cgRect.origin.y + cgRect.height)
            let frame = CGRect(x: cgRect.origin.x, y: appKitY, width: cgRect.width, height: cgRect.height)
            return TrackedWindowState(
                isActive: true,
                frameAppKit: frame,
                appName: matchedIDE?.displayName ?? frontName,
                bundleID: frontBundle,
                statusBarHeight: barHeight
            )
        }

        return TrackedWindowState(isActive: false, frameAppKit: nil, appName: frontName, bundleID: frontBundle, statusBarHeight: barHeight)
    }

    /// Infers light vs dark mode for the active IDE (Zed settings aware + macOS appearance fallback).
    static func detectLightTheme(activeBundleID: String) -> Bool {
        if activeBundleID.lowercased().hasPrefix("dev.zed.zed") {
            let path = NSString(string: "~/.config/zed/settings.json").expandingTildeInPath
            if let text = try? String(contentsOfFile: path, encoding: .utf8) {
                if text.contains("\"mode\": \"light\"") || text.contains("\"mode\":\"light\"") {
                    return true
                }
                if text.contains("\"mode\": \"dark\"") || text.contains("\"mode\":\"dark\"") {
                    return false
                }
            }
        }
        let match = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua])
        return match == .aqua
    }
}
