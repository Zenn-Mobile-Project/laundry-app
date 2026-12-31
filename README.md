# Laundry On Demand — Android App

**Fresh Clothes. More Time.**

A Flutter mobile app for on-demand laundry service: book a doorstep pickup, choose professional cleaning, pay your way, and follow your order live until delivery.

- **Android app (this repo):** `github.com/Zenn-Mobile-Project/laundry-app`
- **Backend API:** `github.com/Zenn-Mobile-Project/laundry-api` — live at <https://laundry-api-ccwz.onrender.com> (Express + Prisma + PostgreSQL on Neon)
- **Full build & deployment guide:** [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md)

## Download (Android)

Latest release (v1.0.0):

👉 <https://github.com/Zenn-Mobile-Project/laundry-app/releases/download/v1.0.0/LaundryOnDemand.apk>

Requirements: **Android 7.0 or higher**, ~49 MB, internet connection.
Install via ADB:

```powershell
& "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe" install -r "C:\path\to\LaundryOnDemand.apk"
```

On Xiaomi/HyperOS, enable **Install via USB** in Developer options first. (See `docs/DEPLOYMENT.md` §2 for the full walkthrough.)

## Demo login (current build)

The OTP provider is not wired yet — for testing:

1. Enter any Egyptian mobile number (e.g. `01001234567`)
2. OTP code: **`123456`**
3. Or use **Continue with Google** (demo) / **Sign up** to create an account first

## Features

- **Onboarding & auth** — splash, onboarding, phone login with OTP verification, sign-up form, Google button (demo)
- **Home** — greeting, saved address, promo card, service shortcuts, express banner, recent orders
- **Services catalogue** — loaded from the API (with offline fallback to the bundled catalogue), search, service details with quantity stepper
- **Booking flow** — pickup date/time picker (past slots disabled), delivery address with map placeholder and editable address, order summary with live pricing (service × quantity + delivery $2.00 + express $2.00 − promo `WELCOME` $1.50)
- **Payment** — Cash on Delivery, Credit/Debit Card (add-new-card form with validation), Mobile Wallet (Apple Pay / mada)
- **Live tracking** — order timeline (Booked → Picked Up → Washing → Ironing → Delivering), map placeholder with van position, driver card
- **Orders** — history with All/Active/Completed/Cancelled filters, order details + invoice action
- **Profile** — loaded from `GET /auth/:id` (name/phone from your account), preferences, notifications toggle, logout
- **Help & Support** — searchable FAQs, live-chat/call/email cards, report-a-problem form
- **Token refresh** — Dio interceptor transparently refreshes expired access tokens and retries once

### Services & prices

| Service | Price | Turnaround |
|---|---:|---|
| Wash & Fold | $2.50 /kg | 24h |
| Wash & Iron | $3.50 /kg | 24h |
| Dry Cleaning | $6.00 /pc | 48h |
| Ironing Only | $2.00 /pc | 24h |
| Express Laundry | $4.00 /kg | 2h |

## Tech stack

| Layer | Technology |
|---|---|
| UI | Flutter 3.50.4 / Dart 3.14.4, Material 3, custom vector illustrations & logo (no raster photos) |
| Networking | Dio (`lib/core/network/api_client.dart`, repository pattern per feature) |
| State | `StatefulWidget` + in-memory `AuthSession` (see Limitations) |
| Backend | Express 5 + TypeScript, Prisma 7 + PostgreSQL (Neon in production, Docker locally) |
| Hosting | API on Render (free web service + heartbeat), database on Neon |
| Android | Gradle/Kotlin, `applicationId = com.zenntechinc.laundryondemand`, minSdk 24 / targetSdk 36 |

> Firebase, Google Maps, Riverpod, GoRouter and SharedPreferences are **not** in this build (see pubspec comments) — every Android plugin pins Flutter's NDK 28.2, which must be installed before re-adding them. The UI currently uses Navigator + demo actions for those flows.

## Project structure

