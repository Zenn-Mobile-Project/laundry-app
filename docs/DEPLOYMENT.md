# Deployment Guide — laundry_app (Flutter)

How to build this app and ship it to a phone, the **Google Play Store**, and the **Apple App Store**.

**Production architecture**

```
Flutter app ──HTTPS──> Render API (laundry-api) ──> Neon Postgres
API URL is baked in at build time: --dart-define=API_BASE_URL=https://<your-service>.onrender.com/api
```

Repo: `github.com/Zenn-Mobile-Project/laundry-app` · production branch: **`prod`**
Application ID (Android, immutable after first upload): `com.zenntechinc.laundryondemand`
Bundle ID (iOS): `com.zenntechinc.laundryondemand` (already set in `ios/Runner.xcodeproj`)

---

## 1. Prerequisites (this PC)

- Flutter **3.50.4 / Dart 3.14.4** at `C:\Users\zenja\flutter` (already on your user PATH — open a *new* terminal to pick it up)
- Android SDK at `%LOCALAPPDATA%\Android\sdk` (JDK 24 at `C:\Program Files\Java\jdk-24`)
- **This network stalls downloads from `download.flutter.io`** (Gradle engine jars). A local Maven repo was built from the SDK's own jars at `C:\Users\zenja\flutter_local_maven` — every build command below on this PC must be preceded by:

  ```powershell
  $env:FLUTTER_STORAGE_BASE_URL = "file:///C:/Users/zenja/flutter_local_maven"
  ```

  On any other machine/CI this line is not needed (and must not be set).
- The API deployed and reachable (see `laundry-api/docs/DEPLOYMENT.md`), or your PC's LAN IP for local testing.

## 2. Run / build for local testing

```powershell
cd laundry_app
$env:FLUTTER_STORAGE_BASE_URL = "file:///C:/Users/zenja/flutter_local_maven"

# Android emulator (default API URL http://10.0.2.2:3000/api works out of the box):
flutter run

# Real phone on the same Wi-Fi (API must be running on this PC: `pnpm run dev` in laundry-api):
flutter run --dart-define=API_BASE_URL=http://192.168.11.111:3000/api
```

### Install a debug APK on your phone

```powershell
flutter build apk --debug --dart-define=API_BASE_URL=http://192.168.11.111:3000/api
# -> build\app\outputs\flutter-apk\app-debug.apk

& "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-debug.apk
```

Phone side first: **Settings → About phone → tap “Build number” 7×**, then **Developer options → USB debugging ON** and (Xiaomi/HyperOS) **“Install via USB” ON**; keep the phone unlocked and tap **Install** on its prompt. Without that toggle ADB fails with `INSTALL_FAILED_USER_RESTRICTED`. Alternatively copy the APK via OneDrive/USB and tap it in the Files app.

## 3. Release signing (one-time setup — do this before Play Store)

Release builds are signed with an **upload keystore** you create once. The Gradle config in `android/app/build.gradle.kts` already reads `android/key.properties` and falls back to the debug key when it's absent.

1. Generate the keystore (save the passwords somewhere safe — you will need them for every future upload):

   ```powershell
   & "C:\Program Files\Java\jdk-24\bin\keytool.exe" -genkey -v `
     -keystore android\app\upload-keystore.jks -keyalg RSA -keysize 2048 `
     -validity 10000 -alias upload
   ```

2. Create `android/key.properties`:

   ```properties
   storePassword=<your-store-password>
   keyPassword=<your-key-password>
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```

3. **Back up `upload-keystore.jks` + both passwords offline** (password manager / USB). Losing them means requesting an upload-key reset from Google. Both files are already gitignored — never commit them.

## 4. Build release artifacts

Bump the version first in `pubspec.yaml` (`version: 1.0.0+1` → `1.0.1+2`; the `+N` build number **must increase for every upload**):

```powershell
# Android App Bundle (Play Store):
flutter build appbundle --release --dart-define=API_BASE_URL=https://<your-service>.onrender.com/api
# -> build\app\outputs\bundle\release\app-release.aab

# Android APK (direct sideload / testing):
flutter build apk --release --dart-define=API_BASE_URL=https://<your-service>.onrender.com/api
# -> build\app\outputs\flutter-apk\app-release.apk
```

Verify the signing of an APK with:

```powershell
& "$env:LOCALAPPDATA\Android\sdk\build-tools\36.1.0\apksigner.bat" verify --verbose build\app\outputs\flutter-apk\app-release.apk
```

## 5. Deploy to Google Play Store

1. **Play Console account:** <https://play.google.com/console> — one-time **$25** developer fee, identity verification.
2. **Create app:** name `Laundry On Demand`, language English, type *App*, free/paid, then declarations. Package name must be `com.zenntechinc.laundryondemand` (taken from your first `.aab` — it can never change afterwards).
3. **Internal testing first:** *Testing → Internal testing → Create release* → upload `app-release.aab` → add tester emails → start rollout. Install from the Play link on your phone and smoke-test login (OTP demo code `123456`), booking, tracking.
4. **Store listing** (required before production): app icon **512×512 PNG**, feature graphic **1024×500**, at least 2 phone screenshots (use the emulator/device captures of Splash, Home, Services, Tracking), short/full description, contact email.
   - ⚠️ The launcher icon is still Flutter's default — replace the mipmap icons with the branded hanger logo first (e.g. via `flutter_launcher_icons`) and rebuild.
