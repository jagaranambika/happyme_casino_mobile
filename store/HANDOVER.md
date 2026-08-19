# HappyMe Casino — store submission pack

Build: **1.0.0 (versionCode 1)** · generated from this repo.

## Identifiers

| Item | Value |
| --- | --- |
| Android package name (`applicationId`) | `com.zuwa.zuwa_casino_app` |
| iOS bundle ID (`PRODUCT_BUNDLE_IDENTIFIER`) | `com.zuwa.zuwaCasinoApp` |
| Store display name | HappyMe Casino |
| Version | 1.0.0 (build 1) |

> **Decide before the first upload.** Both IDs say `zuwa`, but the product is
> HappyMe Casino. Package name and bundle ID are permanent once published —
> changing later means a brand-new listing with no ratings or installs. If the
> app should ship as HappyMe, rename now (e.g. `com.happymecasino.app`).

## Files

```
store/
├── android/
│   ├── HappyMeCasino-1.0.0+1-release.aab   ← upload to Play
│   └── HappyMeCasino-1.0.0+1-release.apk   ← sideload for testing/screenshots
├── graphics/
│   ├── app-icon-512.png                    512×512, no alpha
│   └── feature-graphic-1024x500.png        1024×500
└── screenshots/phone/                      8 × 1080×2400 PNG
```

## Signing

Signed with a newly generated **upload key** (not debug):

- Keystore: `android/app/upload-keystore.jks` (PKCS12, RSA 2048, valid to 2054)
- Credentials: `android/key.properties`
- Certificate SHA-256:
  `8B:9E:7B:B3:77:8A:0A:F5:6B:5F:73:60:79:10:16:5C:40:D7:3D:45:75:48:24:DB:31:B0:D1:72:9A:42:2E:19`

**Back both files up outside the repo.** They are gitignored, so they exist only
on this machine. Lose them and you cannot ship an update to the same listing
(only Play App Signing key reset, which requires Google support, recovers it).

If a HappyMe upload keystore already exists elsewhere, use that instead and
discard this one — before the first upload, not after.

## Not included

- **iOS `.ipa`** — cannot be produced on this machine. Xcode is not installed
  (`xcode-select` points at Command Line Tools only), and an `.ipa` additionally
  needs an Apple Developer account, a distribution certificate and a
  provisioning profile for the bundle ID. Once Xcode and the signing assets are
  in place: `flutter build ipa --release`.

## Notes

- The AAB is 58 MB, but that is the multi-ABI container. Play generates
  per-device downloads from it — the actual install is roughly a third of that.
  Removing 8 MB of unused image assets already trimmed it from 69 MB.
- Screenshots come from a signed-in test account, so balances read GC 0.00 /
  SC 78.00. Re-shoot with a demo account if you want more attractive figures.
- Screens showing personal data (Account Details: email, DOB, address) and the
  live referral code were deliberately excluded from the set.
- This is a sweepstakes-casino app. Both stores have specific requirements for
  the category — Play needs a gambling declaration plus per-country approval,
  and Apple restricts simulated-gambling apps to approved developer accounts.
  Worth confirming eligibility before submitting.
