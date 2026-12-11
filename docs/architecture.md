# Architecture

## Goals

Three independent Android apps share one codebase for everything that is not
app-specific:

* **Station Manager.** Run swap stations, report faults, track repairs and manage pack stock.
* **Service.** One app for two roles: Service Manager (triage, assign, verify) and
  Service Engineer (execute jobs). The role picks the navigation shell and route guards.
* **Rider.** Find stations, swap packs, manage the wallet and see their activity.

Admin and Inventory Manager are **web-console roles**. The mobile apps only
send them requests (for example pack requests) and show the results.

## Layers

```
┌──────────────────────── app (per Android app) ───────────────────────────┐
│ presentation  pages / widgets  ──►  Cubits (flutter_bloc)                 │
│               GoRouter (auth + role guards), GetIt composition root       │
├──────────────────────── bms_shared ───────────────────────────────────────┤
│ domain        repository interfaces, inputs, WorkOrderWorkflow rules      │
│ data          BmsMockBackend + fixtures + ScenarioDirector │ REST repos   │
├──────────────── bms_auth · bms_network · bms_realtime ────────────────────┤
│ infrastructure  OTP auth/session, Dio ApiClient, realtime transport       │
├──────────────────────── bms_models · bms_core ────────────────────────────┤
│ entities (freezed/json), Result/Failure, env, storage, logging, formatters│
└───────────────────────────────────────────────────────────────────────────┘
UI kit: bms_theme (tokens, type) → bms_widgets (components). Used only by apps.
```

* **Clean Architecture, applied pragmatically.**
  * Each feature has `data/`, `domain/` and `presentation/`.
  * Use-case classes are only added where they carry logic. Most cubits call
    repositories directly.
  * The shared business rules live in `WorkOrderWorkflow` (a pure Dart table
    of action → role, allowed from-states and next state). Both the mock
    backend and the UI use it, so a button is never shown for an action the
    backend would refuse.
* **State.** Bloc/Cubit with Equatable states. Screens never call repositories directly.
* **Dependency injection.** `GetIt`.
  * `BmsBootstrap.register` wires the shared services: environment, storage,
    auth, appearance, realtime and repositories.
  * Each app then adds its own registrations on top.
  * Tests use a fresh GetIt with in-memory storage and zero latency.
* **Navigation.** GoRouter.
  * `refreshListenable` follows `AuthCubit`, and the redirects implement the
    auth and role guards.
  * Tabs use `StatefulShellRoute.indexedStack` with the shared floating
    `BmsNavBar`.
  * Full-screen flows sit outside the shell.
* **Models.** `freezed` + `json_serializable` in `bms_models`. Run `melos run codegen` after changing them.

## Errors

* Repositories return `Result<T>` (`Ok` / `Err(Failure)`) for commands, and a
  `Stream<T>` for live data.
* `Failure` is a sealed set: `NetworkFailure`, `ServerFailure`,
  `UnauthorizedFailure`, `ForbiddenFailure`, `NotFoundFailure`,
  `ValidationFailure(fieldErrors)`, `ConflictFailure`, `UnexpectedFailure`.
  * Dio errors and the proposed error envelope are mapped once, in `bms_network`.
  * Each failure carries a user-facing message, which cubits surface as error states or toasts.
* `401` triggers a single queued token refresh (`AuthInterceptor`). If the
  refresh fails, the user is signed out.

## Mock-first data

The backend does not exist yet, so the apps run against `BmsMockBackend`.
`BMS_USE_MOCKS=true` is the default, and mocks are forced on when no API URL
is configured. The mock backend:

* implements **every** repository interface, so switching to REST
  (`BMS_USE_MOCKS=false` plus an API URL) is a DI change only;
* seeds realistic data from the design artifacts (`fixtures.dart`), with times
  anchored to "now";
* enforces what a server would: role checks, state transitions, per-user
  visibility (an engineer sees only their own jobs; a Station Manager sees
  only their stations), bay locking and per-user notifications;
* simulates latency, offline mode (`offline = true`) and one-shot failures
  (`failNext`).

### Cross-app workflow without a server

