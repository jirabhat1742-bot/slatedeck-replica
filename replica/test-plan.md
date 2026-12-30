# Test Plan — SlateDeck

Derived from recon flows F01–F07 and release gates.

## Happy paths
- F01 Connect cable → external desktop appears without black bars, scale/FPS adjustable
- F01 AirPlay fallback works
- F02 Open multiple floating windows, resize, reorder, independent content
- F03 Trackpad controls pointer; virtual keyboard types; HID mouse/keyboard work
- F04 Smart Search finds apps/files; clipboard history appears and respects TTL
- F05 Save SSH profile (Keychain), connect, run commands, open remote tunnel
- F06 Download file → open in PDF viewer, annotate, save inside sandbox
- F07 Hit free limit → paywall → purchase Pro/Lifetime → features unlock; Restore works

## Edge cases
- Disconnect display mid-session
- Device temperature / FPS drop
- Max free windows reached
- Expired clipboard items disappear
- Keychain unavailable / locked
- StoreKit offline / expired subscription
- Large file download
- CJK input on virtual keyboard
- Orientation change on external display

## Soak / special (from original pipeline)
- R01 Temperature / FPS stability under load
- R02 Viewport / resize accuracy
- R03 Privacy audit (no secrets leave device)
- R04 HID end-to-end
- StoreKit Sandbox: Purchase, Restore, Expire for all products

## Bug report format
Use severity (blocker / major / minor), steps, expected, actual, evidence (screenshot or video).
