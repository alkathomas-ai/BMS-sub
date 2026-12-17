# BMS mobile apps

A Flutter monorepo for the BMS battery-swap platform. It contains three
independent Android apps built on shared packages:

| App | For | Path |
|---|---|---|
| **BMS Station** | Station Managers: stations, bays, alerts, fault reporting, repair tracking, inventory | `apps/station_manager` |
| **BMS Service** | Service Managers *and* Service Engineers (one app, role-based shells) | `apps/service_app` |
| **BMS Rider** | Riders: find stations, swap packs, wallet, activity, support | `apps/rider_app` |

The shared packages are in `packages/`:

| Package | Provides |
|---|---|
| `bms_core` | Results, errors, env, storage, utilities |
| `bms_models` | freezed models |
| `bms_network` | Dio client |
| `bms_auth` | OTP auth and roles |
| `bms_theme` | Design tokens |
| `bms_widgets` | UI kit |
| `bms_realtime` | MQTT-ready realtime and simulator |
| `bms_shared` | Repositories, workflow rules, mock backend, DI bootstrap |
| `bms_maps` | Google Maps building blocks (map widget, markers, controller); used by Rider |

The UI reproduces the three design artifacts. Their copies are in
`design/artifacts`, and the extracted specs are in `docs/design-specs`.

## Quick start

```
flutter pub get
cd apps/station_manager
flutter run --flavor dev --dart-define-from-file=../../config/env/dev.json
```

* Sign in as **Sneha Pillai** with `98470 10000` and code `1234`.
* Open the *Cell over-temperature* alert on Station1 · C1 · Bay 4 and report it.
* The simulated Service Manager and engineer take it from there.

See [`docs/setup_guide.md`](docs/setup_guide.md) for every app, the demo
accounts and the build commands.

## Docs

* [Architecture](docs/architecture.md): layers, mock backend, realtime, decisions.
* [Project structure](docs/project_structure.md)
* [App workflows](docs/app_workflows.md): the cross-app fault → repair → confirm flow, lifecycles.
* [Design system](docs/design_system.md)
* [API contracts (proposed)](docs/api_contracts.md)
* [Setup guide](docs/setup_guide.md)
* [Maps](docs/maps.md): `bms_maps`, Google Maps keys, Android setup.

## Status

* **Backend.** It is not available yet. All three apps run on an in-process
  mock backend that enforces the real workflow rules.
* **REST.** Repositories for the proposed contracts are already in place.
  Switch to them with `BMS_USE_MOCKS=false`.
* **MQTT.** The socket binding waits for the broker details; see the
  architecture doc.
