import SwiftUI
import UIKit

@MainActor
@main
final class SlateDeckApp: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting session: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let isExternalDisplay = session.role == .windowExternalDisplay ||
            session.role == .windowExternalDisplayNonInteractive
        let configuration = UISceneConfiguration(
            name: isExternalDisplay ? "External Display" : "Phone",
            sessionRole: session.role
        )
        if isExternalDisplay {
            configuration.delegateClass = ExternalDisplaySceneDelegate.self
        } else {
            configuration.delegateClass = PhoneSceneDelegate.self
        }
        return configuration
    }
}

@MainActor
final class PhoneSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let rootView = PhoneControlView()
            .environmentObject(DisplayManager.shared)
            .environmentObject(WindowEngine.shared)
            .environmentObject(InputBridge.shared)
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(rootView: rootView)
        window.makeKeyAndVisible()
        self.window = window
    }
}

@MainActor
final class ExternalDisplaySceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let rootView = ExternalDesktopView()
            .environmentObject(DisplayManager.shared)
            .environmentObject(WindowEngine.shared)
            .environmentObject(InputBridge.shared)
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(rootView: rootView)
        window.makeKeyAndVisible()
        self.window = window
        DisplayManager.shared.setExternalWindowScene(windowScene)
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        DisplayManager.shared.setExternalWindowScene(nil)
        window = nil
    }
}
