import SwiftUI
import AppKit

@main
struct ClakterApp: App {
    init() {
        // Running from a bare executable still gets a Dock icon and focus.
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("Clakter") {
            ContentView()
                .frame(minWidth: 340, idealWidth: 380, minHeight: 520, idealHeight: 620)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}
