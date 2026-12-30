import SwiftUI
import Combine

/// Bridges hardware HID (when present) and the on-device virtual trackpad.
/// Vertical slice focuses on the virtual trackpad only.
@MainActor
final class InputBridge: ObservableObject {
    static let shared = InputBridge()

    @Published var pointerPosition: CGPoint = .zero
    @Published var isPointerVisible: Bool = true
    @Published var trackpadMode: TrackpadMode = .relative
    @Published var lastGesture: String = "idle"
    @Published private(set) var tapCount = 0

    enum TrackpadMode {
        case relative
        case absolute
    }

    var externalSize: CGSize = CGSize(width: 1920, height: 1080)

    func handleTrackpadDrag(translation: CGSize) {
        lastGesture = "drag"
        var newX = pointerPosition.x + translation.width * 1.4
        var newY = pointerPosition.y + translation.height * 1.4
        newX = max(0, min(externalSize.width, newX))
        newY = max(0, min(externalSize.height, newY))
        pointerPosition = CGPoint(x: newX, y: newY)
        isPointerVisible = true
    }

    func handleTrackpadTap() {
        lastGesture = "tap"
        tapCount += 1
    }

    func handleTrackpadTwoFingerScroll(delta: CGSize) {
        lastGesture = "scroll \(Int(delta.height))"
    }

    func resetPointerToCenter() {
        pointerPosition = CGPoint(x: externalSize.width / 2,
                                  y: externalSize.height / 2)
    }

    func updateExternalSize(_ size: CGSize) {
        externalSize = size
        pointerPosition.x = min(pointerPosition.x, size.width)
        pointerPosition.y = min(pointerPosition.y, size.height)
    }
}
