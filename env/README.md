# Build environments

Public values only. The owner app talks to nothing but the partner portal API, so
one key per environment is enough. A secret or a `service_role` key never goes in
here: everything in this folder is compiled into the app and readable by anyone
who has the apk.

| File | Portal API |
|---|---|
| `stage.json` | `https://washup-vendor.vercel.app/api/v1` (stage database `tbcmgdwzarfdgzzmmele`) |
| `production.json` | `https://washup-partners.vercel.app/api/v1` (production database `euvtntyurffaeetyifrz`) |

Pick one with `--dart-define-from-file=env/<env>.json`; see the build commands in
the top-level `README.md`. Without the flag the app builds against **stage**, so
`flutter run`, `flutter test` and CI behave exactly as they did before this folder
existed.
