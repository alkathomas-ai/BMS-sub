# Setup guide

## Prerequisites

* **Flutter 3.38+ / Dart 3.10+** (`flutter --version`).
* **Android SDK** with a device or emulator (API 24+), and JDK 17.
* **Melos 8.**
  ```
  dart pub global activate melos
  ```
  Make sure `~/.pub-cache/bin` is on your `PATH`.

## Bootstrap

```
git clone <repo> && cd bms-mobile-apps
flutter pub get        # resolves the whole pub workspace (one lockfile)
melos bootstrap        # optional with pub workspaces; keeps IDE configs in sync
```

There is no `melos.yaml`. Melos 8 reads its config from the `melos:` key in
the root `pubspec.yaml`.

## Run an app

Each app has `dev`, `staging` and `prod` flavors. Pass the matching env file:

```
cd apps/station_manager     # or apps/service_app, apps/rider_app
flutter run --flavor dev --dart-define-from-file=../../config/env/dev.json
```

* **dev** uses mock data by default (`BMS_USE_MOCKS=true`). No backend is needed.
* **staging / prod** ship with empty URLs, so they also fall back to mocks
  until CI writes real values into the env files. Never commit real URLs or
  keys.

To use a real backend, set `BMS_USE_MOCKS=false` and `BMS_API_BASE_URL` in a
local, uncommitted copy of the env file.

**Google Maps (Rider).** Put `GOOGLE_MAPS_API_KEY` (or the Rider-only
`RIDER_GOOGLE_MAPS_API_KEY`) in the git-ignored `config/env/dev.local.json`
and run with `--dart-define-from-file=../../config/env/dev.local.json`.
Without a key the Rider app shows its stylised Kochi map. See
[maps.md](maps.md) for key restrictions and per-app Android setup.

## Demo accounts (mock mode)

| App | Person | Role | Phone | Code |
|---|---|---|---|---|
| Station Manager | Sneha Pillai | Station Manager | 98470 66120 | 4821 |
| Service | Vikram Krishnan | Service Manager | 98470 00000 | 4821 |
| Service | Riya Nair | Service Engineer | 98470 11234 | 4821 |
| Rider | Arjun Kumar | Rider | 98470 12345 | 123456 |

A number that belongs to another app's role is refused at sign-in, for
example a Service Engineer number in the Station app.

The Service app picks its shell from the signed-in role: Vikram gets the
Service Manager tabs, Riya the Service Engineer tabs. The engineer's
*Van stock* tab is off by default; add `--dart-define=SHOW_VAN_STOCK=true`
to show it.

To walk through the cross-app workflow, see `docs/app_workflows.md` §1.

## Common tasks

| Task | Command |
|---|---|
| Static analysis (fails on infos) | `melos run analyze` |
| Format / check formatting | `melos run format` / `melos run format:check` |
| All tests | `melos run test` |
| Regenerate freezed / json code | `melos run codegen` |
| Debug APKs (dev) | `melos run build:all:dev`, or `build:station:dev`, `build:service:dev`, `build:rider:dev` |
| Release APK | `cd apps/<app> && flutter build apk --release --flavor prod --dart-define-from-file=../../config/env/prod.json` |
| Regenerate launcher icons | `python3 tool/generate_launcher_icons.py` (needs Pillow) |
| Regenerate icon set from artifacts | `python3 tool/extract_icons.py` |

The APKs are written to
`apps/<app>/build/app/outputs/flutter-apk/app-<flavor>-<type>.apk`.

## Release signing

Create `apps/<app>/android/key.properties`. It is git-ignored.

```
storeFile=/abs/path/to/upload-keystore.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Without this file, release builds are signed with the debug key. That is
fine for local testing, but not for distribution.

## Application ids

| App | prod | staging | dev |
|---|---|---|---|
| Station Manager | `com.ice.bms.station` | `.stg` | `.dev` |
| Service | `com.ice.bms.service` | `.stg` | `.dev` |
| Rider | `com.ice.bms.rider` | `.stg` | `.dev` |

## Troubleshooting

* **Wrong Dart version errors.** Make sure the `dart` on your `PATH` is the
  one bundled with Flutter (`which dart`).
* **`Target of URI doesn't exist` for `*.freezed.dart`.** Run `melos run codegen`.
* **Gradle is slow the first time.** The first `assemble` downloads the
  Android Gradle Plugin and dependencies; later builds are incremental.
