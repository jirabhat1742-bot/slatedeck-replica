import SwiftUI

/// Renders on the external display scene.
/// Vertical slice: desktop background + floating windows + pointer.
struct ExternalDesktopView: View {
    @EnvironmentObject var displayManager: DisplayManager
    @EnvironmentObject var windowEngine: WindowEngine
    @EnvironmentObject var inputBridge: InputBridge

    var body: some View {
        GeometryReader { geo in
            let scale = displayManager.currentScale
            let canvasSize = CGSize(
                width: geo.size.width / scale,
                height: geo.size.height / scale
            )
            ZStack(alignment: .topLeading) {
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.09, blue: 0.12),
                        Color(red: 0.05, green: 0.06, blue: 0.09)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ForEach(windowEngine.windows.sorted(by: { $0.zIndex < $1.zIndex })) { win in
                    if !win.isMinimized {
                        FloatingWindowView(window: win)
                            .environmentObject(windowEngine)
                            .zIndex(Double(win.zIndex))
                    }
                }

                if inputBridge.isPointerVisible {
                    PointerView()
                        .position(inputBridge.pointerPosition)
                        .zIndex(10_000)
                }

                VStack {
                    HStack {
                        Text("SlateDeck")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.7))
                        Spacer()
                        Text("Target \(displayManager.targetFPS) FPS · Scale \(String(format: "%.2f", displayManager.currentScale))")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    Spacer()
                }
            }
            .frame(width: canvasSize.width, height: canvasSize.height)
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
            .onAppear {
                inputBridge.updateExternalSize(canvasSize)
                windowEngine.canvasSize = canvasSize
                inputBridge.resetPointerToCenter()
                displayManager.refreshConnectionState()
            }
            .onChange(of: geo.size) { _, newSize in
                inputBridge.updateExternalSize(
                    CGSize(width: newSize.width / displayManager.currentScale,
                           height: newSize.height / displayManager.currentScale)
                )
                windowEngine.canvasSize = CGSize(
                    width: newSize.width / displayManager.currentScale,
                    height: newSize.height / displayManager.currentScale
                )
            }
            .onChange(of: displayManager.currentScale) { _, newScale in
                inputBridge.updateExternalSize(
                    CGSize(width: geo.size.width / newScale,
                           height: geo.size.height / newScale)
                )
                windowEngine.canvasSize = CGSize(
                    width: geo.size.width / newScale,
                    height: geo.size.height / newScale
                )
            }
            .onChange(of: inputBridge.tapCount) { _, _ in
                windowEngine.activateWindow(at: inputBridge.pointerPosition)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct FloatingWindowView: View {
    let window: WindowEngine.FloatingWindow
    @EnvironmentObject var windowEngine: WindowEngine
    @State private var dragOffset: CGSize = .zero

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Circle().fill(Color.red.opacity(0.85)).frame(width: 10, height: 10)
                        .onTapGesture { windowEngine.close(window.id) }
                    Circle().fill(Color.yellow.opacity(0.85)).frame(width: 10, height: 10)
                        .onTapGesture { windowEngine.minimize(window.id) }
                    Circle().fill(Color.green.opacity(0.85)).frame(width: 10, height: 10)
                }
                Text(window.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color(red: 0.16, green: 0.17, blue: 0.21))
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation
                    }
                    .onEnded { value in
                        let newFrame = window.frame.offsetBy(
                            dx: value.translation.width,
                            dy: value.translation.height
                        )
                        windowEngine.updateFrame(window.id, frame: newFrame)
                        windowEngine.bringToFront(window.id)
                        dragOffset = .zero
                    }
            )

            ZStack {
                Color(red: 0.12, green: 0.13, blue: 0.16)
                VStack(spacing: 12) {
                    Image(systemName: "display")
                        .font(.system(size: 36))
                        .foregroundStyle(.blue.opacity(0.7))
                    Text("Vertical Slice")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("External display · no black bars\nControlled by the trackpad on your device")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: window.frame.width, height: window.frame.height)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.45), radius: 18, y: 8)
        // ZStack is topLeading-aligned, so .offset places the view's
        // center at (center + offset). Convert the stored top-left frame
        // origin into a center-based offset, then add the live drag delta.
        .offset(
            x: window.frame.midX - window.frame.width / 2 + dragOffset.width,
            y: window.frame.midY - window.frame.height / 2 + dragOffset.height
        )
        .onTapGesture {
            windowEngine.bringToFront(window.id)
        }
    }
}

struct PointerView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.15))
                .frame(width: 22, height: 22)
            Circle()
                .fill(Color.white)
                .frame(width: 8, height: 8)
                .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
        }
        .allowsHitTesting(false)
    }
}
