# App workflows

Every workflow here comes from the design artifacts (`docs/design-specs/*.md`).
Nothing is invented. Where the artifacts disagree, the spec docs record which
reading was implemented.

## 1. Mandatory cross-app workflow: fault → repair → confirmation

People: **Sneha Pillai** (Station Manager, GreenMile Fleet), **Vikram Krishnan**
(Service Manager, Kochi) and **Riya Nair** (Service Engineer). Escalations go
to **Kiran Das** (Super Admin, web).

The fault: **BMS_E12** cell over-temperature on **Station1 · C1 · Bay 4**, pack
**PK-127**, 61 °C.

| Step | Who / app | What happens | State after |
|---|---|---|---|
| A1 | Controller → Station app | Critical alert *Cell over-temperature*, 61 °C on PK-127 | Alert open |
| A2 | Sneha · Station | **Report fault** (type, priority, note, photo) | Issue `IS-0042` New · **bay locked for riders** |
| A3 | Vikram · Service (SM) | Reviews the issue and asks *"Is the cabinet fan running?"* | Issue Asked |
| A4 | Sneha · Station | Replies *"Fan is silent. Photo attached."* | Issue Ready |
| A5 | Vikram · Service (SM) | **Create work order** `WO-1042`, High, due +4 h | WO Unassigned · Issue Converted |
| A6 | Vikram · Service (SM) | **Assign** Riya (Free, 1.2 km) | WO Assigned (Riya sees "New") |
| A7 | Riya · Service (SE) | **Accept** → **Start travel** (ETA 6 min, 1.2 km) → **Arrived** | Accepted → En route → On site |
| A8 | Riya · Service (SE) | On site: **Open bay door** on the repair screen (confirm first). Logged as *Door opened on site*; Sneha and Vikram get *"C1 · Bay 4 door opened by Riya"* | `doorOpened`, bay door open |
| A9 | Sneha · Station | Sees *"Riya (Engineer) opened Bay 4 on site · 09:33"* in the timeline and the notification. **The Station Manager never opens the door** | — |
| A10 | Riya · Service (SE) | Repair checklist (5 items) → **Mark resolved**: fan 92 mm × 1, 3 photos, root cause *Fan failure* | Resolved (SE sees "Awaiting verify") |
| A11 | Vikram · Service (SM) | **Verify**: 4 safety checks → **Approve & close** (or **Reopen** with a reason) | Closed (or Reopened → back to Riya) |
| A12 | Sneha · Station | Sees *"WO-1042 fixed · please confirm"*. The bay **stays locked** | Closed |
| A13 | Sneha · Station | **Confirm fix** → bay returns to service. Or **Not fixed** with a reason → reopens | Confirmed (or Reopened) |

How to run it on a device (mock mode):

* **Station app.** Sign in as Sneha, open the alert and report it. The director
  then plays A3 and A5 to A8 and A10 to A11, with short delays (Riya opens
  the bay door herself). Confirm the fix at the end.
* **Service app.** Sign in as Vikram and work through IS-0042; the director
  answers as Sneha. Then sign out and sign in as Riya to do A7 to A10, and sign
  back in as Vikram to verify. The director then confirms as Sneha.

## 2. Work-order lifecycle (`WorkOrderWorkflow`)

