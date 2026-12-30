# Architecture: SlateDeck (clean-room rebuild of XeOS External Display Desktop core features)

## Stack

| layer | choice | why |
| --- | --- | --- |
| Client | SwiftUI + UIKit Multi-Scene (iOS 17.6+) | Matches original platform; required for UISceneSession.Role.windowExternalDisplay and proper external display handling |
| Window / Display | DisplayManager + WindowEngine (custom) | Detect external scenes, manage scale/FPS, floating windows with independent viewport |
| Input | InputBridge (HID + virtual trackpad/keyboard) | Unify hardware HID with on-device overlays |
| Search / Clipboard | CommandPalette (local) | Local-first Smart Search + TTL clipboard history |
| Secrets | SessionVault (Keychain) | Store only host/port/label for SSH; never plaintext secrets |
| Billing | StoreKit 2 (BillingService) | Transaction.currentEntitlements for Free / Pro / Lifetime; no server required for core |
| Local persistence | UserDefaults + FileManager + Keychain + (optional) SQLite/Core Data | Layouts, tabs, clipboard history, preferences — all on-device |
| Optional future sync | Metadata-only (e.g. CloudKit or Supabase) | Only non-secret layout metadata; never required |
| Backend (optional) | None for core product | Local-first by design; server only if future cross-device metadata sync is added |
| Hosting / distribution | App Store | Native iOS app |

No web frontend for the core experience. No mandatory auth or remote account.

## Schema (local + optional future)

Core data is local. For optional future metadata sync we define a minimal schema.

### Local (on-device)

- DisplaySession (in-memory + snapshot)
- Window / Tab state (bounds, z-index, type, content reference)
- ClipboardItem (content, category, createdAt, expiresAt)
- SSHProfile (id, label, host, port) — secrets in Keychain only
- Entitlement cache (from StoreKit)
- LayoutSnapshot (windows + scale + fps)

### Optional future Postgres (metadata only)

```sql
-- Only if cross-device layout sync is later enabled
create table layout_snapshots (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,  -- from future auth
  device_id text not null,
  payload jsonb not null,  -- windows metadata only, no secrets
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on layout_snapshots (user_id, updated_at desc);
-- RLS: user can only read/write own rows
```

Access rules: entirely local for core. Future RLS if sync is added.

## API / Surfaces

Because the product is local-first, there are almost no network routes for core features.

| surface | does | who | input | output | flow |
| --- | --- | --- | --- | --- | --- |
| StoreKit 2 | purchase / restore / currentEntitlements | any user | productId | Transaction / Entitlement | F07 |
| Keychain | store/retrieve SSH secrets | the app | host/port/label + secret | success / error | F05 |
| System (UIScene) | external display connect/disconnect | system | scene session | DisplaySession | F01 |
| Local file sandbox | download / open / annotate | the app | URL / data | file handle | F06 |
| (Future) CloudKit / sync | push/pull layout metadata | authenticated user | LayoutSnapshot | ack | optional |

Webhooks: none required for core.  
Jobs: local TTL cleanup for clipboard (on launch / periodic), StoreKit transaction observer.

## The parts that bite

- **External display lifecycle**: UISceneSession roles, multiple scenes, orientation, disconnection mid-session, temperature/FPS throttling on device.
- **Window engine + independent viewport**: z-order, resize constraints, phone screen vs external content separation, free-tier window limits.
- **Input bridge**: simultaneous HID + virtual trackpad, gesture conflicts, IME (especially CJK), Air Mouse style pointing.
- **StoreKit 2 edge cases**: sandbox vs production, restore, expiration, family sharing, offline entitlement cache.
- **Local-first consistency**: clipboard TTL, layout snapshots surviving app kill, Keychain availability.
- **Sandbox file handling**: large downloads, PDF annotation persistence, no escape from container.
- **No private APIs**: must stay within public UIKit/SwiftUI + StoreKit; any undocumented display behaviour is forbidden.

## Build order

1. **Vertical slice (core loop)**  
   - Screens: S01 (connection), S02 (desktop shell minimal), S03 (basic trackpad)  
   - Modules: DisplayManager (detect + basic scale), minimal WindowEngine (one floating window), InputBridge (trackpad only)  
   - Prove: connect external display → see content without black bars → control with trackpad.

2. **Must-haves (from features.csv)**  
   - Full scale + FPS control  
   - Multiple floating windows/tabs + independent viewport  
   - Virtual keyboard + HID support  
   - Smart Search + clipboard TTL  
   - SSH Terminal + SessionVault (Keychain)  
   - Sandboxed downloads + basic PDF viewer  
   - StoreKit 2 Free/Pro/Lifetime + paywall (S09)

3. **Should-haves**  
   - Window overview/switcher  
   - HID diagnostics  
   - Category filters in search  
   - VSCode Remote Tunnels  
   - Camera/mic forwarding  
   - External screenshot + recording  
   - Office preview, ad blocker, install-as-app

4. **Could-haves + later fixes**  
   - iPhone Duo secondary display, virtual displays, status bar customisation, IME polish  
   - Any pain points discovered by replica-entrepreneur

Each milestone updates `features.csv` `clone` column and is gated by the release checklist in the original pipeline.

## Summary

- **Stack**: Native SwiftUI + UIKit Multi-Scene, StoreKit 2, Keychain, local persistence. No mandatory backend.
- **Tables / entities**: 6 core local entities; optional 1 sync table later.
- **Routes**: Essentially zero network routes for core product.
- **Riskiest parts**: External display multi-scene lifecycle + scaling, WindowEngine correctness, InputBridge reliability, StoreKit edge cases.
- **Next**: `/replica-design` (tokens + component states + contrast).
