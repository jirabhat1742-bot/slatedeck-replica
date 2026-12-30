# Backend & Security — Sla teDeck

## Principle
**Local-first.** Core product works with zero network and zero account.

## Local storage
- Layouts, open tabs/windows, scale, FPS → UserDefaults / FileManager / optional Core Data
- Clipboard history (TTL) → local store, cleaned on launch and periodically
- SSH profiles → Keychain only for secrets; host/port/label may be in a local DB
- Entitlements → StoreKit 2 `Transaction.currentEntitlements` + local cache

## Optional future sync
If cross-device layout sync is ever added:
- Sync **metadata only** (window positions, scale, FPS)
- Never sync clipboard content, SSH secrets, or browsing data
- Use CloudKit or a minimal Supabase table with RLS

## StoreKit 2
- Products: Free (implicit), Pro (subscription monthly/yearly), Lifetime (non-consumable)
- Always verify with `Transaction.currentEntitlements`
- Support Restore Purchases
- Sandbox testing required for all states (purchase, restore, expire, family)

## Security checklist
- [ ] No plaintext secrets anywhere except Keychain
- [ ] No Private APIs
- [ ] No DRM/HDCP bypass
- [ ] Sandbox file access only
- [ ] Camera/mic only with explicit user permission and only for web sessions that request them
- [ ] No telemetry that identifies browsing content
- [ ] App Transport Security respected
- [ ] Keychain accessibility appropriate (AfterFirstUnlockThisDeviceOnly recommended for SSH)

## No server for core
There is no mandatory backend. Any future server is for optional metadata only and must be documented separately.
