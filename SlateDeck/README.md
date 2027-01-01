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
The GitHub Actions workflow **Build signed iOS IPA** creates an Ad Hoc-signed IPA
that can be installed directly on registered devices. It needs **Apple Developer
Program membership** ($99/year) — a free Apple ID cannot create Distribution
certificates or Ad Hoc profiles. Without membership, use the
**Build unsigned iOS IPA** workflow and sign locally with AltStore/SideStore.

### ตั้งค่า 4 Secrets สำหรับเซ็น IPA (ทีละขั้น)

เปิดหน้านี้แล้วใส่ทีละตัว:
<https://github.com/jirabhat1742-bot/slatedeck-replica/settings/secrets/actions>
กด **New repository secret** แล้วกรอกชื่อและค่าตามตารางด้านล่าง

| # | ชื่อ Secret | ค่าที่ต้องใส่ | เอามาจากไหน |
|---|-------------|--------------|-------------|
| 1 | `IOS_DISTRIBUTION_CERTIFICATE_BASE64` | ไฟล์ `.p12` (Apple Distribution) แปลงเป็น base64 บรรทัดเดียว | จาก Mac ของคุณเองด้วยสคริปต์ด้านล่าง |
| 2 | `IOS_DISTRIBUTION_CERTIFICATE_PASSWORD` | รหัสผ่านตอน export ไฟล์ `.p12` | รหัสที่คุณตั้งเองตอน export |
| 3 | `IOS_ADHOC_PROVISIONING_PROFILE_BASE64` | ไฟล์ `.mobileprovision` แบบ Ad Hoc สำหรับ `com.slatedeck.SlateDeck` ที่ลงทะเบียน UDID ของ iPhone เครื่องนั้นแล้ว | จาก Apple Developer → Certificates, Identifiers & Profiles → Profiles |
| 4 | `IOS_TEAM_ID` | Team ID 10 ตัวอักษร เช่น `ABC123DEF4` | Apple Developer → Membership details |

#### ขั้นตอนเตรียมไฟล์ (ทำบน Mac ของคุณเอง ห้ามส่งไฟล์เหล่านี้เข้า Git หรือแชต)

1. ใน **Keychain Access** เลือกใบรับรอง **Apple Distribution** → คลิกขวา → **Export…** → บันทึกเป็น `.p12` และตั้งรหัสผ่าน (รหัสนี้คือค่าของ Secret ข้อ 2)
2. ใน Apple Developer Portal สร้าง **Ad Hoc provisioning profile** สำหรับ App ID `com.slatedeck.SlateDeck` แล้วติ๊ก iPhone ของคุณ (ต้องลงทะเบียน UDID ก่อน) จากนั้นดาวน์โหลดไฟล์ `.mobileprovision`
3. เข้ารหัสทั้งสองไฟล์เป็น base64 บรรทัดเดียวด้วยคำสั่งเดียว:

```sh
cd SlateDeck
./scripts/encode-signing-secrets.sh ~/Downloads/distribution.p12 ~/Downloads/slatedeck.mobileprovision
```

สคริปต์จะพิมพ์ค่าพร้อมใช้ 2 ตัวแรกให้ก๊อปไปวางใน GitHub ได้เลย ส่วนข้อ 2 และ 4 พิมพ์เองในหน้า Secrets (ห้าม commit ลง repo เด็ดขาด)

#### วิธีใช้หลังตั้งค่า Secrets ครบ

1. เปิดแท็บ **Actions → Build signed iOS IPA → Run workflow**
2. ขั้นแรกของ workflow จะตรวจว่า Secrets ครบทั้ง 4 ตัว ถ้าขาดตัวไหน log จะบอกชื่อตัวที่ขาดทันที
3. เสร็จแล้วดาวน์โหลด artifact ชื่อ **`SlateDeck-IPA`** ไปติดตั้งบน iPhone เครื่องที่ลงทะเบียน UDID ไว้ใน profile เท่านั้น

หมายเหตุความปลอดภัย: `.gitignore` ของ repo กันไม่ให้ไฟล์ `*.p12`, `*.mobileprovision`, `*.cer`, `*.key`, `*.pem` และ `*.ipa` ถูก commit เข้าไปอยู่แล้ว และค่า Secrets จะไม่ถูกพิมพ์ออกมาใน log ของ Actions ครับ

#### ถ้ายังไม่มี Apple Developer Program

ใช้ workflow **Build unsigned iOS IPA** แทน จะได้ไฟล์ `.ipa` แบบยังไม่เซ็น (สำหรับนำไปเซ็นต่อด้วย AltStore/SideStore ด้วย Apple ID ฟรีของคุณเอง ซึ่งมีอายุ 7 วันต่อรอบ) ครับ

## Next milestones (from architecture.md)
- Full multi-window management + independent viewport
- Virtual keyboard + real HID
- Smart Search + clipboard TTL
- SSH + Keychain
- StoreKit 2 paywall
- PDF / file sandbox

## Clean-room note
No code, assets or copy from the original XeOS application is present.
