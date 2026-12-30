# Component specs — SlateDeck

Derived from recon components. All visual values come from `tokens.json`. No original XeOS assets.

## Window chrome
- Height 36–40 pt
- Controls: close / minimise / maximise (or traffic-light style)
- Drag region, resize handles 6–8 pt
- States: default, focused, resizing, maximised
- Shadow: `shadow.window`

## Virtual Trackpad
- Large continuous surface on phone
- Subtle visual feedback on touch
- Gestures: pan, two-finger scroll, optional pinch
- States: idle, tracking, gesture

## Virtual Keyboard
- Full and compact variants
- Supports system IME (CJK important)
- States: hidden, shown

## Command Palette / Smart Search
- Centered overlay, max-width ~600
- Backdrop: `overlay`
- Search field + category chips + results list + clipboard section
- States: empty, typing, results, no-results

## Status / HUD
- Thin bar on external display
- Icons + text, optional FPS / temperature
- High contrast against any content

## Dock / Apps Drawer
- Pinned + recent
- Long-press to edit / pin

## Terminal view
- Monospace (`font.mono`)
- Connection form vs live session

## PDF toolbar
- Annotate, sign, present, zoom
- Sandboxed only

## Purchase / Entitlement card
- Clear Free / Pro / Lifetime comparison
- StoreKit buttons + Restore
