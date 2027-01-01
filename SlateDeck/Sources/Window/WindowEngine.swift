import SwiftUI
import Combine

/// Minimal floating window manager for the vertical slice.
@MainActor
final class WindowEngine: ObservableObject {
    static let shared = WindowEngine()

    @Published var windows: [FloatingWindow] = []
    @Published var activeWindowID: UUID?
    /// Logical size of the external canvas, set by ExternalDesktopView.
    /// `.zero` means "not yet known" — frames are left unclamped until then.
    @Published var canvasSize: CGSize = .zero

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
        var size = preferredSize
        if canvasSize != .zero {
            // Keep the new window fully inside the visible canvas.
            size.width = min(size.width, max(320, canvasSize.width - 32))
            size.height = min(size.height, max(240, canvasSize.height - 32))
        }
        let originX = min(100 + CGFloat(windows.count) * 30,
                          max(16, canvasSize.width - size.width - 16))
        let originY = min(80 + CGFloat(windows.count) * 30,
                          max(16, canvasSize.height - size.height - 16))
        let new = FloatingWindow(
            id: UUID(),
            title: title,
            type: type,
            frame: CGRect(origin: CGPoint(x: originX, y: originY), size: size),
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
        if canvasSize != .zero {
            // Keep at least an 80pt grip of the title bar on screen and
            // never push the window past the right/bottom edge.
            f.origin.x = min(max(-f.width + 80, f.origin.x), max(0, canvasSize.width - 80))
            f.origin.y = min(max(0, f.origin.y), max(0, canvasSize.height - 44))
        } else {
            f.origin.x = max(-f.width + 80, f.origin.x)
            f.origin.y = max(0, f.origin.y)
        }
        windows[idx].frame = f
    }

    func close(_ id: UUID) {
        windows.removeAll { $0.id == id }
        if activeWindowID == id {
            activeWindowID = windows.sorted(by: { $0.zIndex > $1.zIndex }).first?.id
        }
    }

    /// Toggles minimized state (the yellow traffic-light button).
    func toggleMinimized(_ id: UUID) {
        guard let idx = windows.firstIndex(where: { $0.id == id }) else { return }
        windows[idx].isMinimized.toggle()
        if windows[idx].isMinimized {
            if activeWindowID == id {
                activeWindowID = windows
                    .filter { !$0.isMinimized }
                    .sorted(by: { $0.zIndex > $1.zIndex })
                    .first?.id
            }
        } else {
            bringToFront(id)
        }
    }

    /// Backward-compatible name used by existing call sites.
    func minimize(_ id: UUID) {
        toggleMinimized(id)
    }
}
