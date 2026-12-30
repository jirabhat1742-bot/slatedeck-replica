# Parity — SlateDeck vs original scope

Initial feature matrix after Recon + Architect + Design.

The `clone` column in `features.csv` tracks completed end-to-end feature parity,
not the presence of prototype UI or partial code. The current native vertical slice
is not release parity; keep a feature marked `no` until its complete flow passes
the corresponding test plan.

| Priority | Count | Clone status |
|----------|-------|--------------|
| must     | 12    | planned (no) |
| should   | 8     | planned (no) |
| could    | 5     | deferred |
| skip     | 3     | correctly skipped |

Must features that will be required for release (from original pipeline + features.csv):
- F01 External display + scale/FPS
- F02 Floating windows independent viewport
- F03 Virtual trackpad/keyboard + HID
- F04 Smart Search + clipboard TTL
- F07 StoreKit entitlements
- Local-first
- SSH (Keychain)
- Sandboxed files/PDF

`parity.py` will be run after Build milestones update the `clone` column.
