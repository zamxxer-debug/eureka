# Eureka

Eureka is a fitness companion built with Flutter and Material 3.

## Install the local Android demo

The app defaults to local-demo mode and does not initialize Firebase or require
a Firebase project or subscription. Create a demo account with any valid email
and a password of at least eight characters. The profile, workout log, and
settings are stored on the device; uninstalling the app removes that data.
Account credentials are local demo credentials, not production authentication.
The coach, location, and health-data integrations are simulated in this mode.

Every push and pull request builds an Android APK. In GitHub, open the
successful workflow run, download the `eureka-android-demo` artifact, extract
`app-release.apk`, then transfer it to the Android phone and open it. Approve
the Android prompt to install apps from that source if asked. The APK is
signed with the CI debug key for testing only and is not suitable for Play
Store distribution. The Android build requires Android 8.0 (API 26) or later.

## Development preview and Firebase emulators

When `LOCAL_DEMO=false` is supplied at build time, the app opens to Firebase
email authentication, then guides new accounts through a
four-question onboarding flow and saves a personalized starter plan. The
design-system gallery remains available at `/design-system` in debug builds.

```sh
flutter pub get
```

The Firebase Auth and Firestore emulators use ports 9099 and 8081; the emulator
UI is on port 4000. Start the emulators with:

```sh
npx --yes firebase-tools@16.0.1 emulators:start --project demo-eureka
```

In a second terminal, start the web preview:

```sh
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
```

To build a Firebase-backed version, pass `--dart-define=LOCAL_DEMO=false` and
configure the Firebase runtime values documented below.

Run the available checks with:

```sh
flutter analyze
flutter test
npm ci --prefix test/rules
npx --yes firebase-tools@16.0.1 emulators:exec --project demo-eureka --only auth,firestore "npm --prefix test/rules test"
```

Debug builds connect to the local emulators by default. Android emulators use
`10.0.2.2`; other targets use `127.0.0.1`. Set `FIREBASE_EMULATOR_HOST` when the
emulator host differs. For a real Firebase project, supply
`FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_MESSAGING_SENDER_ID`, and
the platform app IDs (`FIREBASE_WEB_APP_ID`, `FIREBASE_ANDROID_APP_ID`, and
`FIREBASE_IOS_APP_ID`) at launch. `FIREBASE_IOS_BUNDLE_ID` can override the
generated iOS bundle ID. Set `USE_FIREBASE_EMULATORS=false` to disable emulator
connections. No Firebase project credentials are stored in the repository.

The initial package constraints were checked against pub.dev on 2026-12-25:
Flutter Riverpod 3.5.0, go_router 18.2.1, freezed_annotation 3.1.0,
fl_chart 1.3.2, material_ui 1.14.0, Firebase Core 5.3.0, Firebase Auth 7.2.0,
Cloud Firestore 7.3.0, json_annotation 4.12.0, build_runner 2.17.2,
json_serializable 6.15.2, Freezed 4.0.3, and flutter_lints 6.0.0. They require
Dart 3.13 or later; go_router 18 also requires Flutter 3.44 or later. The
verified Flutter stable release at setup was 3.50.4.

The Firestore rules test package requires Node.js 24.12 or later. The current
phase includes email authentication, onboarding, profile rules, a saved starter
plan, offline-cached workout sessions, Today, Progress, nutrition search/logging,
cardio location previews, and consent-based recovery health previews.
Engagement controls and an opt-in, rate-limited Cloud Function coach are also
available. Release preparation remains in progress.

## Release checklist

- Create a Firebase project and supply platform app IDs through the documented
  `FIREBASE_*` launch variables.
- Configure Android/iOS signing, Health Connect/HealthKit capabilities, location
  permission strings, notification permissions, and barcode camera permissions.
- Replace the starter app icons and launch artwork with approved Eureka assets.
- Replace the deterministic Cloud Function coach response with an approved
  provider integration before handling live user prompts.
- Deploy App Check, Functions, Messaging, Storage, and Firestore rules only after
  reviewing the emulator suite and production privacy requirements.
- Run `flutter analyze`, `flutter test`, and the Firebase emulator suite as CI gates.
