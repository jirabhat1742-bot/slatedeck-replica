import SwiftUI

/// Always lives on the device screen.
/// Vertical slice: connection status + virtual trackpad.
struct PhoneControlView: View {
    @EnvironmentObject var displayManager: DisplayManager
    @EnvironmentObject var windowEngine: WindowEngine
    @EnvironmentObject var inputBridge: InputBridge

    @State private var trackpadDrag: CGSize = .zero
    @State private var trackpadDidMove = false

    var body: some View {
        VStack(spacing: 0) {
            statusHeader
            trackpadSurface
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            controlBar
        }
        .background(Color(red: 0.06, green: 0.07, blue: 0.08))
        .preferredColorScheme(.dark)
        .onAppear {
            displayManager.refreshConnectionState()
            // externalScreenSize is the *external* screen's bounds (zero when
            // no external display is connected). Only forward real values so
            // InputBridge never clamps the pointer to the phone's own size.
            if displayManager.isExternalConnected,
               displayManager.externalScreenSize != .zero {
                inputBridge.updateExternalSize(displayManager.externalScreenSize)
            }
        }
        .onChange(of: displayManager.externalScreenSize) { _, newSize in
            // Don't reset the pointer on every size change — that would snap
            // it back to the center while the user is mid-gesture. The
            // external view owns centering when it first appears.
            guard displayManager.isExternalConnected, newSize != .zero else { return }
            inputBridge.updateExternalSize(newSize)
        }
    }

    private var statusHeader: some View {
        HStack {
            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
            Text(statusText)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.primary)
            Spacer()
            if displayManager.isExternalConnected {
                Text("\(Int(displayManager.externalScreenSize.width))×\(Int(displayManager.externalScreenSize.height))")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(red: 0.09, green: 0.10, blue: 0.13))
    }

    private var trackpadSurface: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.11, green: 0.12, blue: 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
                .padding(16)

            VStack {
                Spacer()
                Text("Trackpad")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary.opacity(0.6))
                Text(inputBridge.lastGesture)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .padding(.top, 4)
                Spacer()
            }

            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            if hypot(value.translation.width, value.translation.height) > 4 {
                                trackpadDidMove = true
                            }
                            let delta = CGSize(
                                width: value.translation.width - trackpadDrag.width,
                                height: value.translation.height - trackpadDrag.height
                            )
                            inputBridge.handleTrackpadDrag(translation: delta)
                            trackpadDrag = value.translation
                        }
                        .onEnded { _ in
                            if !trackpadDidMove {
                                inputBridge.handleTrackpadTap()
                            }
                            trackpadDidMove = false
                            trackpadDrag = .zero
                        }
                )
        }
    }

    private var controlBar: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Scale \(String(format: "%.2f", displayManager.currentScale))")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Slider(value: Binding(
                    get: { displayManager.currentScale },
                    set: { displayManager.setScale($0) }
                ), in: 0.5...2.0, step: 0.05)
                .tint(.blue)
            }

            Picker("FPS", selection: Binding(
                get: { displayManager.targetFPS },
                set: { displayManager.setFPS($0) }
            )) {
                ForEach(displayManager.availableFPS, id: \.self) { fps in
                    Text("\(fps)").tag(fps)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 140)

            Button {
                windowEngine.addWindow(title: "New Window")
            } label: {
                Image(systemName: "plus.rectangle")
                    .font(.system(size: 18, weight: .medium))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.blue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(red: 0.09, green: 0.10, blue: 0.13))
    }

    private var statusColor: Color {
        switch displayManager.connectionStatus {
        case .connected: return .green
        case .connecting: return .yellow
        case .unsupported: return .red
        case .disconnected: return .gray
        }
    }

    private var statusText: String {
        switch displayManager.connectionStatus {
        case .connected: return "External display connected"
        case .connecting: return "Connecting…"
        case .unsupported: return "Display not supported"
        case .disconnected: return "No external display"
        }
    }
}
