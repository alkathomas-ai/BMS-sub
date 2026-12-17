# API contracts: PROPOSED

> **Status: proposal only.** The backend has not been built and none of these
> endpoints are confirmed. They are written down so that:
>
> * the REST repositories (`bms_shared/lib/src/data/remote/`,
>   `bms_auth/RemoteAuthRepository`, and the rider app's remote stubs) have
>   something concrete to target;
> * the backend team can review them.
>
> Expect changes, and update this file and the remote repositories together.

## Conventions

* The base URL comes from `BMS_API_BASE_URL`, for example `…/api/v1`.
* JSON uses camelCase. Enum values are the Dart enum names, for example
  `enRoute` and `serviceEngineer`. (Model JSON uses snake_case for some enums
  via `@JsonEnum`; align these during review.)
* Success responses are either the resource itself or `{ "data": … }`. The
  client unwraps `data`.
* Errors look like this:

  ```json
  { "error": { "message": "Human readable", "fields": { "quantity": "1–20" } } }
  ```

  Status codes map to failures: 400/422 → Validation, 401 → Unauthorized
  (refresh once), 403 → Forbidden, 404 → NotFound, 409 → Conflict (stale
  state), 5xx → Server.
* Headers:
  * `Authorization: Bearer <access>`
  * `X-BMS-App: station_manager | service_app | rider_app`
* Times are ISO-8601 in UTC.
* Visibility is enforced by the server:
  * a Station Manager sees only their own stations;
  * an engineer sees only their own jobs;
  * a rider sees only their own data.

## Auth

| Method | Path | Body | Response |
|---|---|---|---|
| POST | `/auth/otp` | `{phone, roles: [..]}` | `{length, resendAfterSec}` |
| POST | `/auth/otp/verify` | `{phone, code, roles}` | `Session {accessToken, refreshToken, expiresAt, user}`. Returns 403 with a role message if the number's role is not in `roles`. |
| POST | `/auth/refresh` | `{refreshToken}` | `{accessToken, refreshToken, expiresAt}` |
| POST | `/auth/logout` | `{refreshToken}` | 204 |

## Stations and devices

| Method | Path | Notes |
|---|---|---|
| GET | `/stations` | `Station[]` with cabinets, bays, packs and chargers |
| GET | `/stations/{id}` | `Station` |
| POST | `/stations/{id}/commands` | `{type, cabinetId?, bayNumber?}` → `DeviceCommand` (pending). The ack also arrives on realtime. `returnToService` returns 409 while a work order is open. |
| GET | `/swaps?date=today&stationId=` | `SwapRecord[]` |
| GET | `/alerts?status=open` | `Alert[]` |

## Issues (Station Manager → Service Manager)

| Method | Path | Body | Who |
|---|---|---|---|
| GET | `/issues` | | StM: their own; SM: their region |
| POST | `/issues` | `{asset, faultType, priority, note, photos, alertId?}`. The server locks the bay. | StM |
| POST | `/issues/{id}/questions` | `{text}` → Asked | SM |
| POST | `/issues/{id}/replies` | `{text, photo?}` → Ready | StM |
| POST | `/issues/{id}/return` | `{reason}` → Returned, bay unlocked | SM |
| POST | `/issues/{id}/convert` | `{priority?}` → `WorkOrder` | SM |

## Work orders

`GET /work-orders` returns the list (visibility rules above).

Every lifecycle step is posted as
`POST /work-orders/{id}/actions/{action}` and returns the updated `WorkOrder`.
The server validates the transition with the same table as
`WorkOrderWorkflow` (`docs/app_workflows.md` §2) and returns 409 on a stale
state.

| action | Body | Role |
|---|---|---|
| `assign`, `reassign` | `{engineerId}` | SM |
| `order-part` | | SM |
| `close` | `{safetyChecks: [..4]}` | SM |
| `reopen`, `escalate` | `{reason}` | SM |
| `priority` | `{priority}` | SM |
| `decline` | `{reason}` | SE |
| `accept`, `start-travel`, `arrive`, `start-repair`, `resume` | | SE |
| `open-door` | (assigned engineer, on site; logged, both managers notified) | SE |
| `remote-open-door` | (backup unlock only) | SvM |
| `hold` | `{reason, finding}` | SE |
| `resolve` | `{checklistDone, photoCount, rootCause, parts, notes?, summary?}` (photo upload: see open questions) | SE |
| `confirm` | | StM |
| `not-fixed` | `{reason}` | StM |

`POST /work-orders` takes `{asset, title, priority, kind, description?, lockAsset}` (SM).

## Messages, team, inventory, notifications

| Method | Path | Notes |
|---|---|---|
| GET / POST | `/threads/{threadId}/messages` | `{text, photo?}` |
| GET | `/engineers` | `Engineer[]` (availability, active jobs, distance) |
| PATCH | `/engineers/{id}` | `{availability}`. An SE can change only their own. |
| GET | `/inventory/stock` | `StationStock[]` |
| GET / POST | `/inventory/requests` | `{stationId, quantity (1–20), note}`. Handled by the web Inventory Manager. |
| POST | `/inventory/requests/{id}/received` | `{packIds}` |
| POST | `/inventory/requests/{id}/missing` | `{packIds}` |
| GET | `/notifications` | for the current user |
| POST | `/notifications/{id}/read`, `/notifications/read-all` | |

## Rider (proposed; see `apps/rider_app/lib/features/*/data/*remote*`)

The rider endpoints live with the rider app's remote stubs: stations nearby,
reservations, swap sessions (scan → verify → return → check → pickup → fit →
receipt), wallet (balance, dues, top-up, transactions), activity and impact,
and support.

### Rider issue reports → Station Manager

| Method | Path | Body / notes |
|---|---|---|
| POST | `/rider/support/tickets` | `{category, stationId, cabinetId?, bayNumber?, packId?, note?}` → `SupportTicket` (echoes the location). `cabinetId` is required for `doorDidNotOpen`; `packId` for `wrongChargeLevel` and `batteryOverheating`. |
| PATCH | `/rider/me` | `{fullName}` → `RiderProfile` |

When the backend accepts a rider report, it also raises an `Alert` for that
station with `source: "rider"`. The alert carries `cabinetId`, `bayNumber`,
`packId`, `detail` (the rider's note) and `reportedBy` (name and phone). The
station's manager receives it like any other alert: through `GET /alerts`,
pushed over `bms/users/{id}/events`, and shown in the Station Manager app's
Alerts tab, where they can raise a work order from it. The mock apps can't
share data across devices, so the Station Manager mock seeds one example rider
report (`AL-898`).

## Realtime (backend-mediated MQTT, proposed)

| Topic | Payload |
|---|---|
| `bms/stations/{id}/telemetry` | `{type: "telemetry", packId, at, soc, voltage, currentA, tempC, soh, charging, stationId, cabinetId, bayNumber}` |
| `bms/stations/{id}/heartbeat` | `{type: "heartbeat", stationId, at, link}` |
| `bms/packs/{id}/telemetry` | same as telemetry |
| `bms/users/{id}/events` | `{type: "entity", entity: "work_order", id}`, `{type: "command_ack", commandId, success, error?}` |

Clients only subscribe. Topic ACLs must restrict each user to their scope.

## Open questions for the backend team

1. Photo upload: pre-signed URL flow vs multipart on `resolve` and `issues`.
2. Broker auth for mobile clients: short-lived JWT as the MQTT password, or mTLS.
3. Whether the OTP length is per role (4 for staff, 6 for riders, as in the designs) or global.
4. Pagination for history and swaps (cursor proposed).
5. The enum casing convention (camelCase vs snake_case).
