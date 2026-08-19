# Zuwa / HappyMe Casino — Mobile (Flutter)

Android + iOS client, structured to mirror the `zuwa-casino` React app so the two
stay recognisable to the same developers. This milestone covers **authentication
only**.

## Running the app

The `android/`, `ios/` and `web/` shells are generated and committed. On a fresh
clone you only need `flutter pub get`.

```bash
flutter pub get
flutter devices          # what can I run on right now?
flutter doctor           # what is my toolchain missing?
flutter run              # run on the only//default device
```

Bundle identifier is `com.zuwa.zuwa_casino_app`; the display name is
**HappyMe Casino** on both platforms.

### Toolchain (macOS, one time)

```bash
brew install --cask flutter
```

Flutter also needs a JDK for Gradle. **Do not use the newest JDK** — Gradle 9.1
(this project's wrapper) cannot read class files from JDK 26 and fails with
`Unsupported class file major version 70`. Use JDK 21:

```bash
brew install openjdk@21
flutter config --jdk-dir /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home
```

Add to `~/.zshrc` so `adb` / `emulator` resolve in your shell:

```bash
export ANDROID_HOME="/opt/homebrew/share/android-commandlinetools"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
```

### Android

Install the SDK once — either Android Studio (GUI, includes the AVD manager) or
the command-line tools alone:

```bash
brew install --cask android-studio            # GUI route
brew install --cask android-commandlinetools  # CLI route (used below)

sdkmanager "platform-tools" "emulator" "platforms;android-36" \
           "build-tools;36.0.0" "system-images;android-36;google_apis_playstore;arm64-v8a"
flutter doctor --android-licenses             # accept everything
```

Create and boot an emulator:

```bash
avdmanager create avd -n pixel_8_api36 \
  -k "system-images;android-36;google_apis_playstore;arm64-v8a" -d pixel_8

emulator -avd pixel_8_api36 &
adb devices                    # wait for "device", ~30s
flutter run -d emulator-5554
```

**Enable the hardware keyboard.** AVDs created from the CLI default to
`hw.keyboard=no`, which silently swallows everything you type. Set it in
`~/.android/avd/<name>.avd/config.ini` and reboot the emulator:

```
hw.keyboard=yes
```

On a physical device, enable USB debugging, plug in, accept the RSA prompt, then
`flutter run -d <id from flutter devices>`.

### iOS

Requires **Xcode** (Mac App Store, ~10 GB + a similar amount of first-launch
components). Homebrew cannot install it. After it lands:

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
brew install cocoapods
(cd ios && pod install)

open -a Simulator                    # or: xcrun simctl boot "iPhone 16"
flutter run -d <simulator id>
```

For a physical iPhone you also need a signing team: open
`ios/Runner.xcworkspace` in Xcode → Runner target → Signing & Capabilities →
select your team, then `flutter run -d <device id>`.

### Web (debugging only)

Fastest loop for layout and widget work — no emulator, no Gradle:

```bash
flutter run -d chrome --web-port=5555
flutter run -d web-server --web-port=5555   # no auto-launch; open the URL yourself
flutter build web                            # static bundle → build/web/
```

Two caveats specific to web:

- **API calls will usually fail with CORS errors.** Browsers enforce the
  same-origin policy; Android and iOS do not. Unless the backend sends
  `Access-Control-Allow-Origin` for `http://localhost:5555`, sign-in will not
  complete. Web is for **UI work**, not for testing auth.
- Geolocation goes through the browser permission prompt rather than the OS one.

Running Android and web at once just needs two terminal tabs — Flutter drives one
device per process. Keys in the run terminal: `r` hot reload, `R` hot restart,
`q` quit.

### Pointing at a different backend

Defaults live in `lib/core/config/env.dart`
(`https://dev.happymecasino.com` + `/api/`). Override per run:

```bash
flutter run --dart-define=API_BASE_URL=https://staging.happymecasino.com \
            --dart-define=AUTH_BASE=/api/
```

### Checks

```bash
flutter analyze
flutter test
```

### Release builds

```bash
flutter build apk --release          # or: appbundle, for Play
flutter build ipa --release          # requires Xcode + signing
```

## Troubleshooting

| Symptom                                              | Cause / fix                                                                                                 |
| ---------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `Unsupported class file major version 70`            | JDK too new for Gradle. Use JDK 21 (see above).                                                             |
| `Cannot reach the server. Check your connection.`    | Emulator is in **airplane mode** (✈ in its status bar). `adb shell cmd connectivity airplane-mode disable`. |
| Typing does nothing in the emulator                  | `hw.keyboard=no` in the AVD's `config.ini`. Set to `yes`, reboot.                                           |
| `No devices found`                                   | Emulator not booted, or `adb` not on PATH. `emulator -avd <name> &` then `adb devices`.                     |
| CORS errors in Chrome only                           | Expected — see the web section. Test auth on Android/iOS.                                                   |
| `Unable to locate Android SDK`                       | `flutter config --android-sdk /opt/homebrew/share/android-commandlinetools`.                                |
| 404 on `verify-phone-number` / `resend-verification` | Backend routes are not deployed. Handled gracefully — see _Backend status_.                                 |

## Architecture

Deliberately parallel to the web app:

| React (`zuwa-casino`)           | Flutter (here)                                                  |
| ------------------------------- | --------------------------------------------------------------- |
| `src/index.css` tokens          | `lib/core/theme/app_colors.dart` (generated)                    |
| `tailwind.config.js` type scale | `lib/core/theme/app_typography.dart`                            |
| `src/lib/api.ts` (axios)        | `lib/core/network/api_client.dart` (dio)                        |
| `src/store/auth.store.ts`       | `lib/core/storage/auth_store.dart`                              |
| `sessionStorage`                | `lib/core/storage/session_store.dart`                           |
| `src/routes/routes.tsx`         | `lib/core/router/app_router.dart` (go_router)                   |
| `src/zds/*`                     | `lib/shared/widgets/*`                                          |
| `src/pages/components/*`        | `lib/features/auth/presentation/screens/*`                      |
| `src/pages/Dashboard.tsx`       | `lib/features/lobby/presentation/screens/dashboard_screen.dart` |
| `src/components/Navbar.tsx`     | `lib/features/lobby/presentation/widgets/lobby_header.dart`     |
| `useHappyMeMutation` hooks      | `lib/features/auth/data/auth_repository.dart`                   |
| React Query + context           | Riverpod (`auth_providers.dart`)                                |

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

| Route                    | Screen                    | Endpoint                        |
| ------------------------ | ------------------------- | ------------------------------- |
| `/login`                 | `LoginScreen`             | `POST login`                    |
| `/register`              | `SignupScreen`            | `POST register`                 |
| `/forgot-password`       | `ForgotPasswordScreen`    | `POST reset-password`           |
| `/reset-password?token=` | `ResetPasswordScreen`     | `POST emailModifyPassword`      |
| `/verify-otp`            | `VerifyOtpScreen`         | `POST auth/verify-device-otp`   |
| `/verify-phone-number`   | `VerifyPhoneNumberScreen` | `POST auth/verify-phone-number` |
| `/email-sent?type=`      | `EmailSentScreen`         | `POST resend-verification`      |
| `/reset-success`         | `ResetSuccessScreen`      | —                               |
| `/dashboard`             | `DashboardScreen` (lobby) | `GET wallet-balance`            |

### Route categories

Three, not two — mirroring `routes.tsx`:

- **`AppRoutes.public`** — the auth screens. Signed-out only; a signed-in player
  is redirected to the lobby.
- **`AppRoutes.open`** — currently just `/dashboard`. Reachable in **either**
  state, because the lobby is the shop window: browsing players see the games
  and convert from the header CTAs. `/dashboard` sits outside both guards in the
  web app for the same reason.
- Everything else — signed-in only, redirecting to `/login`.

The app opens on `/dashboard`, matching the web `/` → `/dashboard` redirect.

### Lobby signed-in vs signed-out

**Two different pages**, not one page with variations. `Dashboard.tsx`
early-returns `<LobbyDashboard />` when authenticated, so `DashboardScreen` does
the same:

|              | Signed out                          | Signed in                           |
| ------------ | ----------------------------------- | ----------------------------------- |
| Screen       | `dashboard_screen.dart` (marketing) | `lobby_dashboard.dart` (game lobby) |
| Header right | Help + Log In + Sign Up             | Notifications + menu (sign out)     |
| Wallet strip | hidden                              | GC / SC balances + Get Coins        |

**Signed out** — sections numbered as in `Dashboard.tsx`: hero carousel,
Featured Games, Daily Bonuses, Why HappyMe, Ready to Win, FAQ, SiteFooter.
"Real Wins, Real Players" is skipped because the web wraps it in `{false && …}`.

**Signed in** — section order from `Lobby.tsx`: hero carousel, category nav,
Continue Playing (only with history), Hottest Game Right Now, New Releases,
Buying Features, Top Games, Missions banner, Best of HappyMe (ranked), Jackpot
Games band, Revolver Games, All Games, Quick Buy, SiteFooter.

Live data feeds three of these — `GET /lobby/dashboard` (all game rails, open to
guests; a token adds `continuePlaying`), `GET /coin-packages/quick-buy`, and
`GET /wallet-balance`. Game launch, coin purchases, promotions and the support
centre have no mobile backend yet, so those controls open an explicit "coming
soon" sheet rather than failing silently.

### Side panel

`SidePanel.tsx` ported to an end `Drawer`, opened by the header's hamburger —
which gives the same right-edge slide plus scrim, swipe-to-close and
back-button handling for free. Greeting (`nickname || first_name || "there"`),
copyable public ID, the sidebar CoinsSwitcher, Get Coins / Redeem, and the
GAMES / GENERAL / RESOURCES groups with the same expand behaviour ("All Games"
open by default, the rest collapsed).

`/games` is real: the same open `GET /lobby/dashboard` payload flattened and
de-duplicated across rails, with search and provider filter chips. `?provider=`
is honoured, so the panel's Revolver / Vegas links land pre-filtered.

Every other panel destination — Favourite, Jackpot, Account History, Account
Details, Activity Reminder, Gameplay Limits, Access Restrictions, Gameplay
History, Push Notifications, Request Postal Code, Get Coins, Redeem, plus the
promo pages (Referral, GC Loyalty, Weekly Subscription, Reward Extra) and the
checkout steps (Payin, Order Complete, Payout Complete) — resolves to a named
scaffold saying the screen is not ported yet. They are registered routes rather
than dead taps, and `test/side_panel_test.dart` asserts every link the panel
makes has a matching `GoRoute`.

### Wallet & account pages

Three destinations are real ports rather than scaffolds:

| Route | Web source | Backend |
| --- | --- | --- |
| `/buy-coins` | `BuyCoins.tsx` + `modal/BuyCoins/*` | `GET /coin-packages` |
| `/account-history[/:tab]` | `AccountHistory/*` | `GET /breeze/payins`, `/breeze/payouts`, `/wallet-transactions` |
| `/account-details` | `AccountDetails.tsx` | `GET /user/me`, `POST /updateProfile` |
| `/redeem` | `Redeem.tsx` | `GET /breeze/customer/status`, `/breeze/payouts`; `POST /breeze/customer`, `/breeze/payout`, `/prizeout/session` |

Get Coins has all three pill tabs:

- **Buy Gold Coins** — live from `GET /coin-packages`. Checkout lives at
  `/payin`, which is not ported, so Buy hands off there rather than faking a
  charge.
- **Daily Bonus** — hero, the three stat tiles (day streak, days left, GC
  earned) and the streak calendar, wired to `GET /bonus/status` and
  `POST /bonus/claim`. **Both routes 404 on dev**, so the tab renders an
  explicit "not live yet" card naming the missing endpoint instead of an empty
  calendar; it fills in unchanged once the backend ships them.
- **Play For Free** — the four gradient cards, verbatim copy and colours.
  Postal entry links to `/request-postal-code`, the social cards open the
  profiles, and the Daily Bonus card switches tabs.

Account History keeps the tab in the path, so
`/account-history/bonus` deep-links straight to it.

**Account Details** follows `AccountDetails.tsx`'s three-card flow: a **Profile**
card (first/last name, nickname with its "Visible to other players" hint, phone)
with **Discard** and **Save Changes** inside it; a **Verified information** card
holding the locked email and date of birth plus the warning banner — *"To change
the DOB and email address, please contact our support"* — that links to
`/support?form=open`; and an **Address** card with the 50-state dropdown from
`appConstant.ts`. The header is the web's "Go Back" arrow-plus-label, not a bare
chevron. Saving writes the snake_case payload `/updateProfile` expects, then
re-reads `/user/me` so a changed nickname reaches the side panel.

**Redeem** is wired end to end for cash: `POST /breeze/payout` returns a hosted
page, which opens in the browser here instead of the web's
`window.location.href`. The one-time `POST /breeze/customer` profile is created
on first cash-out, `/breeze/payouts` enforces one active withdrawal at a time,
and the 100 SC floor gates the button. Only `withdrawable_balance` — the
game-won slice of SC — is redeemable, which is why the header's SC total and the
redeemable figure differ.

Gift cards stop short: `POST /prizeout/session` returns an SDK **session**
(`sessionId` + `widgetSdkUrl`), not a URL, because the picker is a JavaScript
widget the web embeds. Using it on mobile needs a WebView host, so the button
creates the session and says so rather than pretending to work.

**Two API shape traps worth knowing.** `GET /coin-packages` returns snake_case
with string decimals (`"price_usd": "11.99"`), while `GET
/coin-packages/quick-buy` returns camelCase numbers for the same data — they
need separate models. And `/user/me` returns the email under **`account`**, not
`email`; `/login` nests it at `identify_data.email`. `UserProfile` reads both.

### Selected coin

`selectedCoinProvider` ports `store/coin.store.ts`: one shared value (defaulting
to gold) driving both the header switcher and the side-panel switcher, so they
can never disagree. The selected segment gets the filled pill and a coloured
ring; the header's Get Coins button swaps treatment with it, as `Navbar.tsx`
does.

### Help Center

`/support` is a real port of `Support.tsx`, with the three states the web serves
from one route as nested go_router paths:

| Route | Screen |
| --- | --- |
| `/support` | topics, search, popular searches |
| `/support/:topicId` | that topic's sections and questions |
| `/support/:topicId/:articleId` | one answer |
| `/support?form=open` | opens Submit a Request straight away |

Content is transcribed from `src/data/helpCenter.tsx` into
`lib/features/support/data/help_center.dart` — all 6 topics and 25 articles,
including the `**bold**` spans, which `HelpArticleBody` renders. Submit a
Request posts the same payload to `POST /support/request` and works signed out,
because someone locked out of their account is exactly who needs it.

### Footer navigation

`SiteFooter` reproduces `FOOTER_COLUMNS`, including which links actually go
somewhere:

- **PDFs** (Terms and Conditions, Privacy Policy, Sweeps Rules, Responsible
  Gaming) open in the system browser via `url_launcher`, pointing at
  `<API_BASE_URL>/assets/clause/…` — the same files the web serves. These carry
  an external-link glyph.
- **Support Center / FAQ** navigate in-app to `/support`.
- **Your Privacy Choices, State Eligibility** have no `href` in the web app
  either, so they say so rather than doing nothing.
- **Socials** open the public profiles.

Not ported from the web lobby: the promo-modal chain (How to Play → Daily
Missions → Weekly Subscription → Invite → GC Loyalty), the side promotions
rails, and the destination pages listed above.

Flow notes carried over from web:

- `POST login` answers **either** `{ data: { token } }` **or** `{ requiresOtp }`.
  The second case routes to `/verify-otp` — this is a device-trust check, not
  2FA-on-by-default.
- The account being verified is held in `SessionStore` (in-memory, like
  `sessionStorage`). Landing on `/verify-otp` without one redirects to `/login`.
- A 403 restriction (suspended / self-excluded) logs the player out and shows an
  inline banner on login, not a toast — same as `api.ts`.

## Platform setup

Already applied — listed so nobody strips them by regenerating:

**Android** (`android/app/src/main/AndroidManifest.xml`) — `INTERNET`,
`ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`. Flutter injects `INTERNET`
into the _debug_ and _profile_ manifests only, so without the declaration in
`main/` a **release build has no network at all**.

**iOS** (`ios/Runner/Info.plist`) — `NSLocationWhenInUseUsageDescription`.
iOS terminates the app on a location request without one.

`flutter_secure_storage` needs `minSdkVersion 23`+ for the
`encryptedSharedPreferences` option used here. The Flutter default
(`flutter.minSdkVersion`, currently 24) already satisfies it — only revisit if
someone pins it lower in `android/app/build.gradle.kts`.

## Backend status

Verified against `https://dev.happymecasino.com/api/` with `curl`, independent
of the app. **Three of the four auth flows are blocked server-side**, not in
this client:

| Flow            | Endpoint                        | Status                                                     |
| --------------- | ------------------------------- | ---------------------------------------------------------- |
| Signup          | `POST register`                 | ✅ works (201)                                             |
| Login           | `POST login`                    | ❌ HTTP 500 for every account                              |
| Forgot password | `POST reset-password`           | ❌ 400 `Unknown column 'last_activity_at' in 'field list'` |
| Verify phone    | `POST auth/verify-phone-number` | ❌ 404, route not deployed                                 |
| Resend          | `POST resend-verification`      | ❌ 404, route not deployed                                 |
| Verify OTP      | `POST auth/verify-device-otp`   | route exists; needs a real emailed code                    |
| Commit reset    | `POST emailModifyPassword`      | route exists; needs a real emailed token                   |

The login 500 and the `reset-password` SQL error look like one root cause — a
pending DB migration on dev, with the login handler flattening the SQL failure
into a generic _"Login failed. Please try again."_

The two 404 routes are tolerated rather than fatal: `verifyPhoneNumber()` and
`resendVerification()` return `false` instead of throwing, and the phone screen
falls through to the OTP step. This matches the web app, where the same call is
commented out in `VerifyPhoneNumber.tsx`.

## Not yet ported

Called out so nobody assumes parity:

- **SEON fraud session.** Web sends a `session` token on login/register/reset.
  There is no SEON Flutter SDK wired up; the field is omitted and the backend
  treats it as optional. Add it before launch if fraud rules depend on it.
- **Social sign-in.** Google / Facebook / Apple buttons are on the web login
  card. Apple Sign-In is _mandatory_ for App Store review if the others ship.
- **Deep links.** `/reset-password?token=` and the email verification link are
  web URLs today. Universal Links (iOS) and App Links (Android) must be
  configured, or password reset cannot complete on device.
- **Password reset on device** consequently does not work end to end yet — the
  screen is built and wired, but the token has no way in until deep links land.
- **Games, wallet, referrals, promotions.** The lobby renders its game grid from
  the six sample tiles copied out of the web app's `public/assets/zuwa/games/`.
  There is no games endpoint wired up, the category tabs only move the
  highlight, and Get Coins / Play Now / Support open a "coming soon" sheet.
- **Side panel.** The web `SidePanel` is a full account menu; the mobile menu
  button currently opens a sheet with sign-out only.
- **Google Sans Flex** is not redistributable. The font entry in `pubspec.yaml`
  is commented out and the platform default is used, so type will not match web
  pixel-for-pixel until the licensed files are added.
