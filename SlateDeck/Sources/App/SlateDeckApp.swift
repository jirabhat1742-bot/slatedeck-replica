import SwiftUI

@main
struct SlateDeckApp: App {
    @StateObject private var displayManager = DisplayManager.shared
    @StateObject private var windowEngine = WindowEngine()
    @StateObject private var inputBridge = InputBridge()

    var body: some Scene {
        // Primary scene – always on the device (phone/iPad) screen
        WindowGroup {
            PhoneControlView()
                .environmentObject(displayManager)
                .environmentObject(windowEngine)
                .environmentObject(inputBridge)
        }

        // External display scene (iOS 16+)
        // Role: .windowExternalDisplay or .windowExternalDisplayNonInteractive
        WindowGroup(id: "external") {
            ExternalDesktopView()
                .environmentObject(displayManager)
                .environmentObject(windowEngine)
                .environmentObject(inputBridge)
        }
        .handlesExternalEvents(matching: ["external"])
    }
}
