import SwiftUI
import Combine

/// Minimal floating window manager for the vertical slice.
@MainActor
final class WindowEngine: ObservableObject {
    static let shared = WindowEngine()

    @Published var windows: [FloatingWindow] = []
    @Published var activeWindowID: UUID?

    struct FloatingWindow: Identifiable, Equatable {
        let id: UUID
        var title: String
        var type: WindowType
        var frame: CGRect
        var zIndex: Int
        var isMinimized: Bool
        var contentURL: URL?

        enum WindowType: String, Equatable {
            case browser
            case placeholder
            case pdf
            case terminal
        }
    }

    init() {
        let demo = FloatingWindow(
            id: UUID(),
            title: "Welcome – SlateDeck",
            type: .placeholder,
            frame: CGRect(x: 80, y: 60, width: 720, height: 480),
            zIndex: 1,
            isMinimized: false,
            contentURL: nil
        )
        windows = [demo]
        activeWindowID = demo.id
    }

    func addWindow(title: String, type: FloatingWindow.WindowType = .placeholder, preferredSize: CGSize = CGSize(width: 640, height: 420)) {
        let maxZ = windows.map(\.zIndex).max() ?? 0
        let new = FloatingWindow(
            id: UUID(),
            title: title,
            type: type,
            frame: CGRect(origin: CGPoint(x: 100 + CGFloat(windows.count) * 30,
                                          y: 80 + CGFloat(windows.count) * 30),
                          size: preferredSize),
            zIndex: maxZ + 1,
            isMinimized: false,
            contentURL: nil
        )
        windows.append(new)
        activeWindowID = new.id
    }

    func bringToFront(_ id: UUID) {
        guard let idx = windows.firstIndex(where: { $0.id == id }) else { return }
        let maxZ = windows.map(\.zIndex).max() ?? 0
        windows[idx].zIndex = maxZ + 1
        activeWindowID = id
    }

    func activateWindow(at point: CGPoint) {
        guard let window = windows
            .filter({ !$0.isMinimized && $0.frame.contains(point) })
            .max(by: { $0.zIndex < $1.zIndex }) else { return }
        bringToFront(window.id)
    }

    func updateFrame(_ id: UUID, frame: CGRect) {
        guard let idx = windows.firstIndex(where: { $0.id == id }) else { return }
        var f = frame
        f.origin.x = max(-f.width + 80, f.origin.x)
        f.origin.y = max(0, f.origin.y)
        windows[idx].frame = f
    }

    func close(_ id: UUID) {
        windows.removeAll { $0.id == id }
        if activeWindowID == id {
            activeWindowID = windows.sorted(by: { $0.zIndex > $1.zIndex }).first?.id
        }
    }

    func minimize(_ id: UUID) {
        guard let idx = windows.firstIndex(where: { $0.id == id }) else { return }
        windows[idx].isMinimized.toggle()
    }
}
