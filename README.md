# Zuwa / HappyMe Casino — Mobile (Flutter)

Android + iOS client, structured to mirror the `zuwa-casino` React app so the two
stay recognisable to the same developers. This milestone covers **authentication
only**.

## ⚠️ First run — generate the native shells

Flutter was not installed on the machine where this project was scaffolded, so
`lib/`, `pubspec.yaml` and the tooling config are hand-written but the
`android/` and `ios/` folders (Gradle files, `Info.plist`, the Xcode project)
have **not** been generated. Those are machine-generated and must not be
hand-written.

Run this once, from inside this directory:

```bash
flutter create . --platforms=android,ios --org com.happyme --project-name zuwa_casino_app
flutter pub get
```

`flutter create .` fills in only what is missing — it will not overwrite the
`lib/` sources or `pubspec.yaml` dependencies already here.

Then:

```bash
flutter run --dart-define=API_BASE_URL=https://dev.happymecasino.com --dart-define=AUTH_BASE=/api/
```

Nothing in `lib/` has been compiled or analysed yet. Expect `dart analyze` to
surface small fixes on the first pass.

## Architecture

Deliberately parallel to the web app:

| React (`zuwa-casino`)          | Flutter (here)                                    |
| ------------------------------ | ------------------------------------------------- |
| `src/index.css` tokens         | `lib/core/theme/app_colors.dart` (generated)       |
| `tailwind.config.js` type scale| `lib/core/theme/app_typography.dart`               |
| `src/lib/api.ts` (axios)       | `lib/core/network/api_client.dart` (dio)           |
| `src/store/auth.store.ts`      | `lib/core/storage/auth_store.dart`                 |
| `sessionStorage`               | `lib/core/storage/session_store.dart`              |
| `src/routes/routes.tsx`        | `lib/core/router/app_router.dart` (go_router)      |
| `src/zds/*`                    | `lib/shared/widgets/*`                             |
| `src/pages/components/*`       | `lib/features/auth/presentation/screens/*`         |
| `useHappyMeMutation` hooks     | `lib/features/auth/data/auth_repository.dart`      |
| React Query + context          | Riverpod (`auth_providers.dart`)                   |

```
lib/
├── core/
│   ├── config/env.dart              # --dart-define API base, ≈ VITE_* vars
│   ├── network/                     # dio client, endpoints, error mapping
│   ├── router/app_router.dart       # public/protected redirect
│   ├── storage/                     # Keychain token + in-memory session
│   ├── theme/                       # colours, type, radius/spacing, ThemeData
│   └── utils/                       # validators, device id, geolocation
├── features/auth/
│   ├── data/                        # repository + models
│   └── presentation/                # providers + screens
└── shared/widgets/                  # AppText, AppButton, AppTextField, …
```

## Design tokens

`app_colors.dart` is **generated** from the web app's `src/index.css` — all 187
tokens (81 semantic + 106 palette), dark theme, with `#RRGGBBAA` converted to
Flutter's `0xAARRGGBB`. Names map 1-to-1:

```
--background-surface-raised  →  AppColors.backgroundSurfaceRaised
--text-brand                 →  AppColors.textBrand
--action-primary-default     →  AppColors.actionPrimaryDefault
```

Do not hand-edit it. When the web tokens change, regenerate so the two clients
cannot drift.

The app is **dark-only**, matching production web (`.light` exists in the CSS but
is never enabled).

## Screens

| Route                    | Screen                       | Endpoint                      |
| ------------------------ | ---------------------------- | ----------------------------- |
| `/login`                 | `LoginScreen`                | `POST login`                  |
| `/register`              | `SignupScreen`               | `POST register`               |
| `/forgot-password`       | `ForgotPasswordScreen`       | `POST reset-password`         |
| `/reset-password?token=` | `ResetPasswordScreen`        | `POST emailModifyPassword`    |
| `/verify-otp`            | `VerifyOtpScreen`            | `POST auth/verify-device-otp` |
| `/verify-phone-number`   | `VerifyPhoneNumberScreen`    | `POST auth/verify-phone-number` |
| `/email-sent?type=`      | `EmailSentScreen`            | `POST resend-verification`    |
| `/reset-success`         | `ResetSuccessScreen`         | —                             |

Flow notes carried over from web:

- `POST login` answers **either** `{ data: { token } }` **or** `{ requiresOtp }`.
  The second case routes to `/verify-otp` — this is a device-trust check, not
  2FA-on-by-default.
- The account being verified is held in `SessionStore` (in-memory, like
  `sessionStorage`). Landing on `/verify-otp` without one redirects to `/login`.
- A 403 restriction (suspended / self-excluded) logs the player out and shows an
  inline banner on login, not a toast — same as `api.ts`.

## Platform setup still required

`flutter create` will not add these; they must be edited after generating:

**iOS** — `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Your location confirms you can legally play in your state.</string>
```

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

`flutter_secure_storage` also needs `minSdkVersion 18`+ and, for the
`encryptedSharedPreferences` option used here, `minSdkVersion 23`. Set it in
`android/app/build.gradle`.

## Not yet ported

Called out so nobody assumes parity:

- **SEON fraud session.** Web sends a `session` token on login/register/reset.
  There is no SEON Flutter SDK wired up; the field is omitted and the backend
  treats it as optional. Add it before launch if fraud rules depend on it.
- **Social sign-in.** Google / Facebook / Apple buttons are on the web login
  card. Apple Sign-In is *mandatory* for App Store review if the others ship.
- **Deep links.** `/reset-password?token=` and the email verification link are
  web URLs today. Universal Links (iOS) and App Links (Android) must be
  configured, or password reset cannot complete on device.
- **Password reset on device** consequently does not work end to end yet — the
  screen is built and wired, but the token has no way in until deep links land.
- **Logo asset.** Drop `assets/images/logo.png` in; `AuthLayout` falls back to a
  text wordmark until then.
- **Google Sans Flex** is not redistributable. The font entry in `pubspec.yaml`
  is commented out and the platform default is used, so type will not match web
  pixel-for-pixel until the licensed files are added.