| Action | Role | From | To |
|---|---|---|---|
| assign | SM | Unassigned | Assigned |
| reassign | SM | Assigned, Accepted, On hold, Reopened, Escalated | Assigned |
| decline (with reason) | SE | Assigned | Unassigned |
| accept | SE | Assigned, Reopened | Accepted |
| startTravel | SE | Accepted | En route |
| arrive | SE | En route | On site |
| startRepair | SE | On site | Repairing |
| openDoor (bay assets; every opening logged, may repeat) | SE (assigned engineer) | On site, Repairing, On hold | — |
| remoteOpenDoor (backup only; no UI yet) | SM | On site, Repairing, On hold | — |
| putOnHold (Needs a part / Needs help / Unsafe to continue / Something else + finding) | SE | Repairing | On hold |
| resume | SE | On hold | Repairing |
| orderPart (once) | SM | On hold | — |
| resolve (photo ≥ 1, root cause, parts, checklist) | SE | Repairing | Resolved |
| approveAndClose (4 safety checks) | SM | Resolved | Closed |
| reopen (Still overheating in the charge test / Photos don't show the new fan / Something else) | SM | Resolved | Reopened |
| escalate (to Kiran Das) | SM | any open state except Escalated | Escalated |
| changePriority (due = created + SLA: High 4 h, Medium 8 h, Low 24 h) | SM | any open state | — |
| confirmResolution | Station Manager | Closed | Confirmed (bay unlocked) |
| reportNotFixed (reason) | Station Manager | Closed | Reopened |

SM list grouping:

* **Open**
  * Unassigned
  * Assigned (Assigned, Accepted, En route, On site, Reopened)
  * Repairing (Repairing, On hold)
  * Escalated
* **To verify**: Resolved
* **Closed**: Closed, Confirmed

Bay lock rule: from the report until the Station Manager **confirms**.
Closing a work order alone never unlocks the bay, and *Return to service* is
refused while the work order is open.

### Bay door rule

The Service Engineer opens the bay door from the Service app once checked in
on site (On site or later, assigned engineer only). The Station Manager never
opens it and has no Open door button. Every opening is a work-order event
(*Door opened on site*, detail *"C1 · Bay 4 · from the Service app"*) and both
managers are notified: *"C1 · Bay 4 door opened by Riya"*. The Service Manager
keeps `remoteOpenDoor` as a backup (*Door opened remotely*). The old
"ask the station to open the door" step is gone; `WorkOrder.doorRequested`
stays in the model only to avoid regenerating code and is never set.

## 3. Issue lifecycle

New → Asked (SM question) → Ready (reporter replied) → **Converted** (work
order created). An issue can also be **Returned** to the reporter with a
reason, which unlocks the bay.

## 4. Inventory

Sneha requests packs for a station. The request goes to the **web-based
Inventory Manager**. In mock mode the director approves it, then dispatches a
van, and the transfer stages run Requested → Approved → On the way. Sneha
confirms each received pack, or reports missing packs; the request completes
when every pack is received, and station stock updates.

## 5. Rider swap

1. 07a How it works
2. 07a2 Scan the cabinet QR with the phone camera (or tap a card, use NFC or enter the cabinet OTP). See [Cabinet QR scanning](#cabinet-qr-scanning).
3. 07b Checking the rider. If there are unpaid dues, 07c **Locked**: pay ₹455, then continue.
4. 07d Verified
5. 07e Return PK-2041 into C1 · Bay 4
6. 07f Checking the pack
7. 07g Take PK-103 (98 %) from C2 · Bay 7
8. 07h Fit the pack
9. 07i Receipt

The swap then shows in Activity and Wallet.

### Cabinet QR scanning

The QR tab on 07a2 opens the back camera (`mobile_scanner`, with the ML Kit
model bundled in the APK, so it also works on phones without Google Play
services) and unlocks as soon as it reads a cabinet code. There's no button to
press.

* **Code format:** `snapgo://cabinet/<stationId>/<cabinetId>`, for example
  `snapgo://cabinet/kaloor-hub/C1`. Parsed by `CabinetQr`
  (`apps/rider_app/lib/features/swap/domain/cabinet_qr.dart`).
* **Where it's checked:** the app only checks the code's shape and sends the
  raw text as `code` in `POST /rider/swaps/{id}/unlock` with `method: qr`. The
  backend decides whether the cabinet belongs to the swap's station. The mock
  backend refuses another station's cabinet, an unknown cabinet and non-SnapGo
  text, and the message shows as a toast.
* **Camera problems:** if permission is denied or the device has no camera,
  the viewfinder says so and offers the cabinet OTP. "Can’t scan? Use the
  cabinet OTP" is always shown under the camera.
* **Widget tests** have no camera plugin. `CabinetScanner.useCamera` is off
  under `flutter test`, and the page falls back to the simulated "Scan QR"
  button.

**Test codes:** open [`docs/qr/index.html`](qr/index.html) on a laptop or
print it, start a swap at Kaloor Hub (the default on Home), and scan
*Kaloor Hub · C1* or *C2*. The sheet also has an unknown cabinet and a
non-SnapGo code for the error paths. The single SVGs are next to it.
