# EduTrack - Personal Study and Learning Management (CI6330 CW2)

Flutter + Firebase Auth + Cloud Firestore + Provider + Dio. Android only.

## Setup (PowerShell, in this folder)
```powershell
flutter doctor
flutter create --platforms=android --org com.edutrack --project-name edutrack .
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure          # creates lib/firebase_options.dart + google-services
flutter analyze
flutter test
flutter run
```
`flutter create .` keeps the existing lib/ and pubspec.yaml; if it asks to overwrite `lib/main.dart`, keep ours (re-extract the zip if it was replaced).

### Firebase Console steps
1. Authentication -> Sign-in method -> enable **Email/Password**.
2. Firestore Database -> Create database (production mode).
3. Publish rules: `firebase deploy --only firestore:rules` (uses firestore.rules) or paste into Rules tab.

### Android tweaks (after `flutter create`)
- `android/app/build.gradle(.kts)`: set `minSdk = 23` (Firebase requirement).
- `android/app/src/main/AndroidManifest.xml`: add `<uses-permission android:name="android.permission.INTERNET"/>` and, for the local API test server only, `android:usesCleartextTraffic="true"` on `<application>`.

## API test server (HTTP 100/200/400/500)
```powershell
cd test_server
node server.js
```
Emulator reaches it at `http://10.0.2.2:3000`. Use the API icon in the app bar. For a physical device, change `baseUrl` in `api_service.dart` to your PC's LAN IP.
Note: HTTP 100 is an interim response handled by the transport; its end-to-end behaviour with Dart's HttpClient must be verified by you and is NOT yet verified.

## Architecture
`features/` (UI) -> `providers/` (Provider state) -> `data/repositories` (Firestore access) ; `data/services/api_service.dart` (REST/Dio).

## Offline / sync notes
- Firestore persistence caches documents the app has loaded; open Notes online first.
- `hasPendingWrites` / `isFromCache` snapshot metadata drive `SyncStatusIndicator`.
- Write futures only complete on server ack, so the repository applies a 3 s timeout; the local write is still queued and syncs on reconnect.
- Conflicts: Firestore is last-write-wins per field set; no conflict-copy mechanism is implemented (document this as a limitation).

## Verification status
Nothing here has been compiled or run by the author of this scaffold. Tick items in the acceptance checklist only after you test them.
