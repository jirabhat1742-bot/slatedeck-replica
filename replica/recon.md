# Recon map: XeOS External Display Desktop → SlateDeck (iOS)

Scope: External display desktop experience for iPhone/iPad (USB-C/HDMI + AirPlay fallback). Floating windows/tabs with independent viewport, scaling without black bars, FPS control (30/60/120), virtual trackpad + keyboard + HID, Smart Search with TTL clipboard history, sandboxed PDF/file viewer + downloads, SSH terminal + Remote Tunnels, camera/mic forwarding + external screen capture, StoreKit 2 entitlements. Local-first, no mandatory account.
For: Product to sell under new brand SlateDeck (clean-room replica).
Date: 2026-12-30

## Sources

| # | source | URL | notes |
| --- | --- | --- | --- |
| 1 | App Store listing (US/JP/DE etc.) | https://apps.apple.com/us/app/external-display-desktop-xeos/id6758286241 | Screenshots, feature bullets, version history 2.8.x, pricing, compatibility iOS 17.6+ |
| 2 | Official marketing site | https://externaldisplayiphone.com/ | Detailed feature explanations, guides, FAQ, positioning vs black-bar mirroring |
| 3 | Secondary site | https://desktopmodeiphone.com/ | Desktop mode claims, SSH, Smart Search, trackpad |
| 4 | App Store version notes | Various country listings | SSH Terminal, VSCode Remote Tunnels, external screenshots/recording, Smart Search clipboard history, iPhone Duo support |
| 5 | User-provided pipeline | Pasted Text.txt (this project) | Explicit scope, modules, out-of-scope rules, pricing model, release gates |

## Core loop

Connect iPhone/iPad to external display (cable or AirPlay) → get full-resolution desktop without black bars → open floating resizable windows/tabs (browser, files, SSH, etc.) controlled by virtual trackpad/keyboard or HID → use Smart Search and local clipboard → optionally unlock Pro/Lifetime via StoreKit 2.

## Screens

| ID | screen | route / how to reach | purpose | key components | states seen |
| --- | --- | --- | --- | --- | --- |
| S01 | Onboarding / Connection | First launch or after disconnect | Guide cable/AirPlay connection, permissions, mouse/keyboard pairing | Setup steps, permission cards, progress | empty, connecting, success, error (no display) |
| S02 | Desktop Shell (External) | After successful connection | Main multi-window desktop on external display | Window manager, dock, status bar, apps drawer | empty desktop, windows open, overview |
| S03 | Phone Control Surface | Always on device screen | Trackpad / keyboard overlay + mini controls | Virtual trackpad, virtual keyboard, status, quick actions | trackpad mode, keyboard mode, idle |
| S04 | Floating Window / Tab | Opened from dock or search | Browser, web-app, PDF, file, terminal instance | Title bar, resize handles, content viewport, close/min | loading, filled, error, resized |
| S05 | Smart Search / Command Palette | Ctrl+Space or gesture | Search apps/files/clipboard + actions | Search field, category filters, results list, clipboard history | empty, results, no-results |
| S06 | SSH Terminal | From apps drawer or search | Manage remote servers, tunnels | Connection form, terminal view, file browser (remote) | disconnected, connecting, connected, error |
| S07 | File / PDF Viewer | Open file or download | View/annotate PDF, preview Office, manage downloads | Toolbar, annotation tools, download progress | empty, loading, viewing, error |
| S08 | Settings / Display | From status or menu | Scale, FPS, resolution, status bar, shortcuts | Toggles, sliders, lists | default, advanced |
| S09 | Paywall / Entitlements | When hitting free limits | Upgrade Free → Pro / Lifetime | Feature comparison, StoreKit purchase buttons | free, pro, lifetime, restore |
| S10 | HID / Input Diagnostics | Settings or long-press | Diagnose mouse/keyboard, shortcuts | Device list, key log, gesture test | no-device, connected, diagnostic |
| S11 | Screen Capture / Record | Shortcut or menu | Capture or record external display | Preview, save location, controls | idle, recording, saved |
| S12 | Apps Drawer / Dock | Always available on desktop | Launch built-in + installed web apps | Icons, search, pin | populated |

## Flows

