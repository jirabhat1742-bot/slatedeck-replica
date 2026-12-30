# SlateDeck — Clean-Room Replica Pipeline

Clean-room reconstruction of an external-display desktop experience for iPhone/iPad.

**Brand**: SlateDeck  
**Bundle ID**: `com.slatedeck.display`  
**Rules**: No original source, assets, logos or copy. Public sources + this project’s scope only. Local-first. No Private APIs. No DRM/HDCP bypass.

## Pipeline status (2026-12-30)

| Stage | Status | Key output |
|-------|--------|------------|
| 1. Recon | ✅ | `replica/recon.md`, `replica/features.csv` |
| 2. Architect | ✅ | `replica/architecture.md` |
| 3. Design | ✅ | `replica/design/tokens.json` (WCAG pass), `components.md` |
| 4. Build | 📋 Planned | Vertical slice first (see architecture.md) |
| 5. Backend & Security | ✅ | `replica/backend.md` |
| 6. Test | ✅ | `replica/test-plan.md` |
| 7. Diff / Parity | ✅ | `replica/parity.md` |
| 8. Entrepreneur | ✅ | `replica/reviews.csv` + positioning in brand.md |
| 9. Brand | ✅ | `replica/brand.md` |
| 10. Launch | ✅ | `replica/launch/listing.json` |
| 11. Deploy | ✅ | `replica/preflight.md` (release gate) |

## Next real work
Implement the vertical slice described in `architecture.md` (DisplayManager + minimal WindowEngine + trackpad) inside a real Xcode project, then iterate must-have features while keeping the release gate green.

## Repo
https://github.com/jirabhat1742-bot/slatedeck-replica