5. **App content forms:** Privacy policy URL (required for apps collecting data — publish a simple page, e.g. GitHub Pages), Data safety (declare: phone number, email, user IDs collected for account/orders), Content rating questionnaire, Target audience, and any applicable declarations.
6. **Production release:** *Production → Create release* → reuse the tested `.aab` → staged rollout (e.g. 10% → 50% → 100%), add release notes. First review typically takes hours to a few days. Monitor *Android vitals* (crashes/ANRs) after rollout — you can halt a staged rollout anytime.

## 6. Deploy to Apple App Store (iOS)

> ⚠️ **iOS builds require a Mac with Xcode** (or a cloud Mac CI like Codemagic/GitHub Actions `macos` runners). This Windows PC cannot build iOS binaries. The steps below assume macOS + Xcode, or a CI job with the same commands.

1. **Apple Developer Program:** <https://developer.apple.com/programs> — **$99/year**, enrolment approval.
2. In Xcode: open `ios/Runner.xcworkspace` → target *Runner* → **Signing & Capabilities**: set your Team, enable *Automatically manage signing*. Bundle ID is already `com.zenntechinc.laundryondemand` (must match the App ID you create in App Store Connect).
3. Build & archive:
   ```bash
   flutter build ios --release --dart-define=API_BASE_URL=https://<your-service>.onrender.com/api
   ```
   Then in Xcode: **Product → Archive** → Distribute App → upload to App Store Connect. (Or configure `flutter build ipa` export options once signing is set up.)
4. **App Store Connect** (https://appstoreconnect.apple.com): My Apps → **+ New App** (platforms: iOS, name, bundle ID, SKU) and complete:
   - *App Information:* category (Lifestyle), privacy policy URL, support URL
   - *Pricing and Availability:* free, countries
   - *App Privacy:* declare data collected (contact info: phone/email; identifiers; usage data) matching the API's actual handling
   - *Age Rating* questionnaire; *Export compliance*: set `ITSAppUsesNonExemptEncryption` to `NO` in `ios/Runner/Info.plist` if you only use standard HTTPS crypto, to skip the prompt on every submission
   - *Screenshots:* 6.7″ (and 6.5″ if prompted) — capture from a simulator/device
5. **TestFlight first:** upload a build, add internal testers (up to 100), test login/booking on a real iPhone (`123456` demo OTP).
6. **Submit for review:** fill the review contact details and add a note for the reviewer, e.g. *“Test login: use any Egyptian mobile number, OTP code is `123456` (demo build).”* Review typically takes 1–3 days; address any rejection in App Review messages, bump build number, resubmit.

## 7. Shipping an update (both stores)

1. Bump `version:` in `pubspec.yaml` (both parts, e.g. `1.0.1+2`)
2. Rebuild the `.aab` / archive with the (possibly new) production `--dart-define` URL
3. Upload as a new release in Play Console (staged rollout) and/or a new build in App Store Connect + TestFlight, then promote/submit
4. Keep the upload keystore + Apple signing assets backed up — every update must be signed with the same upload key (Play) / team certificates (Apple)

## 8. Troubleshooting

| Problem | Fix |
|---|---|
| `INSTALL_FAILED_USER_RESTRICTED` via ADB | Enable **Install via USB** in Developer options (Xiaomi/HyperOS), keep phone unlocked, tap Install on the prompt |
| Install fails: signature mismatch | The installed build uses a different key (debug vs release). Uninstall the old app first (`adb uninstall com.zenntechinc.laundryondemand`) |
| App shows demo data / login times out on mobile data | Wrong API URL baked in: rebuild with `--dart-define=API_BASE_URL=https://<prod-url>/api` and confirm `/api/health/detailed` opens in the phone browser |
| Gradle stalls downloading engine jars on this PC | Missing local-Maven env var — set `FLUTTER_STORAGE_BASE_URL=file:///C:/Users/zenja/flutter_local_maven` (see §1) |
| Play Console rejects the bundle | Package name in Play Console must equal `applicationId` in `build.gradle.kts`; build number must be higher than any previous upload |
| Adding Firebase/Maps/Riverpod plugins later | Those Android plugins pin NDK 28.2 (`ndkVersion = flutter.ndkVersion`) — install it with `sdkmanager "ndk;28.2.13676358"` (slow on this network) or keep the app's `ndkVersion = "27.1.12297006"` pin in `build.gradle.kts` and accept plugin warnings |

## 9. Production checklist

- [ ] API live on Render + Neon with heartbeat (§ API guide), `/api/health/detailed` green
- [ ] Release signing keystore created, backed up, passwords stored safely
- [ ] Version bumped; release `.aab` built with the **production** `API_BASE_URL`
- [ ] Launcher icon replaced with branded artwork; screenshots captured
- [ ] Privacy policy URL published; Data safety / App Privacy forms match actual data use
- [ ] Internal testing (Play) / TestFlight (App Store) smoke-tested on a real device, including login + placing an order against production