Three apps on one phone cannot share in-process state. Each app therefore runs
its own backend, seeded at the point of the story where that app starts.
`ScenarioDirector` then plays the people who are not holding the phone:

| App | Seed | Director plays |
|---|---|---|
| Station Manager | `beforeReport`: BMS_E12 alarm live on Porter1 · C1 · Bay 4 | Vikram (asks, converts, assigns, closes), Riya (accepts, travels, asks for the door, repairs, resolves), Inventory Manager |
| Service | `issueReported`: IS-0042 waiting for triage | Sneha (answers, opens doors, confirms fixes), engineers other than Riya, Inventory Manager |
| Rider | Own rider fixtures | — |

In the Service app, SM and SE share **one** backend instance, so signing in as
Vikram and then as Riya continues the same work order. With a real backend the
director is not registered, and every step comes from the real person's app.
This is the one intentional simplification of the mock setup.

## Realtime

The design is **backend-mediated**. The apps never talk to station
controllers directly.

* Controllers publish telemetry and heartbeats to the broker, and the backend
  validates and enriches them.
* The apps subscribe to scoped topics: `stations/{id}/telemetry`,
  `packs/{id}/telemetry`, `stations/{id}/heartbeat` and `users/{id}/events`.
* `users/{id}/events` carries `EntityChanged(entity, id)` notifications. On
  each one, the remote repositories refetch over REST (with a 30 s polling
  fallback), so all business state still flows through the authenticated API.
* Commands (lock out, open door…) go through REST, never MQTT, and come back
  as `CommandAck`.

`bms_realtime` contains:

* `RealtimeClient`, the interface the apps depend on;
* `TransportRealtimeClient` / `MqttRealtimeClient`, which handle topic
  mapping, wildcard matching, decoding, and reconnect with exponential
  backoff and jitter over a `PubSubTransport` interface;
* `SimulatedRealtimeClient`, which drives realistic SoC and temperature
  curves, heartbeats and connection drops in mock mode. The bootstrap writes
  its readings back into the mock backend.

The concrete MQTT socket binding is **not** included. It waits for the broker
URL, auth scheme (token vs mTLS) and topic ACLs from the backend team. Until
then, REST mode uses polling only.

## Storage and offline

* `SharedPrefsKeyValueStore` holds settings: appearance and feature flags.
* `FlutterSecureStore` (Android Keystore / EncryptedSharedPreferences) holds
  the session and tokens.
* `JsonCacheStore` stores timestamped JSON snapshots, for "showing data from 09:12".
* `ConnectivityMonitor` drives the offline banners.
* Streams keep their last value while offline, and commands fail fast with
  `NetworkFailure`.

## Environments and security

* `config/env/{dev,staging,prod}.json` are passed with
  `--dart-define-from-file`. Staging and prod ship with empty URLs. They are
  filled in by CI from secrets and never committed.
* Android flavors `dev` / `staging` / `prod` give each app a distinct
  application id, name and launcher icon, so all nine variants can be
  installed side by side.
* Release signing reads `android/key.properties`, which is git-ignored.
* Google Maps keys come only from dart-defines (the git-ignored
  `config/env/*.local.json` or CI secrets). Each app's Gradle build copies
  them into the manifest; see [maps.md](maps.md).
* No credentials, API keys or production endpoints exist in source. Demo OTP
  codes exist only in `MockAuthRepository`, which is used only in mock mode.

## Key decisions

| Decision | Why |
|---|---|
| Melos 8 + pub workspace (config under `melos:` in the root `pubspec.yaml`, no `melos.yaml`) | Melos 7+ moved configuration into the pubspec. One lockfile keeps all apps on identical package versions. |
| One Service app, with the role choosing the shell | Required by the brief. SM and SE share models, workflow rules and most of the work-order UI. |
| Workflow rules as a data table | One source of truth for the backend mock, UI enablement and tests. |
| In-process mock backend instead of per-screen fake data | Workflows really work end to end, and the same contracts later go to REST. |
| Rider-only models stay in `apps/rider_app` | Avoids polluting shared models with rider wallet and swap-session types. |
