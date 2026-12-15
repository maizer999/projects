# baytoti

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Quick-code sharing (Firebase)

The PHP backend at `mazier.website/api` still owns list data and the 6-char
`inviteCode`. On top of that, Firebase Firestore is used only to exchange a
short 4-digit "quick code" that resolves to the 6-char invite — so family
members can join by typing 4 digits instead of 6 letters/digits.

Flow:

1. On device A, open **Members** and tap **إنشاء رمز سريع**. A 4-digit code is
   created in the `baytotiShareCodes` collection, mapped to the list's current
   `inviteCode`.
2. On device B, open the join dialog (settings or landing) and enter the 4
   digits. The app resolves them to the 6-char invite via Firebase, then runs
   the normal `joinViaCode` against the PHP backend.

### Config

Firebase connection values live in `firebase_config.json` (gitignored). Start
from `firebase_config.example.json` and fill in values from your Firebase
project. The POC and baytoti currently share the same `poc-firebase-mazier`
project; swap `firebase_config.json` to split them later.

Run with:

```bash
flutter pub get
flutter run --dart-define-from-file=firebase_config.json
```

If Firebase is unconfigured or fails to initialize, the app still works — the
quick-code UI is simply hidden and the HTTP 6-char invite flow continues as
before.

### Firestore rules

Deploy the `baytotiShareCodes` rules block from
`../../../../firebase_poc/firestore.rules` to the `poc-firebase-mazier`
project before using the feature. Anonymous sign-in must be enabled in Firebase
Auth.

### Platform baselines

- Android `minSdk` 23 (Firebase Auth requirement).
- iOS deployment target 15.0 (Firebase iOS SDK 12.x requirement).

