import AppKit
import Foundation

let bundleID = "dev.oyetomi.snowdock"
let appVersion = "1.0.0"

let args = CommandLine.arguments
if args.contains("--version") || args.contains("-v") {
    print("SnowDock \(appVersion)")
    exit(0)
}
if args.contains("--help") || args.contains("-h") {
    print("""
    SnowDock \(appVersion) — Native macOS winter snow, castle, snowman, Husky & Golden Retriever for your IDE.

    Usage:
      SnowDock            Launch SnowDock (or toggle visibility if already running)
      SnowDock --toggle   Toggle snowfall visibility on a running instance
      SnowDock --quit     Quit a running SnowDock instance
      SnowDock --version  Print version
    """)
    exit(0)
}

let myPID = ProcessInfo.processInfo.processIdentifier
let existing = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
    .filter { $0.processIdentifier != myPID && !$0.isTerminated }

if args.contains("--quit") {
    if !existing.isEmpty {
        DistributedNotificationCenter.default().postNotificationName(
            .snowDockQuit,
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )
    }
    exit(0)
}

if !existing.isEmpty {
    DistributedNotificationCenter.default().postNotificationName(
        .snowDockToggle,
        object: nil,
        userInfo: nil,
        deliverImmediately: true
    )
    exit(0)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
