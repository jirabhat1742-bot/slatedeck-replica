# SlateDeck — Clean-Room Replica Pipeline

Clean-room reconstruction of an external-display desktop experience for iPhone/iPad.

**Brand**: SlateDeck  
**Bundle ID**: `com.slatedeck.SlateDeck`
**Rules**: No original source, assets, logos or copy. Public sources + this project’s scope only. Local-first. No Private APIs. No DRM/HDCP bypass.

## Pipeline status (2026-12-30)

| Stage | Status | Key output |
|-------|--------|------------|
| 1. Recon | ✅ | `replica/recon.md`, `replica/features.csv` |
| 2. Architect | ✅ | `replica/architecture.md` |
| 3. Design | ✅ | `replica/design/tokens.json`, `components.md` (contrast verification pending) |
| 4. Build | 🚧 Vertical Slice started | `SlateDeck/project.yml` (XcodeGen source) + Swift sources |
| 5. Backend & Security | ✅ | `replica/backend.md` |
| 6. Test | ✅ | `replica/test-plan.md` |
| 7. Diff / Parity | 🚧 | `replica/parity.md` (feature matrix not yet passed) |
| 8. Entrepreneur | ✅ | Positioning in `replica/brand.md` |
| 9. Brand | ✅ | `replica/brand.md` |
| 10. Launch | ✅ | `replica/launch/listing.json` |
| 11. Deploy | ⚠️ Setup required | `replica/preflight.md`; Pages must be enabled in repository settings |

## Vertical Slice (current)

Location: `SlateDeck/`

Prototype modules:
- `DisplayManager` – external scene detection and requested scale/FPS
- `WindowEngine` – floating windows (move / close / minimise)
- `InputBridge` – virtual trackpad → pointer on external display
- `PhoneControlView` – trackpad + status + controls (device screen)
- `ExternalDesktopView` – desktop + windows + pointer (external display)

The iOS build workflow compiles the app, but external-display behavior still needs
physical-device testing. The browser demo below is a separate simulation.
See `SlateDeck/README.md` for how to open in Xcode and build an IPA.

## Browser demo

The browser preview is a separate, local simulation of the trackpad and desktop UI.
It does not connect to an iPhone or external display. See [`web/README.md`](web/README.md)
for how to run it.

## Repo
https://github.com/jirabhat1742-bot/slatedeck-replica
