import AppKit
import RoughCutKit
import SwiftUI

// RoughCut
//   APP_SNAPSHOT=<dir> RoughCut   save a PNG of the editor and quit
//   RoughCut --selftest           run the model self-test and quit with 0 or 1
//   APP_GRID=1 RoughCut           draw the 4 pt grid and the layout probes

@main
struct RoughCutApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        Window("Rough Cut", id: "main") {
            ContentView(project: .demo)
                .noInitialFocus()
                .preferredColorScheme(.dark)
                .frame(minWidth: 1120, minHeight: 760)
                .overlay { if GridOverlay.enabled { GridOverlay() } }
        }
        .defaultSize(width: 1320, height: 880)
        .windowToolbarStyle(.unifiedCompact)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu("Cut") {
                Button("Listen to flagged joins") {}
                    .keyboardShortcut("l", modifiers: [.command, .shift])
                Button("Render") {}
                    .keyboardShortcut("r", modifiers: .command)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
        if SelfTest.requested { exit(SelfTest.run()) }
        Snapshot.runIfRequested()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

enum SelfTest {
    static var requested: Bool { CommandLine.arguments.contains("--selftest") }

    /// The app's real rules on sample data. Prints PASS per check.
    static func run() -> Int32 {
        let project = Project.demo
        var failures = 0
        func check(_ name: String, _ ok: Bool) {
            print(ok ? "PASS \(name)" : "FAIL \(name)")
            if !ok { failures += 1 }
        }

        check("sample data has two sources", project.sources.count == 2)
        check("every line has at least one take", project.lines.allSatisfy { !$0.takes.isEmpty })
        var chosenAlwaysInLine = true
        for line in project.lines {
            if let chosen = line.chosen, !line.takes.contains(where: { $0.id == chosen }) {
                chosenAlwaysInLine = false
            }
        }
        check("every chosen take belongs to its line", chosenAlwaysInLine)

        let current = project.current
        check("line 3 has three takes across both sources",
              current.takes.count == 3 && current.sourceCount == 2)

        var tieIsOpen = true
        for line in project.lines where line.decision == .tie {
            if line.chosen != nil { tieIsOpen = false }
        }
        check("a tie has no chosen take", tieIsOpen)
        check("take count is 17", project.takeCount == 17)

        return failures == 0 ? 0 : 1
    }
}
