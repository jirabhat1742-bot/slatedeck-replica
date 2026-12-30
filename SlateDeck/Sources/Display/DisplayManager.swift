import SwiftUI
import Combine
import UIKit
import QuartzCore

/// Detects external displays via UIScene and manages scale + target FPS.
/// Clean-room implementation – no private APIs.
@MainActor
final class DisplayManager: ObservableObject {
    static let shared = DisplayManager()

    @Published var isExternalConnected: Bool = false
    @Published var currentScale: CGFloat = 1.0
    @Published var targetFPS: Int = 60
    @Published var availableFPS: [Int] = [30, 60, 120]
    @Published var connectionStatus: ConnectionStatus = .disconnected
    @Published var externalScreenSize: CGSize = .zero

    enum ConnectionStatus: String {
        case disconnected
        case connecting
        case connected
        case unsupported
    }

    private var cancellables = Set<AnyCancellable>()
    private weak var externalWindowScene: UIWindowScene?

    private init() {
        observeScenes()
        currentScale = 1.0
    }

    func setScale(_ scale: CGFloat) {
        let clamped = max(0.5, min(2.0, scale))
        currentScale = clamped
    }

    func setFPS(_ fps: Int) {
        guard availableFPS.contains(fps) else { return }
        targetFPS = fps
        applyTargetFrameRate()
    }

    func setExternalWindowScene(_ scene: UIWindowScene?) {
        externalWindowScene = scene
        applyTargetFrameRate()
    }

    func refreshConnectionState() {
        let scenes = UIApplication.shared.connectedScenes
        let external = scenes.first { scene in
            guard let windowScene = scene as? UIWindowScene else { return false }
            if #available(iOS 16.0, *) {
                return windowScene.session.role == .windowExternalDisplay ||
                       windowScene.session.role == .windowExternalDisplayNonInteractive
            }
            return false
        }

        if let externalScene = external as? UIWindowScene {
            externalWindowScene = externalScene
            isExternalConnected = true
            connectionStatus = .connected
            externalScreenSize = externalScene.screen.bounds.size
            updateAvailableFrameRates(for: externalScene.screen.maximumFramesPerSecond)
        } else {
            externalWindowScene = nil
            isExternalConnected = false
            connectionStatus = .disconnected
            externalScreenSize = .zero
            availableFPS = [30, 60, 120]
        }
    }

    private func updateAvailableFrameRates(for maximum: Int) {
        let supportedRates = [30, 60, 120].filter { $0 <= maximum }
        availableFPS = supportedRates.isEmpty ? [30] : supportedRates
        if !availableFPS.contains(targetFPS) {
            targetFPS = availableFPS.last ?? 30
            applyTargetFrameRate()
        }
    }

    private func applyTargetFrameRate() {
        guard #available(iOS 15.0, *), let externalWindowScene else { return }
        let rate = Float(targetFPS)
        externalWindowScene.preferredFrameRateRange = CAFrameRateRange(
            minimum: rate,
            maximum: rate,
            preferred: rate
        )
    }

    private func observeScenes() {
        NotificationCenter.default.publisher(for: UIScene.didActivateNotification)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.refreshConnectionState()
                }
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIScene.didDisconnectNotification)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.refreshConnectionState()
                }
            }
            .store(in: &cancellables)
    }
}
