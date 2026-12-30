# Deploy / Release Gate — SlateDeck

Copied and adapted from the original pipeline release checklist.

The referenced `sweep.py`, `parity.py`, and `contrast.py` scripts are not in this
repository yet. Until they are added, perform and record equivalent manual checks.

## Must pass before any App Store submission

- [ ] `sweep.py` returns 0 hits (no XeOS, no original developer names, no original App ID, no leftover assets)
- [ ] `parity.py` passes every **must** feature (F01, F02, F03, F04, F07 + local-first + SSH + files)
- [ ] Verify ≥ 4.5:1 for primary text and HUD pairs; check UI component contrast against the applicable WCAG threshold
- [ ] Soak tests: R01 (temp/FPS), R02 (viewport/resize), R03 (privacy audit), R04 (HID E2E)
- [ ] StoreKit 2 Sandbox: Purchase, Restore, Expire for Weekly/Yearly/Lifetime (and Family if offered)
- [ ] No Private APIs, no DRM/HDCP bypass
- [ ] Keychain-only secrets, sandbox file access only
- [ ] App Store listing and screenshots use only SlateDeck branding
- [ ] Privacy policy and support URL ready
- [ ] Bundle ID `com.slatedeck.SlateDeck` and certificates configured

## After gate is green
1. Archive with release configuration
2. Upload to App Store Connect
3. Submit for review with clear notes about external display requirements