```
F01 Connect external display & set scale/FPS
    S01 → S02 (external) + S03 (phone)
    happy path clicks: ~4–6
    edge: no video output support, AirPlay lag, black bars residual, temperature/FPS drop

F02 Open and manage floating windows/tabs
    S02 → S04 (multiple) → window switcher / overview
    happy path clicks: 2–3 per window
    edge: max windows on free tier, resize overflow, z-order, independent viewport

F03 Control with virtual trackpad / keyboard / HID
    S03 + HID devices → pointer/keyboard on S02
    happy path: pair once then automatic
    edge: no mouse → trackpad only, gesture conflicts, Chinese/Japanese IME

F04 Smart Search + clipboard history (TTL)
    S05 from any state
    happy path clicks: 1–2
    edge: empty history, expired TTL items, category filter empty

F05 SSH session + Remote Tunnel
    S06 → connect → terminal / remote files
    happy path: saved profile (host/port/label only)
    edge: Keychain only (no plaintext secret), tunnel fail, auth error

F06 Download / open PDF or file (sandboxed)
    Browser in S04 → download → S07
    happy path: progress then open
    edge: sandbox limit, large file, annotation save

F07 Unlock Pro / Lifetime via StoreKit 2
    Hit free limit → S09 → purchase / restore
    happy path: Transaction.currentEntitlements
    edge: sandbox states, expire, family sharing
```

## Components

| component | variants | states | used on |
| --- | --- | --- | --- |
| Window chrome | floating, maximized, overview | default, resize, drag, focus | S02, S04 |
| Virtual Trackpad | full, mini | idle, tracking, gesture | S03 |
| Virtual Keyboard | full, compact | hidden, shown, IME | S03 |
| Command Palette / Search | full overlay | empty, typing, results | S05 |
| Status bar / HUD | external + phone | normal, recording, low FPS | S02, S03 |
| Dock / Apps drawer | pinned, recent | default, edit | S02, S12 |
| Terminal view | connected, disconnected | — | S06 |
| PDF toolbar | annotate, sign, present | — | S07 |
| Purchase card | Free/Pro/Lifetime | — | S09 |
| Permission / setup card | step | pending, granted, denied | S01 |

## Inferred data model

```
DisplaySession  id, role (external/interactive), resolution, scale, fps, connectedAt
                evidence: S01, S02, DisplayManager module, version notes
                confidence: high

Window / Tab    id, type (browser|pdf|terminal|file|webapp), title, bounds (x,y,w,h), zIndex, viewportState, urlOrPath
                evidence: WindowEngine, floating tabs description, S04
                confidence: high

ClipboardItem   id, contentPreview, category, createdAt, expiresAt (TTL)
                evidence: Smart Search clipboard history, CommandPalette
                confidence: high

SSHProfile      id, label, host, port, (secrets in Keychain only)
                evidence: SessionVault, SSH Terminal feature
                confidence: high

Entitlement     productId (Free|Pro|Lifetime), transactionId, expiresDate?
                evidence: BillingService, StoreKit 2, App Store pricing
                confidence: high

LayoutSnapshot  id, windows[], scale, fps  (local-first, optional future sync metadata only)
                evidence: Local-First section of pipeline
                confidence: medium
```

Relationships: DisplaySession 1-n Window; User (device) 1-n SSHProfile; User 1-1 Entitlement; ClipboardItem local only.

## Feature matrix

See `features.csv`. Must: 8, should: 6, could: 4, skip: several (private APIs, DRM bypass, original branding, network effects).

## Out of scope (cannot or should not be cloned)

- Any source code, assets, logos, marketing copy, or trademarks of XeOS / Marian-Daniel Filipovici
- Private APIs or undocumented iOS display behaviour
- Bypassing DRM / HDCP
- Pulling passwords or secrets from other apps or keychains that are not the user’s explicit Keychain entries for this app
- Server-side account system or remote processing of user content (local-first only)
- Showing other native iOS apps on the external display (iOS restriction)

## Size

Screens ~12, flows 7 core, entities 6. Hard parts: multi-scene external display + scaling/FPS, window engine with independent viewport, HID + virtual input bridge, sandboxed file/PDF, StoreKit 2 + local entitlements. Size: **L**.

Next step: `/replica-architect`
