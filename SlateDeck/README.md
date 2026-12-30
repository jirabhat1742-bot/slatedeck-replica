# SlateDeck – Vertical Slice (iOS)

This folder contains the **first vertical slice** of the clean-room SlateDeck client.
`project.yml` is the source of truth; XcodeGen creates the ignored `.xcodeproj`.

## Goal of this slice
Prove the core loop:
1. Detect an external display (UIScene external role)
2. Show a full-resolution desktop surface (no black bars)
3. Render at least one floating window that can be moved
4. Control a pointer on the external display from a virtual trackpad on the device

## Modules implemented
| Module | File | Responsibility |
|--------|------|----------------|
| App entry | `Sources/App/SlateDeckApp.swift` | UIKit scene routing with SwiftUI phone and external-display views |
| DisplayManager | `Sources/Display/DisplayManager.swift` | Scene observation, scale, target FPS |
| WindowEngine | `Sources/Window/WindowEngine.swift` | Single / multi floating window state |
| InputBridge | `Sources/Input/InputBridge.swift` | Virtual trackpad → pointer position |
| Phone UI | `Sources/App/PhoneControlView.swift` | Trackpad + status + scale/FPS controls |
| External UI | `Sources/App/ExternalDesktopView.swift` | Desktop + windows + pointer |

## How to run
1. Install XcodeGen with `brew install xcodegen`.
2. From this directory, run `xcodegen generate --spec project.yml`.
3. Open `SlateDeck.xcodeproj` in Xcode.
4. Select the `SlateDeck` scheme and an iOS 17.6+ simulator or device.
5. Set your Apple development team under **Signing & Capabilities** if running on a device.
6. Build and run with **Product → Run**.

The project is configured as a SwiftUI iOS app with bundle identifier
`com.slatedeck.SlateDeck` and minimum deployment target iOS 17.6. Display output
uses UIKit external-display scene roles and must be tested on a physical device
that supports video output; simulator display behavior is limited. The simulator
workflow verifies compilation only, not hardware display behavior.
The FPS control selects a target value; iOS and the connected display determine the
actual refresh rate.

The **Build iOS Simulator app** GitHub Actions workflow installs XcodeGen, generates
the project, and compiles it on a macOS runner without signing credentials. This
validates the app build, but its simulator output cannot be installed on a physical
iPhone.

## Build an installable IPA
The GitHub Actions workflow **Build signed iOS IPA** creates an Ad Hoc-signed IPA.
Before running it, add these repository Actions secrets:

- `IOS_DISTRIBUTION_CERTIFICATE_BASE64`: base64-encoded Apple Distribution `.p12`
- `IOS_DISTRIBUTION_CERTIFICATE_PASSWORD`: password for that `.p12`
- `IOS_ADHOC_PROVISIONING_PROFILE_BASE64`: base64-encoded Ad Hoc profile for
  `com.slatedeck.SlateDeck`, including the iPhone's registered UDID
- `IOS_TEAM_ID`: Apple Developer Team ID

On macOS, encode the certificate and profile without line breaks using
`base64 -i <file> | tr -d '\n'`, then save those values directly as Actions secrets.
Run the workflow from **Actions → Build signed iOS IPA → Run workflow** and download
the `SlateDeck-IPA` artifact. Install it on an iPhone included in the provisioning
profile. Signing credentials are not stored in the repository.

## Next milestones (from architecture.md)
- Full multi-window management + independent viewport
- Virtual keyboard + real HID
- Smart Search + clipboard TTL
- SSH + Keychain
- StoreKit 2 paywall
- PDF / file sandbox

## Clean-room note
No code, assets or copy from the original XeOS application is present.