```
lib/
  main.dart, app.dart
  core/
    auth_session.dart        # in-memory login session (tokens, user)
    constants/app_constants.dart   # API base URL (dart-define)
    network/api_client.dart  # Dio client, auth + refresh interceptors
    theme/                   # mockup teal palette
    widgets/                 # logo, Google G, illustrations, phone field, buttons, map placeholder
  features/
    auth/        splash, onboarding, login, sign-up, OTP + AuthRepository
    home/        home screen with service shortcuts
    services/    catalogue (API + fallback), details, quantity stepper
    booking/     schedule pickup, delivery address, payment (+ card form)
    orders/      summary, history, details
    tracking/    live timeline, driver card
    profile/     account, preferences, logout (API session)
    support/     FAQ search, contact cards, report problem
    main/        bottom-tab shell (Home / Orders / Tracking / Profile)
docs/DEPLOYMENT.md           # build, signing, Play Store & App Store guide
```

## Getting started

Prerequisites: [Flutter SDK](https://docs.flutter.dev/get-started/install), Android SDK, and the backend running (see the API repo's `docs/DEPLOYMENT.md` — locally: `pnpm run dev` after `docker compose up -d postgres`).

```powershell
cd laundry_app
flutter pub get

# Android emulator (API defaults to http://10.0.2.2:3000/api):
flutter run

# Real phone on the same Wi-Fi (API on your PC):
flutter run --dart-define=API_BASE_URL=http://192.168.11.111:3000/api

# Against the live production API:
flutter run --dart-define=API_BASE_URL=https://laundry-api-ccwz.onrender.com/api
```

> **This PC only:** engine-artifact downloads from `download.flutter.io` stall on this network, so builds use a local Maven repo built from the SDK's own jars. Prefix build commands with:
> ```powershell
> $env:FLUTTER_STORAGE_BASE_URL = "file:///C:/Users/zenja/flutter_local_maven"
> ```
> (Not needed on other machines/CI.)

## Build

```powershell
flutter analyze
flutter test

# Debug APK (testing, 158 MB):
flutter build apk --debug --dart-define=API_BASE_URL=https://laundry-api-ccwz.onrender.com/api

# Release APK (49 MB) and Play Store bundle:
flutter build apk --release --dart-define=API_BASE_URL=https://laundry-api-ccwz.onrender.com/api
flutter build appbundle --release --dart-define=API_BASE_URL=https://laundry-api-ccwz.onrender.com/api
# -> build\app\outputs\bundle\release\app-release.aab
```

Release builds are signed with the upload keystore from `android/key.properties` when present (see `docs/DEPLOYMENT.md` §3 — never commit the keystore or passwords). Without it, builds fall back to the debug key for local testing only.

## Configuration

| Variable | Meaning |
|---|---|
| `API_BASE_URL` (dart-define) | Backend base URL incl. `/api`. Defaults to `http://10.0.2.2:3000/api` (emulator). Production: `https://laundry-api-ccwz.onrender.com/api` |

## Known limitations (demo build)

- **OTP is a fixed demo code** (`123456`) — no SMS provider wired yet; the API accepts the same code (see API `docs/auth-flow.md`)
- **No real payments** — the chosen method is recorded on the order; nothing is charged
- **Google Sign-In is a demo button**; tokens live in memory only (restarting the app returns to the login flow as a demo session — server-side refresh tokens exist)
- **Maps are illustrated placeholders**, not Google Maps; driver location/timeline are demo-driven
- **Offline fallback:** with no server reachable, the app still runs on bundled sample data
- iOS build requires a Mac with Xcode (see `docs/DEPLOYMENT.md` §6)

## Links

- 🌐 Live API health: <https://laundry-api-ccwz.onrender.com/api/health/detailed>
- 📦 Android download (GitHub Release v1.0.0): <https://github.com/Zenn-Mobile-Project/laundry-app/releases/download/v1.0.0/LaundryOnDemand.apk>
- 🛠 Backend repo: <https://github.com/Zenn-Mobile-Project/laundry-api>
- 📖 Deployment guide (this app): [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md)

---

© 2026 ZennTechInc. All rights reserved.
