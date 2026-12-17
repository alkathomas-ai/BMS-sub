# Project structure

```
bms-mobile-apps/
├── pubspec.yaml              # pub workspace + Melos 8 config (melos: key)
├── analysis_options.yaml     # strict lints shared by every package/app
├── config/env/               # dev.json / staging.json / prod.json (dart-defines)
├── tool/                     # repo scripts (icon generator, icon extractor)
├── design/artifacts/         # read-only copies of the UI source-of-truth artifacts
├── docs/                     # architecture, workflows, design system, API contracts…
│   └── design-specs/         # per-app screen specs extracted from the artifacts
├── packages/
│   ├── bms_core/             # Result/Failure, env, logging, storage, clock, formatters
│   ├── bms_models/           # freezed + json models shared across apps
│   ├── bms_network/          # Dio ApiClient, interceptors, error mapping
│   ├── bms_auth/             # phone+OTP auth, session, roles, permissions, cubits
│   ├── bms_theme/            # tokens (artifact T.dark/T.light), type scale, ThemeData, Urbanist
│   ├── bms_widgets/          # design-system components (buttons, cards, nav pill, sheets…)
│   ├── bms_realtime/         # realtime abstraction, MQTT-ready transport, simulator
│   ├── bms_shared/           # repository contracts, work-order workflow rules,
│   │                         # mock backend + fixtures + scenario director,
│   │                         # REST implementations, DI bootstrap, AppearanceCubit
│   └── bms_maps/             # Google Maps building blocks (map widget, marker/route
│                             # types, controller, marker icons); Rider only so far
└── apps/
    ├── station_manager/      # Android app 1 — Station Manager
    ├── service_app/          # Android app 2 — Service Manager + Service Engineer (role-based)
    └── rider_app/            # Android app 3 — Rider
```

## Dependency direction

```
apps ──► bms_shared ──► bms_auth ──► bms_network ──► bms_core
   │          │            └──────► bms_models ────┘
   │          └──► bms_realtime ──► bms_models
   ├──► bms_widgets ──► bms_theme
   └──► bms_maps ──► google_maps_flutter   (Rider only; no theme/widgets/app imports)
```

Packages never import apps. `bms_widgets` knows nothing about repositories;
`bms_shared` knows nothing about widgets (except `AppearanceCubit`, which only
exposes a `ThemeMode`).

## Inside an app

Feature-first, Clean Architecture per feature:

```
apps/<app>/lib/
├── main.dart                 # ensureInitialized → configureDependencies → runApp
├── app/
│   ├── di.dart               # BmsBootstrap.register + app-only registrations (GetIt)
│   ├── app.dart              # MaterialApp.router, BmsTheme light/dark, AppearanceCubit
│   ├── router.dart           # GoRouter: auth redirect, role guards, shell with BmsNavBar
│   └── routes.dart           # route path constants
├── features/<feature>/
│   ├── data/                 # app-only repositories (mock + remote) when not in bms_shared
│   ├── domain/               # app-only entities / use cases (only when they add value)
│   └── presentation/
│       ├── cubit/            # Cubit + State (Equatable)
│       ├── pages/            # one widget per routed screen
│       └── widgets/          # feature-local widgets
└── core/                     # app-wide helpers that are not worth a package
apps/<app>/test/              # unit, cubit, widget, navigation and role tests
```

Rules:

* Screens read state only through cubits; cubits depend on repository
  **interfaces** from `bms_shared` (or the app's own `domain/`), resolved with
  GetIt. No widget talks to the mock backend directly.
* Repositories return `Result<T>` for commands and `Stream<…>` for live data;
  cubits turn `Err` into an error state with the failure's message.
* Visual building blocks come from `bms_widgets` and colours/typography from
  `context.bms` / `BmsType`. App-specific composites live in the feature's
  `widgets/` folder.
* Models used by more than one app live in `bms_models`; rider-only models
  (wallet, swap session, rider stations) stay in `apps/rider_app`.

## Flavors

Every app has `dev`, `staging` and `prod` Android product flavors with distinct
application ids (`com.ice.bms.<app>[.dev|.stg]`), names (`BMS Station Dev` …)
and launcher icons (`tool/generate_launcher_icons.py`). Runtime settings come
from `config/env/<flavor>.json`:

```
cd apps/station_manager
flutter run --flavor dev --dart-define-from-file=../../config/env/dev.json
```
