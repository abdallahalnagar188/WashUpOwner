# WashUpOwner

Flutter app for car wash owners on Wash Up.

The app uses the same API as the vendor dashboard (`/api/v1/vendor/*`), so
permissions, discounts and audit rules stay on the server.

## Current state

- API calls are in `lib/core/data/`. The API has no written documentation yet;
  `docs/api-notes.md` records what the dashboard calls.
- Bundle ID: `com.alnagar.washup.owner`
- iOS builds run from the Codemagic Workflow Editor, started by hand on `main`. Bump the build number in `pubspec.yaml` first. Android is built outside Codemagic.
- Shared look: theme, fonts and base widgets come from the customer app.

## Environments

The app talks to one thing only: the partner portal API. Which portal it talks to is
chosen at build time, with no code edit, from the files in `env/` (public values only
— never a secret or a `service_role` key):

| Environment | Portal API | Database |
|---|---|---|
| **stage** (default) | `https://washup-vendor.vercel.app/api/v1` | `tbcmgdwzarfdgzzmmele` |
| **production** | `https://washup-partners.vercel.app/api/v1` | `euvtntyurffaeetyifrz` |

Without `--dart-define-from-file` the build is **stage**, so `flutter run`, the tests
and CI behave exactly as they did before. Today's store builds are stage builds.

## Run

```bash
flutter pub get
```

```bash
flutter run --dart-define-from-file=env/stage.json
```

```bash
flutter run --dart-define-from-file=env/production.json
```

## Build

Android, stage:

```bash
flutter build apk --release --dart-define-from-file=env/stage.json
```

```bash
flutter build appbundle --release --dart-define-from-file=env/stage.json
```

Android, production:

```bash
flutter build apk --release --dart-define-from-file=env/production.json
```

```bash
flutter build appbundle --release --dart-define-from-file=env/production.json
```

iOS (the archive is built and uploaded from the Codemagic Workflow Editor; add the same
flag to its build command there):

```bash
flutter build ipa --release --dart-define-from-file=env/stage.json
```

```bash
flutter build ipa --release --dart-define-from-file=env/production.json
```

A release build needs the upload key in `android/key.properties` (GAP-056). Both
environments share one application id (`com.alnagar.washup.owner`), so a stage build and
a production build cannot sit on the same phone at the same time — the second install
replaces the first.

## Checks

```bash
flutter analyze
flutter test
```

**CI** (`.github/workflows/ci.yml`, GAP-055) runs both on every pull request and on pushes to
`main` / `ebrahim`, with Flutter 3.47.7 (the customer app's pinned version, GAP-057; bump them
together). No secrets: the tests fake the API.
