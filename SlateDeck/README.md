# SlateDeck – Vertical Slice (iOS)

This folder contains the **first vertical slice** of the clean-room SlateDeck client.

## Goal of this slice
Prove the core loop:
1. Detect an external display (UIScene external role)
2. Show a full-resolution desktop surface (no black bars)
3. Render at least one floating window that can be moved
4. Control a pointer on the external display from a virtual trackpad on the device

## Modules implemented
| Module | File | Responsibility |
|--------|------|----------------|
| App entry | `Sources/App/SlateDeckApp.swift` | Multi-scene WindowGroup (device + external) |
| DisplayManager | `Sources/Display/DisplayManager.swift` | Scene observation, scale, target FPS |
| WindowEngine | `Sources/Window/WindowEngine.swift` | Single / multi floating window state |
| InputBridge | `Sources/Input/InputBridge.swift` | Virtual trackpad → pointer position |
| Phone UI | `Sources/App/PhoneControlView.swift` | Trackpad + status + scale/FPS controls |
| External UI | `Sources/App/ExternalDesktopView.swift` | Desktop + windows + pointer |

## How to run
1. Create a new Xcode iOS App project (SwiftUI, iOS 17.6+).
2. Replace the default App file with the sources under `Sources/`.
3. In the target’s Info / Scene Manifest, enable external display support if required by the template.
4. Run on a physical device that supports video output, or use the Simulator with an external display simulated via Xcode’s I/O menu (limited).
5. Connect a real monitor / TV via USB-C/HDMI or AirPlay to see the external scene.

## Next milestones (from architecture.md)
- Full multi-window management + independent viewport
- Virtual keyboard + real HID
- Smart Search + clipboard TTL
- SSH + Keychain
- StoreKit 2 paywall
- PDF / file sandbox

## Clean-room note
No code, assets or copy from the original XeOS application is present.
