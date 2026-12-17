# ICE Station Manager — Implementation Spec (Flutter)

Source: `design/artifacts/station_manager/*.dc.html` + `canvas.json` (canvas title `station-manager-v1`, created 2026-12-01).
Target: Android phone, design frame **390 × 844 logical px** (board corner radius 44 is only the device-frame mock; not an app element).
Persona: **Sneha Pillai**, Station Manager, GreenMile Fleet (franchise), 4 stations in Kochi. Her Service Manager is **Vikram** (Kochi region). Engineer in the story is **Riya Nair**.

All colours below are theme tokens `t.<name>` (full light/dark tables in Appendix A). Icons are `I.<key>` SVG path strings on a 24×24 viewBox (Appendix B). Default theme in every file is **light**; dark is a full alternative (`theme` prop `light|dark`).

---

## 0. Global conventions (apply everywhere unless a screen says otherwise)

### 0.1 Typography
- Font family **Urbanist** (Google Fonts, weights 400/500/600/700/800), fallback system sans.
- Inputs/buttons inherit the font. Placeholder colour = inherited colour at opacity 0.6.
- Common styles:
  - Screen title (detail screens): 700, 22px (WorkOrderDetail 21px).
  - Tab-root screen title (Alerts, Inventory, Account): 700, 26px, letter-spacing −0.02em, preceded by a 13px `t.mute` overline.
  - **Section label**: 11px, weight 600, letter-spacing 0.06em, UPPERCASE, colour `t.accText`. Often in a row with a right-aligned 12px `t.mute` note (space-between).
  - Card title 15–16px bold (700 via `<strong>`), secondary line 12px `t.mute`.
  - KPI numbers: 700 20px line-height 1.
  - Chips/tags: 10–12px, weight 700/800.

### 0.2 Icons
- Render each `I.<key>` as a single `<path d>` inside a 24×24 viewBox, `fill: none`, `stroke: currentColor`, round caps & joins. Size and stroke width vary per use (given per element as `size/stroke`, e.g. `20/2`).
- Recommended Flutter approach: `flutter_svg` with a generated SVG string per key, or a custom `CustomPainter` parsing the path data. Colour comes from the parent foreground.
- A few inline paths are not in `I` — they are listed verbatim where used (e.g. `wifiOff`, `rupee`, `arrowRight`, `doubleTick`, `sliders`).

Extra inline paths used:
- `wifiOff` (offline): `M2 8.8a15 15 0 0 1 20 0M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M12 20h.01M3 3l18 18`
- `arrowRight`: `M5 12h14M13 6l6 6-6 6`
- `sliders` (station controls button): `M4 6h16M4 12h16M4 18h16M8 4v4M16 10v4M10 16v4`
- `rupee`: `M6 3h12M6 8h12M6 3c6 0 6 10 0 10l8 8`
- `doubleTick` (message receipt): `M2 12l5 5L18 6M9 15l2 2L22 6`
- `spinnerArc`: `M12 3a9 9 0 0 1 9 9`
- `eye` path also inlined in Alerts (same as `I.eye`).

### 0.3 Fault/title → icon mapping (`F`, shared in all files) and default
```
'Cell over-temperature':'temp', 'Door lock fault':'lock', 'Door lock won’t release':'lock', 'Door lock cycles slowly':'lock',
'Comms loss':'signal', 'Comms loss on bay':'signal', 'Charger no output':'plug', 'Pack not detected':'battery',
'Fan failure':'fan', 'Fan noise, high cabinet temp':'fan', 'Loose connector':'link', 'Loose DC connector':'link',
'Firmware bug':'cpu', 'Firmware bug, BMS reboot loop':'cpu', 'Worn latch':'latch', 'Worn latch, Bay 2':'latch',
'Power supply':'power', 'Water ingress':'drop', 'Other':'dots', 'Quarterly cabinet check':'shield'
fi(title) = I[F[title] || 'wrench']
```
(This map is shared with the Service app; it implies the global fault-type vocabulary — see §5.)

### 0.4 Tone helper (shared)
```
tone(k) = { bad:[t.badBg,t.bad], warn:[t.warnBg,t.warn], info:[t.infoBg,t.info], ok:[t.chip,t.accText], mute:[t.surf2,t.mute] }[k] || [t.surf2,t.mute]
```
Every "tinted icon tile + matching chip" uses one pair: background = first, foreground = second. Implement as `enum Tone { bad, warn, info, ok, mute }` with `bg(theme)`/`fg(theme)`.

### 0.5 Recurring components

**Screen root**: `t.bg` background, `t.text` foreground, fixed 390×844, overflow hidden, `position: relative` (overlays are absolutely positioned inside).

**Scroll body** (`.sc`): full height, vertical scroll, column flex, children don't shrink. Padding `54px 20px <bottom>`; bottom = 120 when a bottom nav is present, 130 when a sticky bottom action bar is present, 40 otherwise. Gap 14 or 16 (given per screen). Thin scrollbar `rgba(128,134,140,.6)` 6px, radius 3 (optional on Android).

**Back button**: 44×44, radius 14, bg `t.surf`, 1px border `t.line`, icon `I.back` 20/2. Header row: `[back] gap12 [title column (gap 2): h1 + 12px t.mute subtitle] [optional trailing]`.

**Icon tile**: square, rounded (e.g. 44×44 r14, 40×40 r13, 36×36 r12, 32×32 r10, 28×28 r9), tinted with a tone pair, icon centred.

**Card**: bg `t.surf`, 1px `t.line` border, radius 22 (list cards), 20 (panels), 18 (rows); padding 14 (12–14 for rows).

**Hero card**: bg `t.hero`, 1px `t.hLine` border (transparent in dark), radius 24–26, padding 16–18. Secondary text inside uses `t.hMute`, tints `t.hTint`.

**Primary button**: bg `t.acc`, text `#0A0C0F` (always dark, both themes), height 54, radius 16, 15px w700, centred row gap 8, leading icon 18/2.2. Compact variants: 46h r14 14px; 44h r14 13–14px.

**Secondary button**: bg `t.surf`, 1px `t.line`, text `t.text`, height 54, radius 16, 14px w700.

**Destructive solid**: bg `t.bad`, text `t.onBad`.

**Disabled button**: bg `t.surf2`, text `t.mute`, no border.

**Segmented control** (tablist): grid of N equal columns, gap 4, padding 4, radius 18, bg `t.surf`, 1px `t.line`. Segment: no border, radius 14; selected → bg `t.acc`, fg `#0A0C0F`, shadow `0 2px 8px rgba(74,106,0,0.25)`; unselected → transparent, fg `t.mute`, no shadow. Weight 700.

**Filter pill row**: horizontal scroll, scrollbar hidden, bleeds to screen edges (margin 0 −20, padding-left 20, trailing 12px spacer). Pill: height 36–38, padding 0 12–13, radius 999, 13px w600; selected → bg `t.acc`, border `t.acc`, fg `#0A0C0F`; unselected → bg `t.surf`, border `t.line`, fg `t.text`.

**Choice tile (radio/toggle chip)**, two styles:
- "Strong": selected bg `t.acc`, border `t.acc`, fg `#0A0C0F` (stations, cabinets C1/C2, fault-type tiles).
- "Soft": selected bg `t.chip`, border 1.5px `t.accText`; unselected bg `t.surf` or `t.bg` with `t.line`/transparent border (bays, priority, chargers, sheet options).

**Bottom sheet (modal)**: full-screen overlay, z above content, bg `t.scrim`; the empty area above the sheet is a tap target that closes the sheet. Sheet: bg `t.surf`, radius 28 28 0 0, padding 12 20 30, column gap 14; first child is a grabber 40×5 radius 3 `t.surf2` centred. Enters with slide-up (`translateY(100%) → 0`, .45s cubic-bezier(.16,1,.3,1)). Title 19px bold.

**Sticky bottom action bar** (ReportFault, WorkOrderDetail): absolute bottom-0 full width, padding 14 20 30, bg `t.bar` (translucent) with backdrop blur 18, top border 1px `t.line`; holds one full-width button or a 2-column grid `1fr 1.4fr` gap 10.

**Bottom navigation bar** — see §2.2.

**Timeline row**: left rail column (icon circle 30–32px tone-tinted, below it a 2px vertical line `t.line`, flex-grows, min-height 8–10; the last row's line is transparent), right column padding `4–5px 0 12px` with bold 13–14px title and 12px `t.mute` subline. Gap 12.

**Avatar (initials)**: circle; Sneha = "SP", Vikram = "VK" (bg `t.surf2`, fg `t.text`), Riya = "RN" (bg `t.acc`, fg `#0A0C0F`), others (RS, RP, MT, AJ, NV, FA, AK, JM) bg `t.surf2` or `t.acc` as noted.

**Battery glyphs** (3 sizes):
- *Mini vertical* (Stations list, ReportFault bay picker): cap 6×2 radius 1 1 0 0; body 14×22, 1.5px border, radius 4, padding 1.5, fill aligned bottom with height = level %, fill radius 1.5.
- *Medium vertical* (StationDetail bay tile): cap 10×3 r 2 2 0 0; body 24×40, 2px border, radius 6, padding 2, fill radius 3.
- *Horizontal* (Swaps): body 30×16, 2px border radius 4, padding 1.5, fill width = level %, radius 1.5; nub 2×6 radius 0 1 1 0 on the right.
- *Large cell stack* (BayControl hero): cap 34×8 r 4 4 0 0 colour `t.text`; body 84×138, 4px `t.text` border, radius 16, padding 5; 5 cell bars stacked bottom-up (column-reverse) gap 4 radius 4; SoC label centred 800 22px `t.text` with `text-shadow 0 1px 0 t.surf`.

### 0.6 Motion (keep subtle; all disabled when "reduce motion" is on)
- `fu` entrance: fade + translateY 18→0, .9s cubic-bezier(.16,1,.3,1); stagger classes `d1..d5` = +0.08s each. Apply to top-level sections in order.
- `pulse`: outward ring shadow from 0 to 9px spread in colour `--p` fading to transparent, 1.6s ease-out infinite. Used on faulted bays, alert icon tiles, live dots, the "current" step in inventory trackers, the WO hero icon when action is needed.
- `chg`: opacity 0.55↔1, 1.6s ease-in-out infinite — "charging" fills, reconnecting dot, faulted pack cells.
- `grow`: scaleX 0→1 from left, 1.1s delay .3s (progress bars). `float`: translateY 0↔−6px 3.2s (hero badges). `ty`: pop-in (translateY 8 scale .8→1) .4s for OTP digits & photo thumbs. `drop`: lock tile drops in (ReportFault success). `spin`: 1s linear rotate. `count`: 15s linear ring countdown (stroke-dashoffset 0→276.5 on r=44 circle). `up`: sheet slide-up.

---

## 1. Screen inventory

App page boards (canvas order):

| # | Title (canvas.json) | File | Purpose | Bottom nav |
|---|---|---|---|---|
| 01 | 01 Sign in | `Main.dc.html` | Phone-number entry, send OTP | no |
| 02 | 02 Verify OTP | `VerifyOtp.dc.html` | 4-digit OTP, role gate (Station Managers only) | no |
| 03 | 03 Stations | `Stations.dc.html` | Home/dashboard: greeting, alert banner, fleet KPIs, station list, quick actions | **yes (Stations active)** |
| 04 | 04 Station detail | `StationDetail.dc.html` | One station (Station1): KPIs, tabs Bays / Chargers / Bookings / Activity, station-controls sheet | no |
| 05 | 05 Bay control | `BayControl.dc.html` | One bay (C1 · Bay 4): pack hero, fault card, linked WO, remote commands with confirm/pending/ok/fail sheets | no |
| 06 | 06 New work order | `ReportFault.dc.html` | Report a fault on a bay/charger → bay locks, issue sent to Service Manager | no |
| 07 | 07 Alerts | `Alerts.dc.html` | Open alerts + read-only work-order list | **yes (Alerts active)** |
| 08 | 08 Swaps today | `Swaps.dc.html` | Swap log for Station1 today, filters | no |
| 09 | 09 Inventory | `Inventory.dc.html` | Stock per station, request packs from Inventory Manager, track requests/transfers, confirm receipt | **yes (Inventory active)** |
| 12 | 12 Account | `Account.dc.html` | Profile, Service Manager contact, connection state, notification prefs, recent notifications, sign out | **yes (Account active)** |
| 13 | 13 Work order detail | `WorkOrderDetail.dc.html` | Issue/WO lifecycle tracker for WO-1042 (step-driven) | no (sticky action bar) |
| 14 | 14 Messages | `Thread.dc.html` | Chat thread for WO-1042 (Vikram · Riya · you) | no (composer) |
| 15 | 15 Notifications | `Notifications.dc.html` | Notification inbox with filters | no |

(Numbers 10 and 11 are unused in this canvas.)

Workflow A page (`wfa`) boards — thin wrappers around the base screens with a `step` prop (only `WorkOrderA2` and `ThreadA4` wrappers were downloaded; all logic lives in the base files):

| Board | Title | Base screen + props |
|---|---|---|
| BayControlA1 | A1 · 09:11 · Sneha sees the fault | BayControl `step=A1` |
| ReportFaultA2 | A2 · 09:12 · Reports it · bay locks | ReportFault (no step; shows form → success overlay) |
| WorkOrderA2 | A2 · 09:12 · Issue sent to Vikram | WorkOrderDetail `step=A2` (confirmed from file) |
| WorkOrderA3 | A3 · 09:14 · Vikram asks a question | WorkOrderDetail `step=A3` |
| ThreadA4 | A4 · 09:16 · Sneha replies with a photo | Thread `step=A3` (confirmed from file: the A3 thread with the reply pre-drafted + photo attached; sending produces the 09:16 reply) |
| WorkOrderA5 | A5 · 09:18 · WO-1042 created | WorkOrderDetail `step=A5` |
| WorkOrderA8 | A8 · 09:23 · Riya on the way | WorkOrderDetail `step=A8` |
| WorkOrderA9 | A9 · 09:31 · Riya on site | WorkOrderDetail `step=A9` |
| BayControlA10 | A10 · 09:33 · Opens the door for Riya | BayControl `step=A10` |
| WorkOrderA11 | A11 · 10:05 · Resolved by Riya | WorkOrderDetail `step=A11` |
| WorkOrderA12 | A12 · 10:20 · Confirm, or Not fixed | WorkOrderDetail `step=A12` |
| BayControlA12 | A13 · 10:24 · Return to service | BayControl `step=A12` |
| ThreadA13 | A13 · The full conversation | Thread `step=A13` |

Canvas notes (green sticky notes on the Workflow A page):
- "Next: A3–A6 happen on Vikram’s phone → SM-UI-v1 › Workflow A"
- "A6–A11: Riya accepts, travels and repairs on her phone → SM-UI-v1 › Workflow A"
- "A12: Vikram runs the 4 safety checks and closes WO-1042 on his phone → SM-UI-v1 › Workflow A"
(SM-UI-v1 = the Service app designs in `design/artifacts/service_app/`.)

Prop knobs exposed by base screens (useful as state variants to support):
- All: `theme: light|dark` (default light).
- VerifyOtp: `role: station|other` (default station).
- BayControl: `step: A1|A8|A10|A12` (default A8), `bayState: faulted|ready|reserved` (default faulted), `offline: bool` (default false).
- WorkOrderDetail: `step: A2…A13` (default A8).
- Thread: `step: A3|A13` (default A3).
- Account: `connection: live|reconnecting` (default live).

---

## 2. Navigation map

### 2.1 Links (`href`) per screen
| From | Element | To |
|---|---|---|
| Sign in | "Send OTP" | Verify OTP |
| Verify OTP | Back | Sign in |
| Verify OTP | "Continue" (role ok) | Stations |
| Verify OTP | "Use another number" (refused) | Sign in |
| Stations | "SP" avatar | Account |
| Stations | Bell (badge 3) | Notifications |
| Stations | Red alert banner "3 open alerts" | Alerts |
| Stations | Each station card | Station detail (mock always Station1) |
| Stations | Quick action "New work order" | New work order |
| Stations | Quick action "Request packs" | Inventory |
| Station detail | Back | Stations |
| Station detail | KPI Ready / Charging | (self) Station detail |
| Station detail | KPI Faulted | Alerts |
| Station detail | KPI Swaps today | Swaps today |
| Station detail | Any bay tile | Bay control |
| Station detail (Chargers tab) | "Report a charger fault" | New work order |
| Station detail | Sliders button | opens Station controls sheet (local) |
| Bay control | Back ("Back to Station1") | Station detail |
| Bay control | WO row (WO-1042 · Riya Nair) | step A10 → WorkOrderA9; A12 → WorkOrderA12; else → WorkOrderA8 |
| Bay control (A1) | "Report this fault" | New work order |
| New work order | Back | Stations |
| New work order success | "Track this issue" | WorkOrderA2 (Work order detail @A2) |
| New work order success | "Back to stations" | Stations |
| Alerts | "New work order" (header) | New work order |
| Alerts | Alert with WO: "Track work order" | WO-1042 → WorkOrderA8; WO-1039 → BayControl (mock shortcut; should open WO detail) |
| Alerts | Alert without WO: "Raise work order" | New work order |
| Alerts | "View" | Station detail |
| Swaps | Back ("Back to Station1") | Station detail |
| Inventory | (sheets only) | — |
| Account | Service Manager "Call" | `tel:+919847020001` |
| Account | Notification rows | see list in §3.12 |
| Account | "Sign out" | Sign in |
| Work order detail | Back ("Back to alerts") | Alerts |
| Work order detail | Bay row "Station1 · C1 · Bay 4" | Bay control |
| Work order detail | "Reply to Vikram" (A3) | Messages |
| Work order detail | "Open the door" (A10 banner) | BayControlA10 |
| Work order detail | Engineer "Call" | `tel:+919847020002` |
| Work order detail | Engineer "Message" | Messages |
| Work order detail | "Messages · N" (timeline header) | Messages |
| Work order detail | Bottom bar default button | per step (§4.2) |
| Work order detail | "Return Bay 4 to service" (A13) | BayControlA12 |
| Messages | Back ("Back to the work order") | Work order detail |
| Notifications | Back | Stations |
| Notifications | Each row | per row (§3.15) |

### 2.2 Bottom navigation bar
Shown on: **Stations, Alerts, Inventory, Account** (the four tab roots). Not shown on any other screen.

Tabs, in order:
| # | Label | Icon key | Target |
|---|---|---|---|
| 0 | Stations | `I.cabinet` | Stations |
| 1 | Alerts | `I.bell` | Alerts |
| 2 | Inventory | `I.battery` | Inventory |
| 3 | Account | `I.user` | Account |

Visual spec: floating pill, absolutely positioned left 16, right 16, bottom 24, height 68, radius 26, bg `t.bar`, 1px `t.line`, shadow `0 20px 40px rgba(0,0,0,0.18)`, backdrop blur 18, horizontal padding 10, items `space-between`, vertically centred, z-index above scroll content.
Tab item: height 48, min-width 48, radius 18, icon 21/1.9, gap 8, 13px w600.
- **Active**: bg `t.acc`, fg `#0A0C0F`, horizontal padding 16, icon + label text visible.
- **Inactive**: transparent, fg `t.mute`, padding 0, icon only (label is accessibility label only).

---

## 3. Screens (top to bottom)

### 3.1 01 Sign in — `Main.dc.html`
Root column: padding `54 24 32`, gap 22, NOT scrollable (fixed layout).

1. **Hero illustration** (decorative, `fu`): height 210, radius 28, bg `t.hero`, 1px `t.hLine`, clip.
   - Radial glow circle 260×260 at left −40, top −70: `radial-gradient(closest-side, t.glow, transparent)`.
   - Canopy bar: left/right 22, top 22, height 12, radius 6, `t.hTint`. Two posts: 6px wide, radius 3, `t.hTint`, at left 34 and right 34, top 34 → bottom 20. Ground line: left/right 22, bottom 16, height 4, radius 2, `t.hTint`.
   - Bottom-left row (left 56, bottom 20, gap 12, align bottom): two **cabinets** + one **kiosk**.
     - Cabinet: width 88, padding 8, radius 12 12 4 4, bg `t.hTint`, 2-col grid gap 5 of 8 slots. Slot: height 22, radius 5, bg `t.hero`, padding 3, fill aligned bottom radius 3.
     - Fill rule: level `v` → height `v*100%`, colour `t.hRing` if v ≥ 0.5 else `t.warn`; the faulted index → height 100%, colour `t.bad`, `pulse`.
     - Cabinet 1 levels `[0.9,0.7,1,0.4,0.8,0,0.95,0.6]` (no fault). Cabinet 2 levels `[0.85,1,0.3,0.7,0.9,0.75,0,0.8]`, faulted index 3 (4th slot).
     - Kiosk: 28×84, radius 8 8 4 4, `t.hTint`, padding-top 10, with a screen 14×10 radius 3 `t.hRing`.
   - Floating badge (class `float`): right 24, top 46, 52×52, radius 18, bg `t.acc`, fg `#0A0C0F`, shadow `0 10px 30px t.glow`, icon `I.bolt` 24/2.
2. **Brand block** (`fu d1`, column gap 8):
   - Eyebrow row gap 8: icon `I.cabinet` 14/2.2 + text "ICE Station Manager" — 11px w700, ls .06em, uppercase, `t.accText`.
   - H1 "Run your stations, bay by bay." — 700 30px/1.1, ls −0.02em.
3. **Feature tiles** (`fu d2`): 3-col grid gap 8. Tile: padding 10, radius 16, bg `t.surf`, 1px `t.line`, column gap 6, left-aligned; icon tile 32×32 r10 (icon 17/2); label 12px w700.
   - "Live bays" — `I.battery`, bg `t.chip`, fg `t.accText`
   - "Alerts" — `I.bell`, bg `t.badBg`, fg `t.bad`
   - "Inventory" — `I.box`, bg `t.infoBg`, fg `t.info`
4. **Phone input** (`fu d3`): height 56, radius 16, 1px `t.line`, bg `t.surf`, text `t.text` 16px w600, padding `0 16 0 48`; leading icon `I.phone` 20/1.9 `t.mute` at left 16, top 17. Accessible label "Phone number or customer ID". Prefilled value **"+91 98470 10000"**.
5. **Footer** (`fu d4`, pushed to bottom with margin-top auto, column gap 12):
   - Primary button **"Send OTP"** (height 56, radius 18) with leading `I.msg` 18/2.2 → Verify OTP.
   - Caption row centred gap 6: `I.shield` 14/1.9 + "Only Station Managers can sign in" — 12px `t.mute`.

### 3.2 02 Verify OTP — `VerifyOtp.dc.html`
Root column padding `54 24 32`, gap 22, not scrollable.
1. **Header** (`fu`): Back button → Sign in (aria "Back to sign in"); text "Step 2 of 2" 14px w600 `t.mute`.
2. **Illustration** (`fu d1`, decorative, height 180, centred): glow circle 180 `radial-gradient(t.glow)`; floating card (`float`) 104×150 radius 22 bg `t.surf` 1px `t.line`, shadow `0 20px 40px rgba(10,12,15,0.10)`, column gap 10: 52×52 r16 `t.acc` tile with `I.msg` 26/2 in `#0A0C0F`; row of 4 dots 10×10 `t.accText` gap 4 popping in (`ty`, staggered d1–d4).
3. **Title block** (`fu d2`, centred, gap 6): H1 "Enter your code" 700 26px ls −0.02em; "Sent to +91 98470 10000" 14px `t.mute`.
4. **OTP boxes** (`fu d3`): 4-col grid gap 12, side padding 12. Box: height 68, radius 18, bg `t.surf`, **2px border `t.accText`**, digit 700 30px (pop-in `ty`, staggered d2..d5). Digits: **4 8 2 1**. Accessible group "One-time code".
5. **Mock chip** (`fu d4`, centred): padding 6 12, radius 999, bg `t.chip`, fg `t.accText`, 12px w700, icon `I.bolt` 13/2.2, text "Filled in for you · mock mode". (Dev/mock affordance — in production this represents SMS auto-fill; show only in mock builds.)
6. **Result area** (`fu d5`, bottom via margin-top auto, column gap 12) — one of:
   - **role = station (ok)**:
     - Identity row: padding 12 14, radius 16, bg `t.surf`, 1px `t.line`, gap 12: tile 36×36 r12 `t.chip`/`t.accText` with `I.shield` 18/1.9; text column: "Station Manager · Sneha Pillai" 14px bold, "GreenMile Fleet · 4 stations" 12px `t.mute`.
     - Primary button (56h r18) "Continue" with trailing `arrowRight` 18/2.2 → Stations.
   - **role = other (refused)** (role="alert"):
     - Card padding 14 radius 18 bg `t.badBg`, gap 12: tile 40×40 r12 bg `t.surf` fg `t.bad` `I.lock` 20/1.9; "This app is for Station Managers only" 15px bold; "This number belongs to a Service Engineer account." 13px `t.mute`.
     - Secondary button "Use another number" → Sign in.

### 3.3 03 Stations (home) — `Stations.dc.html`
Scroll body padding `54 20 120`, gap 16. Bottom nav, **Stations** active.

1. **Greeting header** (`fu`, row gap 12):
   - Avatar link 44×44 circle bg `t.acc`, "SP" 700 15px `#0A0C0F` → Account (aria "Your account").
   - Column (gap 2): "Good morning" 13px `t.mute`; "Sneha" 17px bold.
   - Bell button 44×44 r14 `t.surf` 1px `t.line`, `I.bell` 20/1.9 → Notifications (aria "Notifications, 3 unread"). Badge top −4 right −4: min-width 20, height 20, padding 0 5, radius 10, bg `t.acc`, 2px border `t.bg`, 11px w800 `#0A0C0F`, text **"3"**.
2. **Alert banner** (`fu d1`, link → Alerts): padding 12 14, radius 18, bg `t.badBg`, row gap 12. Tile 40×40 r13 bg `t.bad` fg `t.onBad` `I.alert` 20/2.2 with `pulse` (`--p: t.bad`). Text: "3 open alerts" 15px bold; "2 bay faults at Station1 · 1 station offline" 12px `t.mute`. Trailing `I.chevron` 18/2.2.
3. **Fleet KPIs** (`fu d2`): 4-col grid gap 8. KPI tile: padding 10 8, radius 18, `t.surf`, 1px `t.line`, column gap 6 left-aligned; icon tile 28×28 r9 (icon 15/2.2); value 700 20px/1; label 11px `t.mute`.
   | Value | Label | Icon | bg / fg |
   |---|---|---|---|
   | 31 | Ready | battery | chip / accText |
   | 13 | Charging | bolt | infoBg / info |
   | 2 | Faulted | alert | badBg / bad |
   | 214 | Swaps today | cycle | warnBg / warn |
4. **My stations** (`fu d3`, column gap 10):
   - Section label "My stations" + right "4 · GreenMile Fleet" 12px `t.mute`.
   - Station card (link → Station detail): padding 14, radius 22, `t.surf`, 1px `t.line`, column gap 12; **offline cards opacity 0.75**.
     - Row gap 12: status tile 44×44 r14 (tone of status) icon 22/1.9; column: name 16px bold, area 12px `t.mute`; status chip padding 4 9 radius 9, 11px w700, nowrap, same tone.
     - **Bay strip** (decorative): two groups (cabinet C1 left, C2 right; space-between, gap 10), each 8 mini vertical batteries gap 4. Code per char: `r` ready → colour/cap `t.hRing`, 100%; `c` charging → `t.info`, 55%, `chg` anim; `f` faulted → `t.bad`, 100%, `pulse`; `o` offline/unknown → `t.line2`, 60%; any other char (`e`) = empty → transparent fill, cap `t.line2`, 0%.
     - Online footer row gap 14, 12px `t.mute`: `I.battery` 14/2.2 in `t.accText` + **N** ready; `I.bolt` in `t.info` + **N** charging; `I.plug` + **N** chargers (numbers bold `t.text`).
     - Offline footer: `wifiOff` 15/2.2 + "No heartbeat · last seen 12 min ago" 12px w600 `t.mute`.
   - Data:
   | Name | Area | C1 code | C2 code | Status | Tone | Icon | Ready | Charging | Chargers |
   |---|---|---|---|---|---|---|---|---|---|
   | Station1 | MG Road · Ernakulam | rrrfrrcr | rcrrcfre | 2 faults | bad | alert | 9 | 4 | 2 |
   | Station2 | Kaloor Hub | rrrrcrrr | rcrrrrcc | Healthy | ok | check | 12 | 4 | 2 |
   | Station3 | Vyttila Hub | rceeceee | ceerecee | Low stock | warn | box | 2 | 5 | 1 |
   | Station5 | Aluva | oooooooo | oooooooo | Offline | mute | wifiOff | – | – | (2) offline |
5. **Quick actions** (`fu d4`, column gap 10): section label "Quick actions"; 2-col grid gap 10:
   - **New work order** (link → New work order): padding 14, radius 22, bg `t.acc`, fg `#0A0C0F`, column gap 12; tile 40×40 r13 bg `rgba(10,12,15,0.10)` `I.plus` 20/2.4; "New work order" 15px bold; "Report a fault, lock the bay" 12px opacity .75.
   - **Request packs** (link → Inventory): padding 14, radius 22, `t.surf`, 1px `t.line`; tile `t.infoBg`/`t.info` `I.box` 20/2; "Request packs" 15px bold; "From the Inventory Manager" 12px `t.mute`.
6. Bottom nav (Stations active).

(Unused mock var `req` in renderVals: 12-segment bar, 8 `t.hRing`, 1 `t.accText`, 3 `t.surf2` — not rendered; ignore.)

### 3.4 04 Station detail — `StationDetail.dc.html`
Scroll body padding `54 20 40`, gap 14. No bottom nav. Local state: `view` (bays|chargers|bookings|activity, default bays), `cab` (C1|C2, default C1), `af` activity filter (default All), `released` (bool), `ctl` (sheet open).

1. **Header** (`fu`): Back → Stations (aria "Back to stations"); column: H1 "Station1" 700 22px; status row gap 6, 12px `t.mute`: live dot 8×8 circle `t.hRing` with `pulse` + "Online · heartbeat 4 s ago · MG Road". Trailing button 44×44 r14 `t.surf` 1px `t.line`, icon `sliders` 20/1.9 (aria "Station controls") → opens **Station controls sheet**.
2. **KPI row** (`fu d1`): 4-col grid gap 8; same tile style as Stations but each is a link and border is per-KPI:
   | Value | Label | Icon | Tile bg / fg | Border | Link |
   |---|---|---|---|---|---|
   | 9 | Ready | battery | chip / accText | line | Station detail |
   | 4 | Charging | bolt | infoBg / info | line | Station detail |
   | 2 | Faulted | alert | badBg / bad | line | Alerts |
   | 86 | Swaps today | cycle | **acc / #0A0C0F** | **accLine** | Swaps today |
3. **View tabs** (`fu d2`): segmented control, 4 columns, segment height 48, column layout (icon 16/2 above label), gap 2, 11px w700. Tabs: **Bays** (`I.cabinet`), **Chargers** (`I.plug`), **Bookings** (`I.cal`), **Activity** (`I.history`).
4. **Bays view** (`fu d3`, column gap 12):
   - Row gap 8: cabinet toggles **C1**, **C2** — height 40, padding 0 14, radius 12, "strong" choice style (selected `t.acc` bg/border, `#0A0C0F`; else `t.surf`, `t.line`, `t.text`), icon `I.cabinet` 15/2, 13px w700. Right: "Tap a bay" 12px `t.mute`.
   - Cabinet frame: padding 12, radius **24 24 12 12**, bg `t.surf2`, 2-col grid gap 8, 8 bay tiles (Bay 1..8 in reading order).
   - **Bay tile** (link → Bay control): padding 10, radius 16, bg `t.surf`, border 1.5px (`t.bad` if Faulted, else `t.line`), faulted tiles `pulse` with `--p: t.bad`; row gap 10: medium battery glyph + column gap 3:
     - Row space-between baseline: "Bay N" 13px bold; SoC 13px bold — colour `t.warn` if SoC < 50 (non-empty) else `t.text`; Empty shows "—".
     - Temp line 11px w600: "NN °C" — colour `t.bad` if > 45 else `t.mute`; Empty → "No pack".
     - State chip: padding 2 7, radius 6, 10px w800.
     - State styles (chip bg, chip fg, battery colour): Ready → chip, accText, hRing; Charging → infoBg, info, info (fill `chg` animated); Reserved → warnBg, warn, warn; Faulted → badBg, bad, bad; Empty → surf2, mute, cap `t.line2`.
     - Aria: "Bay N, State, NN percent".
   - Bay data `[state, SoC%, temp °C]`:
     - **C1**: 1 Ready 98 31 · 2 Ready 100 30 · 3 Ready 96 32 · **4 Faulted 72 61** · 5 Reserved 97 31 · 6 Ready 94 30 · 7 Charging 64 36 · 8 Ready 99 31
     - **C2**: 1 Ready 95 30 · 2 Charging 41 37 · 3 Ready 100 29 · 4 Ready 93 31 · 5 Charging 78 35 · **6 Faulted 55 48** · 7 Ready 97 30 · 8 Empty 0 0
   - Legend row (wrap, gap 12, 11px `t.mute`): 8×8 r2 swatches — Ready `t.hRing`, Charging `t.info`, Reserved `t.warn`, Faulted `t.bad`, Empty `t.line2`.
5. **Chargers view** (column gap 10):
   - Charger card: padding 14, radius 22, `t.surf`, 1px `t.line`, column gap 12. Row: tile 44×44 r14 tone, `I.plug` 22/1.9; name 15px bold, connector 12px `t.mute`; state chip padding 4 9 radius 9 11px w700.
   - Live session (only when charging): row space-between 12px `t.mute` "KL-07-CD-4410 · 18 min" | bold `t.text` "64% · 7.2 kW"; progress bar height 8 radius 4 bg `t.surf2`, fill 64% `t.info` (`grow` + `chg`).
   - Data: **Charger 1** — "CCS2 · 30 kW" — Charging (infoBg/info) — live session. **Charger 2** — "Type 2 · 7 kW" — Available (chip/accText).
   - Secondary button with `I.alert` 18/1.9 "Report a charger fault" → New work order.
6. **Bookings view** (column gap 10): booking card padding 14 radius 22 `t.surf` 1px `t.line`, row gap 12; released card opacity 0.55.
   - Avatar 44 circle `t.surf2` initials 13px w700; column gap 3: rider line 14px bold; pack line 12px `t.mute`; timer row `I.clock` 13/2.2 + text 12px w700 coloured.
   - Expired & not released → trailing primary compact button "Release" (40h, padding 0 14, r12, 13px w700) → sets released. After release → trailing "Released" 12px w700 `t.mute`; card dims to 0.55.
   - Data:
     - RS — "Rahul Sharma · KL-07-AB-2231" — "C1 · Bay 5 · PK-221 · 97%" — "Held for 6 min more" (`t.accText`)
     - RP — "Rahul P · KL-39-F-0912" — "C2 · Bay 3 · PK-208 · 100%" — "Held for 12 min more" (`t.accText`)
     - MT — "Manu T · KL-07-C-7781" — "C1 · Bay 2 · PK-215 · 100%" — "Expired 9 min ago" (`t.bad`) — Release button
7. **Activity view** (column gap 12):
   - Filter pills (height 36, padding 0 12): **All**, **Swaps**, **Faults**, **Commands**.
   - Timeline card padding 14 radius 22 `t.surf` 1px `t.line`; rows with 32px icon circles (icon 15/2), title 14px bold, sub 12px `t.mute`, rail line `t.line`.
   - Data (kind · title · sub · icon · tone):
     - Swaps · "Swap completed · C1 Bay 3" · "10:42 · KL-07-AB-2231 · ₹65" · cycle · ok
     - Commands · "Door opened remotely · C2 Bay 8" · "10:31 · by you · acknowledged" · lock · info
     - Faults · "BMS_E12 cell over-temperature · C1 Bay 4" · "09:12 · WO-1042 raised" · temp · bad
     - Swaps · "Swap rejected · unpaid dues" · "09:05 · KL-39-F-0912" · x · warn
     - Faults · "Door lock won’t release · C2 Bay 6" · "08:40 · WO-1039" · lock · bad
8. **Station controls sheet** (bottom sheet, title "Station controls"): list of 4 option buttons; each height 60, padding 0 14, radius 16, 1px `t.line`, bg `t.bg`, 15px w700 `t.text`, row gap 12: tile 36×36 r12 tone with icon 18/1.9; column: label + 12px w500 `t.mute` subline. Disabled options opacity 0.5 and not tappable. Any enabled tap closes the sheet (mock — real app should send a station command via the same confirm/pending flow as bay commands).
   | Label | Subline | Icon | Tone | Enabled |
   |---|---|---|---|---|
   | Put into maintenance | Riders can’t swap here until you end it | wrench | warn | yes |
   | End maintenance | Station isn’t in maintenance | check | mute | **no** |
   | Take offline | Stops all swaps and commands | power | bad | yes |
   | Bring online | Station is already online | bolt | mute | **no** |
   (Enabled/disabled pairs depend on current station mode: online & not in maintenance.)

### 3.5 05 Bay control — `BayControl.dc.html`
Scroll body padding `54 20 40`, gap 14. Props: `step` (A1|A8|A10|A12, default A8), `bayState` (faulted|ready|reserved, default faulted), `offline`. Local state: `sheet` (null|confirm|pending|ok|fail), `cmd`, `returned`, `doorDone`.
Effective mode = `ready` if `returned` else `bayState`.

1. **Header** (`fu`): Back → Station detail (aria "Back to Station1"); H1 "C1 · Bay 4" 700 22px; sub "Station1 · MG Road" 12px `t.mute`; trailing **state chip** padding 6 10 radius 10 12px w700:
   - faulted → "Faulted" `t.badBg`/`t.bad`; ready → "Ready" `t.chip`/`t.accText`; reserved → "Reserved" `t.warnBg`/`t.warn`.
   - NOTE: the mock forgets to return `stateLabel/sBg/sFg/soc/temp/tempC/tempPos` from renderVals, but the source table `M` defines them: `ready:['Ready',chip,accText,98,'31 °C',31]`, `reserved:['Reserved',warnBg,warn,97,'31 °C',31]`, `faulted:['Faulted',badBg,bad,72,'61 °C',61]`. Use these.
2. **Offline banner** (only if `offline`; role alert): padding 12 14, radius 16, bg `t.surf2`, row gap 12: `wifiOff` 20/1.9; 13px lh 1.4 text "**Station is offline.** Controls are off until Station1 sends a heartbeat again."
3. **Pack hero** (`fu d1`): padding 18, radius 26, bg `t.hero`, 1px `t.hLine`, grid `96px | 1fr` gap 18, centred.
   - Left: large cell-stack battery (see 0.5). 5 cells; filled count = round(SoC/20) (72%→4, 98%→5, 97%→5); filled colour `t.bad` + `chg` blink when faulted, else `t.hRing`; unfilled `t.surf2`. Centre label = SoC "72%". Aria "Pack PK-127 at 72 percent charge".
   - Right column gap 12:
     - "PK-127 · Exicom" 16px bold / "812 cycles · 51.8 V" 12px `t.mute`.
     - Health: row "Health (SOH)" ↔ bold `t.text` "89%" (12px `t.mute`); bar height 6 radius 3 bg `t.surf2`, fill 89% `t.hRing` (`grow`).
     - Temperature: row (`I.temp` 13/2.2 + "Temperature") ↔ bold value "61 °C" (colour `t.bad` when > 45 — inferred from StationDetail rule; else `t.text`); gradient bar height 6 radius 3 `linear-gradient(90deg, t.hRing, t.warn, t.bad)` with marker 4×14 radius 2 `t.text` at top −4, positioned at `tempPos` (not defined in mock — map temperature linearly, e.g. 20 °C → 0 %, 70 °C → 100 %, so 61 °C ≈ 82 %, 31 °C ≈ 22 %).
4. **Fault card** (only when mode = faulted; `fu d2`): padding 14, radius 20, bg `t.badBg`, column gap 12.
   - Row: tile 44×44 r14 bg `t.surf` fg `t.bad` `I.temp` 22/1.9; "BMS_E12 · Cell over-temperature" 15px bold; sub (12px `t.mute`) per step:
     - A1: "Since 09:11 · not reported yet"
     - A12: "Fan replaced · checks passed"
     - otherwise (A8, A10): "Since 09:12 · bay locked out"
   - **Linked WO row** (steps ≠ A1; link): padding 10 12, radius 14, bg `t.surf`, row gap 10: avatar 32 circle `t.acc` "RN" 11px w800; "WO-1042 · Riya Nair" 13px bold; sub 12px `t.mute`; tag padding 3 8 radius 7 11px w700:
     - A8 (default): sub "Engineer on the way · ETA 6 min", tag "En route" infoBg/info, link → WorkOrderA8.
     - A10: sub "On site · repairing this bay", tag "Repairing" warnBg/warn, link → WorkOrderA9.
     - A12: sub "Closed 10:20 · confirmed by you", tag "Closed" chip/accText, link → WorkOrderA12.
   - **A1 only**: primary compact button (46h r14 14px) `I.wo` 17/2.2 "Report this fault" → New work order.
5. **Door request card** (step A10 and not yet done; role status; `fu d2`): padding 14, radius 20, bg `t.chip`, column gap 10. Row: avatar 34 `t.acc` "RN" 12px w800; "Riya asks · 09:33" 14px bold; "“Please open this bay’s door.”" 13px. Primary compact button (46h r14) `I.latch` 17/2.2 "Open the door for Riya" → opens confirm sheet with cmd = door.
6. **Closed/returned note** (step A12 or after return; role status): padding 12 14, radius 18, bg `t.chip`, row gap 12: tile 44×44 r14 bg `t.surf` fg `t.accText` `I.shield` 22/1.9;
   - before return: "WO-1042 closed by Vikram · 10:20" / "You confirmed the fix · return the bay to service below"
   - after return ack: "Bay 4 is back in service" / "Riders can swap here again · 10:24"
7. **Controls** (`fu d3`, column gap 10):
   - Header row: section label "Controls"; right: `I.pin` 13/2.2 + "You’re 40 m away" 12px w600 `t.accText`.
   - 2-col grid gap 8 of control buttons: min-height 92, padding 12, radius 18, 1px `t.line`, bg `t.surf`, column space-between gap 8 left-aligned; tile 36×36 r12 (icon 18/1.9); label 14px bold; sub 11px `t.mute`. **Disabled** (offline, a command pending, or blocked): tile becomes `t.surf2`/`t.mute`, whole button opacity 0.6, not tappable. Tap → confirm sheet for that command.
   - Command catalogue:
     | key | Label | Sub | Icon | Tone |
     |---|---|---|---|---|
     | lock | Lock out | Riders can’t use it | lock | warn |
     | hold | Hold | Keep for a rider | clock | info |
     | faulty | Faulty battery | Flag this pack | battery | bad |
     | pod | Pod maintenance | Service this pod | wrench | warn |
     | door | Open door | Within 200 m | latch | ok |
     | remote | Remote release door | Always available | up-arrow `M12 19V5M5 12l7-7 7 7` | info |
     | release | Release hold | Free it for anyone | x | warn |
     | back | Return to service | A12: "WO-1042 closed · ready"; else "Waiting for Vikram to close WO-1042" | check | ok |
   - Controls shown per mode (order):
     - ready: lock, hold, faulty, pod, door, remote
     - reserved: release, lock, hold, faulty, pod, door, remote
     - faulted: back, door, remote — `back` is disabled unless step = A12.
   - Implied rules: "Open door" requires the manager to be physically within 200 m (geofence; shown distance 40 m); "Remote release door" works from anywhere.
8. **Command sheets** (all bottom sheets):
   - **Confirm**: row gap 12: tile 48×48 r15 in the command's tone with its icon 24/1.9; title "<Label>?" 19px bold (e.g. "Open door?"); sub "Station1 · Cabinet C1 · Bay 4" 13px `t.mute`. Body 13px lh 1.45 `t.mute`: "The controller has 15 seconds to confirm. You can retry safely: it won’t run twice." Primary "Send command" → pending.
   - **Pending**: centred column gap 12: 104×104 ring (SVG viewBox 100, r 44, stroke 8; track `t.surf2`; progress `t.accText` round cap, dasharray 276.5, animated 15 s countdown, rotated −90°) with a spinning arc (`spinnerArc` 28/2.6 `t.accText`) in the centre; "<Label> · pending" 18px bold; "Waiting up to 15 s · ID CMD-7F3A21" 13px `t.mute`. Mock-only 2-col buttons (44h r14, 1px **dashed** `t.line2`, transparent, 12px w700 `t.mute`): "Mock: acknowledged" → ok; "Mock: failed" → fail. While pending, all control tiles are disabled.
   - **OK**: centred: 84 circle `t.acc` with `I.check` 40/2.6 `#0A0C0F`; "<Label> · done" 19px bold; "Acknowledged by the controller in 2.4 s" 13px `t.mute`; primary "Done" closes. Side effects on ack: cmd door → `doorDone` (hides Riya’s door card); cmd back → `returned` (mode becomes ready, fault card disappears, header chip "Ready", hero 98 %/31 °C, controls become the ready set, note changes to "Bay 4 is back in service").
   - **Fail**: row: tile 48 r15 `t.badBg`/`t.bad` `I.x` 24/2.4; "<Label> didn’t go through" 19px bold; "Controller didn’t respond in 15 s" 13px `t.mute`. Info strip padding 10 12 radius 12 `t.surf2` 12px `t.mute` with `I.shield` 15/1.9: "Retry reuses CMD-7F3A21, so it can’t run twice." Buttons grid `1fr 1.4fr` gap 10: secondary "Cancel" (close), primary `I.cycle` "Retry" → pending again (same command ID = idempotency key).

### 3.6 06 New work order (Report fault) — `ReportFault.dc.html`
Scroll body padding `54 20 130`, gap 16, sticky bottom action bar. Initial state: station Station1, kind bay, cab C1, bay 4, charger "Charger 2", type "Cell over-temp", prio High, photo false, notes false, done false.

1. **Header** (`fu`): Back → Stations; H1 "New work order"; sub "Report a fault · it locks straight away".
2. **Station picker** (`fu d1`): section label "Station"; horizontal scroll radiogroup (edge-bleed, trailing 12 spacer), gap 8. Tile: width 96, padding 10, radius 16, 1px border, column gap 6 left-aligned: `I.pin` 16/1.9 (selected `#0A0C0F`, else `t.accText`), name 13px bold, area 11px w600 (selected `rgba(10,12,15,0.7)`, else `t.mute`). Selected = strong style (`t.acc`). Disabled tiles opacity 0.5, not selectable.
   - Station1 "MG Road" · Station2 "Kaloor Hub" · Station3 "Vyttila Hub" · Station5 "Offline" (**disabled**).
3. **Asset tabs** (`fu d1`): segmented, 2 cols, segment height 46, row icon 18/1.9 + 14px w700: **Bay** (`I.cabinet`), **Charger** (`I.plug`). Switching resets the fault type to none.
4. **Bay picker** (kind = bay): card padding 12 radius 20 `t.surf` 1px `t.line` column gap 10.
   - Row gap 8: C1/C2 strong toggles (38h, padding 0 12, r12, icon `I.cabinet` 14/1.9, 13px w700); right "Pick the bay" 12px `t.mute`.
   - 4-col grid gap 6 of 8 bay radio buttons: height 54, radius 12, 1.5px border; selected bg `t.chip` border `t.accText`, else bg `t.bg` border transparent; content row gap 6: mini battery (cap `t.text` if level > 0 else `t.line2`; fill `t.hRing`) + number 13px bold. Levels for bays 1–8: **98, 100, 96, 72, 97, 94, 64, 0** (same for both cabinets in mock). Default selected: Bay 4.
5. **Charger picker** (kind = charger): 2-col grid gap 8 of buttons 56h r16, 1.5px border, soft style, `I.plug` 18/1.9 + 14px w700: "Charger 1", "Charger 2" (default Charger 2).
6. **What’s wrong?** (`fu d2`): section label; 3-col grid gap 8 radiogroup. Tile: min-height 92, padding 10 6, radius 18, 1.5px border, centred column gap 8: icon tile 38×38 r12 (icon 20/1.9), label 12px w700 lh 1.2. Selected: tile bg `t.acc`, border `t.acc`, icon tile bg `rgba(10,12,15,0.10)` fg `#0A0C0F`. Unselected: bg `t.surf`, border `t.line`, icon tile in tone.
   - Bay types: "Cell over-temp" (temp, bad) · "Door won’t open" (lock, warn) · "Comms loss" (signal, info) · "Pack not detected" (battery, info) · "Physical damage" (alert, bad) · "Other" (dots, mute)
   - Charger types: "No output" (power, bad) · "Connector damaged" (plug, warn) · "Payment error" (x, info) · "Other" (dots, mute)
7. **Priority** (`fu d3`): section label; 3-col grid gap 8; button 70h r16 1.5px border, soft style; column gap 4: row (`I.flag` 15/2.2 coloured + label 14px w700); row (`I.clock` 12/2 + "Due in <h>" 11px `t.mute`).
   - High → `t.bad`, "Due in 4 h" · Medium → `t.warn`, "Due in 8 h" · Low → `t.mute`, "Due in 24 h". Default High.
8. **Notes or photo** (`fu d4`): header section label "Notes or photo" + right "At least one" 12px `t.mute`. Grid `92px | 1fr` gap 10:
   - Photo button 92×92 r16, 1.5px **dashed** `t.line2`, bg `t.surf`, `I.camera` 26/1.9 `t.accText`; toggles a mock photo (thumbnail fills the square with pop-in: dark `#2A2F37` background, `#3A414C` cabinet, `#C9CED3` and `#FF7A6B` slots, `#C8F560` base). Aria "Add photo"/"Remove photo". Real app: camera/gallery picker.
   - Notes textarea height 92, padding 12, r16, 1px `t.line`, `t.surf`, 14px, no resize; placeholder "What did you see? e.g. door won’t latch, burning smell". Non-blank text counts as evidence.
9. **Sticky bottom bar**:
   - Valid (type chosen AND (photo OR notes)): primary `I.lock` 18/2.2 "Submit and lock bay" (or "Submit and lock charger") → success overlay.
   - Invalid: disabled button 54h (`t.surf2`/`t.mute`, 14px w700) text "Pick what’s wrong" (no type) or "Add a note or a photo" (no evidence).
10. **Success overlay** (full screen, bg `t.bg`, z top, centred column gap 20, padding 40 28, text centred; role dialog "Fault reported"):
    - 132 circle `radial-gradient(t.badBg, transparent)` containing a 88×88 r26 tile `t.bad`/`t.onBad` with `I.lock` 42/2.2 (`drop` animation).
    - H2 "<C1 · Bay 4> is locked" (charger: "Charger 2 is locked") 700 26px; paragraph 15px lh 1.5 `t.mute`: "Riders can’t use it. Vikram reviews your report, creates the work order and assigns an engineer."
    - Summary card (left-aligned) padding 14 r20 `t.surf` 1px `t.line` gap 12: tile 44 `t.infoBg`/`t.info` `I.wo` 22/1.9; "Issue sent to Vikram · Cell over-temp" 15px bold; "Station1 · Cabinet C1 · Bay 4 · he’ll review it and create the work order" 12px `t.mute`; chip "Sent" `t.badBg`/`t.bad` (padding 4 8 r8 11px w700).
    - Buttons column gap 10: primary `I.wo` "Track this issue" → Work order detail (A2); secondary "Back to stations" → Stations.

Key business rule: submitting **immediately locks the asset** (riders can't use it) and creates an **Issue** (not yet a WO) routed to the Station's **Service Manager** (Vikram). The Service Manager reviews, may ask questions, and creates the Work Order and assigns an engineer.

### 3.7 07 Alerts — `Alerts.dc.html`
Scroll body padding `54 20 120`, gap 16. Bottom nav, **Alerts** active. Local state `view` (alerts|wos, default alerts).

1. **Header** (`fu`, space-between): column: "4 stations · live" 13px `t.mute`; H1 "Alerts" 700 26px ls −0.02em. Right: compact primary link (44h, padding 0 14, r14, 14px w700) `I.plus` 16/2.4 "New work order" → New work order.
2. **View tabs** (`fu d1`): segmented 2 cols, segment height 50, row: icon 17/1.9 + label 14px w700 + count badge (min-width 22, height 22, padding 0 6, radius 11, 12px; bg `rgba(10,12,15,0.12)` when selected, else `t.surf2`).
   - "Open alerts" (`I.alert`) **3** · "Work orders" (`I.wo`) **4**.
3. **Open alerts list** (`fu d2`, gap 10). Alert card: padding 14, radius 22, `t.surf`, 1px `t.line`, column gap 12.
   - Top row gap 12: icon tile 52×52 r16 tone (icon 26/1.9; `pulse` on the critical one); column gap 4:
     - Row gap 6: **source chip** (padding 3 7, r7, bg `t.surf2`, 11px w700 `t.mute`, icon 11/2.4) + age 12px `t.mute`.
     - Title 600 16px.
     - `I.pin` 13/2 + location 12px `t.mute`.
   - If a WO exists: inner panel padding 12 r16 bg `t.bg` column gap 10: row (avatar 34 `t.acc` initials 11px w800; "<WO-id> raised · <engineer>" 13px bold; sub 12px `t.mute`; state chip padding 3 8 r7 11px w700 nowrap); 8-segment progress (gap 3, height 5, radius 3; first N filled `t.hRing`, or `t.bad` if Escalated; rest `t.surf2`). Then 2-col grid `1.5fr 1fr` gap 8: primary compact (44h r14 13px) `I.wo` 16/2.2 "Track work order"; secondary-like (`t.surf`, 1px `t.line`) `I.pin` 16/2 "View" → Station detail.
   - If no WO: same 2 buttons but first is "Raise work order" (`I.wo`) → New work order.
   - Data:
     1. "Cell over-temperature" — "Station1 · C1 · Bay 4 · 61 °C" — source "Controller" (`I.cpu`) — "3 min ago" — icon temp, badBg/bad, pulse — WO-1042, Riya Nair (RN), "On the way · ETA 6 min", "En route" (infoBg/info), 4/8 steps. Track → WorkOrderA8.
     2. "Station offline" — "Station5 · Aluva · no heartbeat 12 min" — source "Heartbeat" (wifiOff) — "12 min ago" — icon wifiOff, surf2/mute — no WO.
     3. "Door lock won’t release" — "Station1 · C2 · Bay 6" — "Controller" — "1 h ago" — icon lock, warnBg/warn — WO-1039, Anil Kumar (AK), "Escalated to the Super Admin", "Escalated" (badBg/bad), 5/8 steps in red. Track → BayControl (mock).
4. **Work orders list** (read only):
   - Caption row gap 6, 12px `t.mute`: `I.eye` 14/1.9 "Read only · your Service Manager runs these".
   - WO card padding 14 r22 `t.surf` 1px `t.line` column gap 12:
     - Row gap 12: tile 44×44 r14 in status tone with fault icon 22/1.9; column gap 4: row (status chip padding 3 7 r7 11px w700; ID 12px `t.mute`; right-aligned `I.flag` 13/2.2 + priority 12px w700 coloured High `t.bad` / Medium `t.warn` / Low `t.mute`); title 15px bold; location 12px `t.mute`.
     - 8-segment progress (as above).
     - Footer row space-between 12px `t.mute`: avatar 24 circle `t.surf2` initials 10px w800 `t.text` + assignee text; right "Step N of 8".
   - Status tones: New badBg/bad · Assigned infoBg/info · En route infoBg/info · Escalated badBg/bad · Resolved chip/accText · Closed surf2/mute.
   - Data:
     | ID | Title | Where | Status | Prio | Initials | Assignee text | Step | Icon |
     |---|---|---|---|---|---|---|---|---|
     | WO-1042 | Cell over-temperature | Station1 · C1 · Bay 4 | En route | High | RN | Riya Nair · ETA 6 min | 4 | temp |
     | WO-1039 | Door lock won’t release | Station1 · C2 · Bay 6 | Escalated | Medium | AK | Anil Kumar | 5 | lock |
     | WO-1037 | Charger no output | Station3 · Charger 1 | Resolved | Low | JM | Joseph Mathew · fixed | 7 | plug |
     | WO-1031 | Fan failure | Station1 · C2 | Closed | Medium | AK | Anil Kumar · yesterday | 8 | fan |
   - Cards are not tappable in the mock (read-only); recommended: open Work order detail.
5. Bottom nav (Alerts active).

### 3.8 08 Swaps today — `Swaps.dc.html`
Scroll body padding `54 20 40`, gap 14. No bottom nav. Local state filter `f` (default All).
1. **Header** (`fu`): Back → Station detail (aria "Back to Station1"); H1 "Swaps today"; sub "Station1 · Mon 30 Nov".
2. **Summary hero** (`fu d1`): padding 16 r24 bg `t.hero` 1px `t.hLine` column gap 14.
   - 2-col grid gap 10: (tile 44 r14 `t.chip`/`t.accText` `I.cycle` 22/1.9; "86" 700 26px/1; "swaps" 12px `t.mute`) and (tile `t.warnBg`/`t.warn` `rupee`; "₹5,590"; "revenue").
   - Row space-between 12px `t.mute`: "92 attempts" | "93% completed".
   - Stacked bar height 10 gap 3: segments flex 86 `t.hRing` (`grow`), flex 4 `t.warn` (min-w 10), flex 2 `t.bad` (min-w 8), radius 5. Aria "86 completed, 4 rejected, 2 interrupted".
   - Legend gap 14 12px `t.mute`: swatch + bold `t.text` number: "86 completed", "4 rejected", "2 interrupted".
3. **Filter pills** (`fu d3`, height 38, padding 0 13, gap 6 with 8×8 r2 colour dot): All (`t.mute` dot), Completed (`t.hRing`), Rejected (`t.warn`), Interrupted (`t.bad`).
4. **Swap rows** (gap 10): card padding 12 14 r20 `t.surf` 1px `t.line` column gap 10.
   - Row gap 10: avatar 36 `t.surf2` initials 12px w800; column: rider 14px bold; "<vehicle> · <time>" 12px `t.mute`; status chip padding 3 8 r8 11px w700 (Completed chip/accText, Rejected warnBg/warn, Interrupted badBg/bad).
   - Pack exchange strip: padding 8 10 r14 bg `t.bg` row gap 10: [IN horizontal battery + column (SoC 12px bold, pack ID 10px `t.mute`)] — [dashed connector line (repeating `t.line2` 4px dash/4px gap, height 2) + `arrowRight` 14/2.2 `t.mute`] — [OUT battery + SoC/ID] — amount 13px bold (`t.text` "₹65" when completed; `t.mute` "₹0" otherwise).
   - Battery fill colour by level: < 20 `t.bad`, < 50 `t.warn`, else `t.hRing`. Body border `t.text`; OUT missing → border `t.line2`, SoC "—", ID "not issued", width 0.
   - Reason line (when present): `I.alert` 13/2.2 + text 12px w600 in status fg colour.
   - Data:
     | Ini | Rider | Vehicle | Time | Status | In SoC / ID | Out SoC / ID | Reason |
     |---|---|---|---|---|---|---|---|
     | RS | Rahul Sharma | KL-07-AB-2231 | 10:42 | Completed | 12% PK-311 | 98% PK-127 | – |
     | AJ | Ajay J | KL-07-CD-4410 | 10:31 | Completed | 18% PK-140 | 100% PK-221 | – |
     | RP | Rahul P | KL-39-F-0912 | 10:18 | Rejected | 9% PK-097 | — not issued | Rider has unpaid dues |
     | NV | Nisha V | KL-07-BB-1180 | 10:05 | Completed | 23% PK-262 | 97% PK-208 | – |
     | FA | Faisal A | KL-41-E-5530 | 09:51 | Interrupted | 15% PK-188 | — not issued | Door not closed within 60 s |
   - Swap price = ₹65 (86 × 65 = 5,590).
   - (Unused mock var `swapSteps`: "Step 1 Verify rider", "Step 2 Bay opens", "Step 3 Pack in", "Step 4 Pack out", "Step 5 Billed" — the swap lifecycle stages; not rendered.)

### 3.9 09 Inventory — `Inventory.dc.html`
Scroll body padding `54 20 120`, gap 16. Bottom nav, **Inventory** active. Local state: `sheet` (null|req|recv), `station` (default Station3), `qty` (default 9), `sent` (false), `got` ([true,true,false,false]).

1. **Header** (`fu`, space-between): "Packs across your stations" 13px `t.mute`; H1 "Inventory" 700 26px ls −0.02em. Right: compact primary button (44h, padding 0 14, r14) `I.plus` 16/2.4 "Request packs" → opens Request sheet (keeps current station/qty).
2. **Sent banner** (after sending; role status): padding 12 14 r18 bg `t.chip` row gap 12: 36 circle `t.acc` `I.check` 18/2.6; "Request sent to the Inventory Manager" 14px bold; "REQ-231 · <qty> packs for <station> · you’ll get an update at each step" 12px `t.mute`.
3. **Stock at your stations** (`fu d1`): section label; station cards: padding 14 r22 `t.surf`, **1.5px border** (`t.warn` when low stock, else `t.line`), column gap 10.
   - Row gap 10: tile 36 r12 tone `I.pin` 18/1.9; name 15px bold (flex); tag chip padding 3 8 r8 11px w700 tone.
   - Stacked bar height 12 gap 3 radius 4: segments flex = count for Ready `t.hRing`, Charging `t.info`, Empty `t.line2`, Fault `t.bad` (zero-count categories omitted).
   - Legend gap 12 12px `t.mute`: 8×8 r2 swatch + bold count + label.
   - Low stock only: primary compact button (46h r14 14px) `I.box` 17/2.2 "Request packs for <short>" → opens Request sheet preset to that station with qty = its empty bays.
   - Data:
     | Short | Display name | Ready | Charging | Empty | Fault | Tag | Tone | Low |
     |---|---|---|---|---|---|---|---|---|
     | Station3 | Station3 · Vyttila Hub | 2 | 5 | 9 | 0 | Low stock · 2 ready | warn | yes |
     | Station1 | Station1 · MG Road | 9 | 4 | 1 | 2 | Healthy | ok | no |
     | Station2 | Station2 · Kaloor Hub | 12 | 4 | 0 | 0 | Healthy | ok | no |
     | Station5 | Station5 · Aluva | 10 | 0 | 6 | 0 | Offline · last known | mute | no |
   - Empty bays map: Station3 9, Station1 1, Station2 1 (sic; stock shows 0), Station5 6.
4. **My requests** (`fu d2`): header section label "My requests" + right "Tracked live" 12px `t.mute`. Request card padding 14 r22 `t.surf` 1px `t.line` column gap 12:
   - Row gap 12: tile 44 r14 tone (icon 22/1.9); "<ID> · <n> packs" 15px bold; "For <station> · sent <when>" 12px `t.mute`; state chip padding 3 8 r8 11px w700 nowrap.
   - **Vertical stepper** panel padding 10 12 r14 bg `t.bg`: 4 steps **Requested** (`I.flag`) → **Approved** (`I.check`) → **On the way** (`I.truck`) → **Received** (`I.box`). Node: 22 circle, 2px border, icon 11/3 `#0A0C0F`. Done (i < current): bg/border `t.hRing`, check icon. Current: bg `t.acc`, border `t.accText`, step icon, `pulse` (unless final). Future: bg `t.surf`, border `t.line2`, no icon, label `t.mute`. Connector 2px: `t.hRing` if passed else `t.line2`, last transparent. Label 13px bold; who/when 11px `t.mute` ("Waiting" when unknown).
   - "Confirm received" primary (46h) `I.scan` 17/2.2 — only when current = On the way → opens Receive sheet.
   - Data:
     - (after send) **REQ-231** · <qty> packs · For <station> · sent "just now" · state Requested · warnBg/warn · `I.flag` · steps: "You · just now · waiting for the Inventory Manager", then Waiting…
     - **TR-218** · 4 packs · For Station3 · sent yesterday · **On the way** · infoBg/info · `I.truck` · "You · Mon 4:10 PM" / "Inventory Manager · Mon 5:02 PM" / "Van KL-07-T-118 · ETA today 11:30" / Waiting · has Confirm received.
     - **TR-214** · 6 packs · For Station1 · sent 26 Nov · **Received** · chip/accText · `I.check` · "You · 26 Nov" / "Inventory Manager · 26 Nov" / "Delivered 27 Nov 9:40 AM" / "You confirmed 6 of 6 · 27 Nov".
   - ID prefixes: `REQ-` = a pack request awaiting the Inventory Manager; `TR-` = an approved transfer (shipment) — a request becomes a transfer when approved.
5. **Request packs sheet**: header row gap 12: tile 44 r14 `t.chip`/`t.accText` `I.box` 22/1.9; "Request packs" 19px bold; "Goes to the Inventory Manager" 13px `t.mute`.
   - Station radiogroup 2-col grid gap 8: 52h, padding 0 12, r14, 1.5px border, soft style (selected `t.chip` + `t.accText` border; else `t.bg` + `t.line`), row gap 8: `I.pin` 16/1.9 `t.accText`; name 13px bold; "<n> empty bays" 11px `t.mute`. Order: Station3 (9), Station1 (1), Station2 (1), Station5 (6). Selecting a station sets qty = its empty bays.
   - Stepper panel padding 8 r18 bg `t.bg` space-between: "−" and "+" buttons 50×50 r14 `t.surf` 24px w600; centre "<qty>" 700 32px/1 + "packs · fills the empty bays" 12px `t.mute`. Range **1…16**.
   - Primary `arrowRight` "Send to Inventory Manager" → closes, sets sent (banner + REQ-231 card at top).
6. **Confirm received sheet** (TR-218): header row space-between: "TR-218 · tick each pack" 19px bold; "<got> of 4" 13px w700 `t.accText`.
   - 4 checkbox rows 54h, padding 0 12, r14, 1.5px border (`t.accText` checked else `t.line`), bg `t.bg`, 15px w700, gap 12: box 26 r8 (checked `t.acc` fill + `I.check` 14/3; else transparent with 1.5px `t.line2`); pack ID; right SoC 12px w600 `t.mute`.
   - Packs: PK-301 98% (✓), PK-302 97% (✓), PK-305 99%, PK-309 96%. Initially 2 of 4.
   - Buttons 2-col: secondary `I.alert` "Report missing"; primary `I.scan` "Scan next" (both close in mock; real: scan QR/barcode of next pack, mark ticked; report missing raises a discrepancy to Inventory Manager).

### 3.10–3.11 (numbers 10, 11 not used)

### 3.12 12 Account — `Account.dc.html`
Scroll body padding `54 20 120`, gap 16. Bottom nav, **Account** active. Prop `connection` live|reconnecting. Local state: prefs `faults:true, offline:true, stock:true, transfers:false`, `read:false`.
1. H1 "Account" (`fu`) 700 26px ls −0.02em.
2. **Profile hero** (`fu d1`): padding 18 r26 `t.hero` 1px `t.hLine` column gap 14.
   - Row gap 14: avatar 60 circle `t.acc` "SP" 700 20px `#0A0C0F`; column gap 3: "Sneha Pillai" 19px bold; "Station Manager · +91 98470 10000" 13px `t.hMute`; tag (padding 3 8 r7 `t.hTint` 11px w700, `I.users` 12/2.2) "GreenMile Fleet · Franchise".
   - Horizontal pills (gap 6, scroll): padding 6 10 r999 `t.hTint` 12px w700 with 8px status dot: Station1 (`t.bad`), Station2 (`t.hRing`), Station3 (`t.warn`), Station5 (`t.mute`).
3. **Service Manager card** (`fu d2`): padding 14 r22 `t.surf` 1px `t.line` row gap 12: avatar 46 `t.surf2` "VK" 14px w800; "Your Service Manager" 12px `t.mute` / "Vikram · Kochi region" 15px bold; primary compact (46h, padding 0 16, r14) `I.phone` 17/2.2 "Call" → `tel:+919847020001`.
4. **Connection status** (`fu d3`): padding 12 14 r18 row gap 12:
   - live: bg `t.chip`; dot 10 `t.hRing` `pulse`; "Live · connected" 14px bold; "Bays, alerts and notifications update as they happen" 12px `t.mute`; trailing `I.signal` 18/1.9 `t.mute`.
   - reconnecting: bg `t.warnBg`; dot `t.warn` `chg` blink; "Reconnecting…"; "Checking every 15 s · last updated 10:42"; trailing `I.cycle`.
5. **Notify me about** (`fu d4`): section label; card (padding 4 14, r22, `t.surf`, 1px `t.line`) with rows padding 10 0, bottom border `t.line` (last none), gap 12: tile 34 r11 tone icon 17/1.9; label 14px w600; **switch** 50×30, padding 3, radius 15, track `t.accText` when on else `t.line2`, white 24px knob with shadow `0 1px 3px rgba(10,12,15,0.25)`, knob right when on.
   - "Bay and charger faults" (alert, bad) ON · "Station offline" (signal, mute) ON · "Low stock" (box, warn) ON · "Transfers arriving" (truck, info) OFF.
6. **Notifications · N unread** (`fu d5`): header section label "Notifications · 3 unread" + right text button "Mark all read" 12px w700 `t.mute`. Card (no padding, clip) of link rows padding 12 14, bottom border `t.line`, gap 12: tile 36 r12 tone icon 17/1.9; title 14px (w700 unread / w500 read); sub 12px `t.mute`; 8px dot (`t.accText` unread, transparent read).
   | Title | Sub | Icon/tone | Link | Unread |
   |---|---|---|---|---|
   | Cell over-temperature at Station1 · C1 Bay 4 | 3 min ago · WO-1042 raised | temp/bad | Bay control | yes |
   | Station5 went offline | 12 min ago | signal/mute | Station detail | yes |
   | TR-218 is on its way to Station3 | 40 min ago · 4 packs | truck/info | Inventory | yes |
   | WO-1037 resolved at Station3 | Yesterday | check/ok | Alerts | no |
7. **Sign out** (`fu d5`): centred link 220×64 r18 `t.surf` 1px `t.line`, text `t.bad` 15px w700, `I.logout` 18/1.9 "Sign out" → Sign in.

### 3.13 13 Work order detail — `WorkOrderDetail.dc.html`
Step-driven; full per-step table in §4.2. Scroll body padding `54 20 130`, gap 14, sticky bottom action bar.
1. **Header** (`fu`): Back → Alerts (aria "Back to alerts"); column: ID line 12px w700 `t.mute` (`idLabel`); H1 "Cell over-temperature" 700 21px. Trailing status chip padding 6 10 r10 12px w700 nowrap, tone per step.
2. **Status hero** (`fu d1`): padding 16 r24 `t.hero` 1px `t.hLine` column gap 14.
   - Row gap 12: tile 48 r16 tone (icon 24/1.9; `pulse` with `--p` = fg when action is needed: steps A3 and A10); column: headline 18px bold; subline 13px `t.hMute`.
   - **9-segment progress**: grid 9 cols gap 3, height 6 radius 3. Segment i: i < mi → `t.hRing`; i = mi → `t.hAcc`; else `t.hTint`. Reopened: 0–6 `t.hRing`, 7 `t.bad`, 8 `t.hTint`. Aria "Step <mi+1> of 9".
   - Labels row space-between 11px w600 `t.hMute`: "Reported" … "Confirmed".
3. **Bay row** (`fu d1`, link → Bay control): padding 12 14 r18 `t.surf` 1px `t.line` row gap 12: tile 44 r14 (`t.badBg`/`t.bad`, or `t.chip`/`t.accText` at A13) `I.cabinet` 22/1.9; "Station1 · C1 · Bay 4" 15px bold; "PK-127 · <bayState>" 12px `t.mute`; trailing `I.chevron` 18/2.2.
4. **Question banner** (A3 only; role status): padding 14 r20 bg `t.warnBg` column gap 10: avatar 34 `t.surf` "VK" 12px w800; "Vikram asks · 09:14" 14px bold; "“Is the cabinet fan running?”" 13px. Primary compact (44h r14 14px) `I.msg` 16/2.2 "Reply to Vikram" → Messages.
5. **Door request banner** (A10 only): padding 14 r20 bg `t.chip`: avatar 34 `t.acc` "RN"; "Riya asks · 09:33"; "“Please open the C1 · Bay 4 door.”"; primary `I.latch` "Open the door" → BayControlA10.
6. **Engineer card** (A6 onward; `fu d2`): padding 14 r20 `t.surf` 1px `t.line` column gap 12. Row gap 12: avatar 44 `t.acc` "RN" 14px w800; "Riya Nair · Engineer" 15px bold; sub 12px `t.mute`; tag padding 4 8 r8 11px w700 nowrap tone. 2-col grid gap 8 of buttons 42h r12 bg `t.surf2` 13px w700 icon 15/1.9: `I.phone` "Call" (`tel:+919847020002`), `I.msg` "Message" → Messages.
7. **Reopened banner** (after "Not fixed"; role status): padding 14 r20 `t.badBg` row gap 12: tile 44 r14 `t.surf`/`t.bad` `I.cycle` 22/1.9; "Reported as not fixed" 15px bold; "“<reason>” · sent back to Vikram · bay stays locked" 12px `t.mute`.
8. **Timeline** (`fu d3`): header row: section label "Timeline"; link (32h, 12px w700 `t.accText`, `I.msg` 14/2.2) "Messages · <n>" → Messages. Card padding 14 r20 `t.surf` 1px `t.line`; rows (30px circles, icon 14/2.2, title 13px bold, sub 12px `t.mute`) **newest first**; last row has no rail line. Events are the master list in §4.2 truncated to the current step.
9. **Sticky bottom bar** (one of):
   - A12 (not reopened): grid `1fr 1.4fr` gap 10: secondary button with **`t.bad` text** `I.x` 17/2.2 "Not fixed" → Not-fixed sheet; primary `I.check` 18/2.4 "Confirm resolution" → state becomes A13.
   - A13: primary link `I.cycle` "Return Bay 4 to service" → BayControlA12.
   - Else: secondary link with icon 17/1.9 per step (§4.2); reopened → "Back to alerts" (`I.bell`) → Alerts.
10. **Not fixed sheet**: header row gap 12: tile 44 r14 `t.badBg`/`t.bad` `I.cycle`; "Bay 4 still has a problem?" 19px bold; "Vikram reopens WO-1042 and the bay stays locked." 13px `t.mute`. Radiogroup column gap 8: rows 50h padding 0 14 r14 1.5px border (selected `t.bad` border + `t.badBg` bg; else `t.line` + `t.bg`), gap 10, 14px w600, icon 17/1.9: "Still overheating" (temp, default), "Door won’t close" (lock), "Something else" (dots). Button 54h r16 bg **`t.bad`** text `t.onBad` "Send to Vikram" → closes, sets reopened with reason.

### 3.14 14 Messages (thread) — `Thread.dc.html`
Not scroll-root: column with fixed header, scrolling message list, fixed composer.
1. **Header**: padding 54 20 12, bottom border `t.line`, bg `t.bg`, row gap 12: Back → Work order detail (aria "Back to the work order"); column: "WO-1042 · Station1 C1 B4" 16px bold; "Vikram · Riya · you" 12px `t.mute`; overlapping avatars (30 circles, 2px `t.bg` border, 10px w800): "VK" (`t.surf2`) and "RN" (`t.acc`, margin-left −8).
2. **Message list**: flex 1, scroll, padding 16 20, column gap 12. Three message kinds:
   - **System pill**: centred, padding 5 10 r999 `t.surf2`, 11px w700 `t.mute`, icon 12/2.4, text "<text> · <time>".
   - **Them** (left, max-width 86%): row gap 8 aligned bottom: avatar 28 (VK `t.surf2`/`t.text`; RN `t.acc`/`#0A0C0F`) 10px w800; column gap 4: "<Name> · <time>" 11px w700 `t.mute`; bubble padding 10 12, radius **16 16 16 4**, `t.surf`, 1px `t.line`, 14px lh 1.4; optional photo 160×106 r12 (mock SVG: dark bg `#2A2F37`, `#3A414C` panel, fan circle/cross `#C9CED3`, red bar `#FF7A6B`).
   - **Me** (right, max-width 80%): bubble padding 10 12, radius **16 16 4 16**, bg `t.acc`, `#0A0C0F`, 14px; optional photo; receipt row 11px `t.mute`: time + `doubleTick` 14/2.2 + "Read" (tick colour `t.info`) or "Delivered" (tick `t.mute`).
3. **Composer**: padding 10 14 28, top border `t.line`, bg `t.bar`, column gap 8.
   - Attachment indicator (when attached): `I.camera` 14/1.9 + "Photo attached · bay-4-fan.jpg" 12px w600 `t.accText`.
   - Row gap 8: attach button 46×46 r14 `t.surf` 1px `t.line`, `I.camera` 20/1.9 (colour `t.accText` when attached else `t.mute`) toggles attachment; text input 46h r14 padding 0 14 `t.surf` 1px `t.line` 15px placeholder "Write a message"; send button 46×46 r14 `t.acc` `arrowRight` 20/2.4. Send does nothing if draft empty and no photo; otherwise appends "me" message (text or "Photo" if blank) and clears.
4. **Content by step**:
   - **A3** (default; also the ThreadA4 board): messages = [System 09:12 "Issue reported by you · bay locked" (`I.lock`), Vikram 09:14 "Is the cabinet fan running?"]. Composer pre-filled draft **"Fan is silent. Photo attached."** with photo attached. On send: Me 09:16 "Fan is silent. Photo attached." + photo, "Read"; then System 09:18 "Vikram created WO-1042" (`I.wo`).
   - **A13** (full conversation):
     1. System 09:12 "Issue reported by you · bay locked" (lock)
     2. Vikram 09:14 "Is the cabinet fan running?"
     3. Me 09:16 "Fan is silent. Photo attached." + photo · Read
     4. System 09:18 "WO-1042 created · High" (wo)
     5. System 09:20 "Assigned to Riya Nair" (user)
     6. Riya 09:21 "Accepted. Leaving Kaloor depot now."
     7. Riya 09:33 "At Bay 4 — please open the door."
     8. Me 09:34 "Opened." · Read
     9. System 09:34 "Door opened · acknowledged" (latch)
     10. Riya 10:05 "Fan replaced, 10-min charge test passed." + photo
     11. System 10:20 "Closed by Vikram after 4 safety checks" (shield)
     12. Vikram 10:20 "Please confirm Bay 4 is working."

### 3.15 15 Notifications — `Notifications.dc.html`
Scroll body padding `54 20 40`, gap 14. No bottom nav. State: filter `f` (all|wo|alert|inv), `read`.
1. **Header** (`fu`): Back → Stations; H1 "Notifications"; sub "<unread> unread · today" (2, or 0 after mark-all). Trailing button 40h padding 0 12 r12 `t.surf` 1px `t.line` 12px w700 "Mark all read".
2. **Filter pills** (`fu d1`, height 38, padding 0 13): All, Work orders, Alerts, Inventory.
3. **List card** (`fu d2`): r22 `t.surf` 1px `t.line` clip. Row (link) padding 13 14, bottom border `t.line`, gap 12: tile 40 r13 tone icon 19/1.9; title 14px (w800 unread, w600 read); sub 12px `t.mute`; right column (gap 6, end-aligned): time 11px `t.mute` + 8px dot (`t.accText` unread else transparent).
   - Empty state (e.g. Inventory filter — no inventory items in mock): padding 32 16, centred `I.bell` 26/1.9 + "Nothing here yet" 14px, `t.mute`.
   - Data (kind · title · sub · time · icon · tone · link · unread):
     | Kind | Title | Sub | Time | Icon | Tone | Link | Unread |
     |---|---|---|---|---|---|---|---|
     | wo | WO-1042 closed · please confirm | Vikram · Station1 C1 B4 | 10:20 | shield | ok | WorkOrderA12 | yes |
     | wo | Riya resolved WO-1042 | Fan replaced · waiting for Vikram | 10:05 | check | ok | WorkOrderA11 | yes |
     | wo | Riya is at Station1 | She may ask you to open a door | 09:31 | pin | info | WorkOrderA9 | no |
     | wo | Riya is on the way · ETA 6 min | WO-1042 | 09:23 | nav | info | WorkOrderA8 | no |
     | wo | WO-1042 created | High · due 13:18 | 09:18 | wo | info | WorkOrderA5 | no |
     | wo | Vikram asked a question | “Is the cabinet fan running?” | 09:14 | msg | warn | Thread | no |
     | wo | Issue sent to Vikram | Station1 · C1 · Bay 4 · bay locked | 09:12 | wo | info | WorkOrderA2 | no |
     | alert | Cell over-temperature at Station1 | C1 · Bay 4 · 61 °C · not reported yet | 09:11 | temp | bad | BayControlA1 | no |
     | alert | WO-1039 is overdue | Door lock · Station1 C2 B6 | 08:00 | clock | bad | Alerts | no |
     | alert | Station5 went offline | No heartbeat since 07:18 | 07:18 | signal | mute | Stations | no |
   - In the real app each WO notification deep-links to Work order detail for WO-1042 (the A-numbered board just indicates which state it opens in).
   - Inconsistency to resolve: the Stations bell badge shows "3" while this screen shows "2 unread" and Account shows "3 unread" (different item sets). Use a single unread count from the backend.

---

## 4. Workflow A — "Station Manager (Sneha)" story

### 4.1 Full story timeline (Mon 30 Nov, Station1 · MG Road, Cabinet C1 · Bay 4, pack PK-127 Exicom)
| Step | Time | Actor (device) | What happens | Sneha's screen |
|---|---|---|---|---|
| A1 | 09:11 | Controller | BMS raises **BMS_E12 Cell over-temperature**, 61 °C on PK-127. Notification "Cell over-temperature at Station1". | BayControl A1: fault card "Since 09:11 · not reported yet" + "Report this fault" |
| A2 | 09:12 | Sneha | Files New work order: Station1 · Bay · C1 · Bay 4 · "Cell over-temp" · High · photo attached. **Bay locks immediately.** Issue sent to Vikram (Service Manager). | ReportFault → success overlay; WorkOrderDetail A2 "Issue sent" |
| A3 | 09:14 | Vikram (Service app) | Reviews the issue, asks: "Is the cabinet fan running?" | WorkOrderDetail A3 "Question from Vikram · Needs reply" |
| A4 | 09:16 | Sneha | Replies "Fan is silent. Photo attached." with photo (bay-4-fan.jpg). | Thread (step A3 base, send) |
| A5 | 09:18 | Vikram | Creates **WO-1042**, priority High, due 13:18 (4 h). | WorkOrderDetail A5 "WO-1042 created · New" |
| A6 | 09:20 | Vikram | Assigns to **Riya Nair** (engineer). | WorkOrderDetail A6 "Assigned" |
| A7 | 09:21 | Riya (Service app) | Accepts: "Accepted. Leaving Kaloor depot now." | A7 "Accepted" |
| A8 | 09:23 | Riya | En route, ETA 6 min, 1.2 km away. | A8 "En route"; BayControl A8 |
| A9 | 09:31 | Riya | Arrives at Station1. | A9 "On site" |
| A10 | 09:33–09:34 | Riya → Sneha | Riya asks "please open the door"; Sneha sends **Open door** command; controller acknowledges; Sneha messages "Opened." | A10 "Repairing" banner; BayControl A10 door card |
| A11 | 10:05 | Riya | Resolves: fan replaced (Fan 92 mm ×1), 3 photos, 10-min charge test passed. Fixed in 32 min. | A11 "Resolved" |
| A12 | 10:20 | Vikram | Runs **4 safety checks** and **closes** WO-1042; asks Sneha to confirm Bay 4 works. | A12 "Closed by Vikram" + Confirm / Not fixed |
| A13 | 10:24 | Sneha | Confirms the fix, then returns Bay 4 to service (command "Return to service" → ack) — riders can swap again. | WorkOrderDetail A13 → BayControl A12 → "Bay 4 is back in service · 10:24" |
| Alt | 10:24 | Sneha | "Not fixed" with reason (Still overheating / Door won’t close / Something else) → WO **Reopened**, sent back to Vikram, bay stays locked. | WorkOrderDetail reopened state |

### 4.2 WorkOrderDetail per step
Index helpers: `at` = position in `[A2..A13]` (A2=0 … A13=11). `mi` (progress index, 9 segments) = A2 0, A3 1, A4 1, A5 2, A6 3, A7 3, A8 4, A9 5, A10 5, A11 6, A12 7, A13 8.

| Step | ID line | Chip (tone) | Hero icon | Headline | Subline | Pulse | Banners | Engineer card (sub · tag · tone) | Msgs | Bay row sub | Bottom bar |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A2 | Issue · Station1 · sent 09:12 | Sent (info) | wo | Issue sent | Waiting for Vikram to review · 09:12 | – | – | hidden | 0 | locked for riders | "Back to alerts" (bell) → Alerts |
| A3 | Issue · Station1 · sent 09:12 | Needs reply (warn) | msg | Question from Vikram | Reply so he can create the work order | yes | Vikram question + "Reply to Vikram" | hidden | 2 | locked for riders | "Back to alerts" → Alerts |
| A4 | Issue · Station1 · sent 09:12 | Reviewing (info) | msg | Reply sent | Vikram is creating the work order | – | – | hidden | 2 | locked for riders | "Open messages" (msg) → Thread |
| A5 | WO-1042 · Station1 · High | New (info) | wo | WO-1042 created | High · due 13:18 · finding an engineer | – | – | hidden | 4 | locked for riders | "Open messages" → Thread |
| A6 | WO-1042 · Station1 · High | Assigned (info) | user | Riya Nair assigned | Waiting for her to accept | – | – | Assigned 09:20 · not accepted yet · Assigned · info | 4 | locked for riders | "Message Riya" (msg) → Thread |
| A7 | 〃 | Accepted (info) | check | Riya accepted | 09:21 · getting ready to travel | – | – | Accepted 09:21 · Accepted · info | 4 | locked for riders | "Message Riya" → Thread |
| A8 | 〃 | En route (info) | nav | Riya is on the way | ETA 6 min · 1.2 km from Station1 | – | – | 1.2 km away · ETA 6 min · En route · info | 4 | locked for riders | "View the bay" (cabinet) → BayControl |
| A9 | 〃 | On site (info) | pin | Riya is at Station1 | Arrived 09:31 | – | – | At Station1 since 09:31 · On site · info | 4 | locked for riders | "View the bay" → BayControl |
| A10 | 〃 | Repairing (warn) | wrench | Riya is repairing | She needs the bay door open | yes | Riya door request + "Open the door" | Working on Bay 4 · Repairing · warn | 4 | locked for riders | "Open the door" (latch) → BayControlA10 |
| A11 | 〃 | Resolved (ok) | check | Resolved by Riya | Fan replaced · Vikram is checking it | – | – | Fixed in 32 min · Resolved · ok | 4 | locked for riders | "Open messages" → Thread |
| A12 | 〃 | Closed (ok) | shield | Closed by Vikram | Please confirm Bay 4 works | – | – | Fixed in 32 min · Done · ok | 4 | closed · still locked until you confirm | **Not fixed** + **Confirm resolution** |
| A13 | 〃 | Confirmed (ok) | check | Resolution confirmed | Return Bay 4 to service when ready | – | – | Fixed in 32 min · Done · ok | 4 | fixed · return it to service (tile ok-tone) | **Return Bay 4 to service** → BayControlA12 |
| Reopened (from A12) | 〃 | Reopened (bad) | cycle | Sent back to Vikram | You said it’s not fixed · bay stays locked | – | Reopened banner | Fixed in 32 min · Done | 4 | closed · still locked until you confirm | "Back to alerts" → Alerts |

Timeline master list (shown newest-first, includes entries up to and including the current step; A1 entry always included):
| Key | Title | Sub | Icon | Tone |
|---|---|---|---|---|
| A1 | Controller alert · 61 °C on PK-127 | 09:11 · BMS_E12 | temp | bad |
| A2 | You reported it · bay locked | 09:12 · photo attached | lock | warn |
| A3 | Vikram asked: “Is the cabinet fan running?” | 09:14 | msg | info |
| A4 | You replied: “Fan is silent” | 09:16 · photo | msg | info |
| A5 | WO-1042 created · High | 09:18 · due 13:18 · Vikram | wo | info |
| A6 | Assigned to Riya Nair | 09:20 · Vikram | user | info |
| A7 | Riya accepted | 09:21 | check | info |
| A8 | Riya on the way · ETA 6 min | 09:23 | nav | info |
| A9 | Riya arrived at Station1 | 09:31 | pin | info |
| A10 | Riya asked you to open the door · opened | 09:33 · command acknowledged | latch | ok |
| A11 | Resolved · fan replaced | 10:05 · Fan 92 mm ×1 · 3 photos | wrench | ok |
| A12 | Closed after 4 safety checks | 10:20 · Vikram | shield | ok |
| A13 | You confirmed the fix | 10:24 | check | ok |
| (reopen) | You reported it’s not fixed · reopened | 10:24 · <reason> | cycle | bad |

### 4.3 BayControl per step (bayState = faulted unless noted)
| Step | Fault sub | WO row | Extra card | "Return to service" control | After actions |
|---|---|---|---|---|---|
| A1 | Since 09:11 · not reported yet | hidden | "Report this fault" button → ReportFault | disabled, "Waiting for Vikram to close WO-1042" | – |
| A8 (default) | Since 09:12 · bay locked out | WO-1042 · Riya Nair — Engineer on the way · ETA 6 min — En route (info) → WorkOrderA8 | – | disabled | – |
| A10 | Since 09:12 · bay locked out | On site · repairing this bay — Repairing (warn) → WorkOrderA9 | Riya door request (09:33) + "Open the door for Riya" | disabled | Door command ack → request card disappears |
| A12 | Fan replaced · checks passed | Closed 10:20 · confirmed by you — Closed (ok) → WorkOrderA12 | Note "WO-1042 closed by Vikram · 10:20 / You confirmed the fix · return the bay to service below" | **enabled**, "WO-1042 closed · ready" | Return ack → bay Ready (98 %, 31 °C), fault card gone, note "Bay 4 is back in service · Riders can swap here again · 10:24", ready controls set |

Bay lock state across the story: unlocked/faulted at A1 → **locked out** from A2 (report submit) through A12 (closing the WO does NOT unlock) → **unlocked** only when Sneha sends "Return to service" after confirming (A13). Reopen keeps it locked.

### 4.4 Thread per step
- A3 / A4 board: 2 messages + pre-drafted reply with photo; sending produces the 09:16 reply ("Read") and system "Vikram created WO-1042" (09:18).
- A13: 12-entry full conversation (§3.14).

### 4.5 ReportFault (A2 board)
Default form already filled for the story (Station1, Bay, C1, Bay 4, Cell over-temp, High); user adds photo/note → "Submit and lock bay" → success overlay "C1 · Bay 4 is locked" → "Track this issue" (WorkOrder A2).

---

## 5. Domain model (inferred)

### Roles / User
- `User { id, name, phone, role, org, region? }`
- Roles seen: **Station Manager** (this app; Sneha Pillai, +91 98470 10000), **Service Manager** (Vikram, Kochi region, phone +919847020001), **Service Engineer** (Riya Nair +919847020002, Anil Kumar, Joseph Mathew), **Inventory Manager** (unnamed), **Super Admin** (escalation target), **Rider** (customer). Only Station Managers may sign in (VerifyOtp refuses other roles: "This number belongs to a Service Engineer account.").
- Organisation: `Fleet/Franchise { name: 'GreenMile Fleet', type: 'Franchise', stations: 4 }`.
- Auth: phone number or customer ID → OTP (4 digits).

### Station
`Station { id/name ('Station1'), area ('MG Road · Ernakulam'), online: bool, lastHeartbeat ('4 s ago' / 'last seen 12 min ago'), mode: online|maintenance|offline, cabinets: [Cabinet], chargers: [Charger], kpis {ready, charging, faulted, swapsToday} }`
- Summary status labels: "2 faults" (bad), "Healthy" (ok), "Low stock" (warn), "Offline" (mute). Inventory variants: "Low stock · 2 ready", "Healthy", "Offline · last known".
- Station commands: Put into maintenance, End maintenance, Take offline, Bring online.
- Stations: Station1 (MG Road · Ernakulam), Station2 (Kaloor Hub), Station3 (Vyttila Hub), Station5 (Aluva, offline).
- Fleet KPIs: Ready 31, Charging 13, Faulted 2, Swaps today 214.

### Cabinet / Bay
`Cabinet { id 'C1'|'C2', bays: [Bay×8] }`
`Bay { number 1..8, state, pack?: Pack, soc%, tempC, lockedOut: bool, reservation?: Booking, workOrderId? }`
- Bay state enum: **Ready, Charging, Reserved, Faulted, Empty** (BayControl modes: `ready`, `reserved`, `faulted`).
- Bay commands (key → label): lock "Lock out", hold "Hold", faulty "Faulty battery", pod "Pod maintenance", door "Open door" (geofenced ≤ 200 m), remote "Remote release door", release "Release hold", back "Return to service" (only after WO closed + confirmed).
- `Command { id 'CMD-7F3A21', type, target (station/cabinet/bay), status: pending|acknowledged|failed, timeout 15 s, ackLatency '2.4 s' }` — retries reuse the same ID (idempotent).

### Pack (Battery)
`Pack { id 'PK-127', make 'Exicom', cycles 812, voltage 51.8 V, soh 89%, soc%, tempC }`. Other IDs: PK-221, PK-208, PK-215, PK-311, PK-140, PK-097, PK-262, PK-188, PK-301, PK-302, PK-305, PK-309.
- Temperature thresholds: > 45 °C shown red. SoC < 50 % amber (bay tiles); swap glyph < 20 red, < 50 amber.

### Charger
`Charger { name 'Charger 1', connector 'CCS2 · 30 kW' | 'Type 2 · 7 kW', state: Charging|Available, session?: { vehicle 'KL-07-CD-4410', minutes 18, soc 64%, powerKw 7.2 } }`

### Booking (reservation)
`Booking { rider, vehicle, cabinet, bay, packId, soc, holdRemaining | expiredAgo, status: held|expired|released }` — Station Manager can Release an expired hold.

### Swap
`Swap { rider, initials, vehicle, time, status: Completed|Rejected|Interrupted, packIn {id, soc}, packOut? {id, soc}, amount (₹65 / ₹0), reason? }`
- Reasons: "Rider has unpaid dues", "Door not closed within 60 s".
- Lifecycle stages: Verify rider → Bay opens → Pack in → Pack out → Billed.
- Daily summary: attempts 92, completed 86, rejected 4, interrupted 2, completion 93 %, revenue ₹5,590.

### Alert
`Alert { title, location, source: Controller|Heartbeat, age, severity/tone: bad|warn|mute, linkedWorkOrder? }`
- Examples: "Cell over-temperature" (Controller, bad, code BMS_E12), "Station offline" (Heartbeat, mute), "Door lock won’t release" (Controller, warn).
- Fault codes: `BMS_E12` = cell over-temperature.

### Issue → WorkOrder
- **Issue** (raised by Station Manager): `{ station, assetKind: bay|charger, cabinet, bay | charger, type, priority, notes?, photos[] (≥1 of notes/photo), createdAt, status }`. Submitting **locks the asset**. Issue states shown: **Sent**, **Needs reply** (SM asked a question), **Reviewing** (reply sent).
- Report fault types — Bay: "Cell over-temp", "Door won’t open", "Comms loss", "Pack not detected", "Physical damage", "Other". Charger: "No output", "Connector damaged", "Payment error", "Other".
- Priority: High (due 4 h), Medium (8 h), Low (24 h). Due measured from WO creation (WO-1042 created 09:18, High → due 13:18).
- **WorkOrder** (created by the **Service Manager** from the issue; the Station Manager's view is read-only except confirm/not-fixed): `{ id 'WO-1042', title, station, asset, priority, due, status, assignee (engineer), events[], messageThread, resolution {summary, parts ['Fan 92 mm ×1'], photos 3, duration '32 min'} }`.
- WO status enum (as used): **New, Assigned, Accepted, En route, On site, Repairing, Resolved, Closed, Confirmed, Reopened, Escalated** (Escalated = "Escalated to the Super Admin"; overdue triggers e.g. "WO-1039 is overdue").
- Progress: list cards use "Step N of 8"; detail uses a 9-segment bar from Reported to Confirmed. Approximate mapping for list: Assigned/En route 4, Escalated 5, Resolved 7, Closed 8.
- Closing requires Service Manager's **4 safety checks**; then the Station Manager **confirms resolution** or reports **Not fixed** (reasons: "Still overheating", "Door won’t close", "Something else") which reopens it.
- Other WO fault titles (shared `F` map vocabulary): Cell over-temperature, Door lock fault, Door lock won’t release, Door lock cycles slowly, Comms loss (on bay), Charger no output, Pack not detected, Fan failure, Fan noise / high cabinet temp, Loose (DC) connector, Firmware bug / BMS reboot loop, Worn latch, Power supply, Water ingress, Other, Quarterly cabinet check.
- Mock WOs: WO-1042 (En route, High, Riya Nair), WO-1039 (Escalated, Medium, Anil Kumar), WO-1037 (Resolved, Low, Joseph Mathew, Station3 · Charger 1), WO-1031 (Closed, Medium, Anil Kumar, Station1 · C2, Fan failure).

### Message thread
`Thread { workOrderId, participants [Vikram, Riya, you], messages[] }`, `Message { kind: system|user, sender, time, text, photo?, receipt: Delivered|Read }`. System messages mirror WO events (issue reported, WO created, assigned, door opened, closed).

### Inventory: stock, requests and transfers
- `StationStock { station, ready, charging, empty, fault, lowStock: bool }`.
- `PackRequest { id 'REQ-231', station, qty (1–16, default = empty bays), createdBy, createdAt, status }` — sent from this app **to the Inventory Manager** ("Goes to the Inventory Manager"; Stations quick action "Request packs — From the Inventory Manager"). No web console is mentioned in these station-manager files; the Inventory Manager is a separate role that approves the request (presumably on their own tool).
- Once approved it is tracked as a **Transfer** `TR-218`: `{ id, qty, toStation, stage, timeline: [requested by You @…, approved by Inventory Manager @…, on the way: Van KL-07-T-118 ETA…, received/confirmed n of n @…], packs [PK-301…] }`.
- Status/stage enum: **Requested → Approved → On the way → Received**.
- Receiving: Station Manager scans/ticks each pack ("TR-218 · tick each pack", "2 of 4"), can "Report missing"; completion text "You confirmed 6 of 6".
- Notification types for inventory: "TR-218 is on its way to Station3", low stock, transfers arriving (pref toggles).

### Notification
`Notification { kind: wo|alert|inv, title, sub, time, icon, tone, deepLink, unread }`. Preferences: Bay and charger faults, Station offline, Low stock, Transfers arriving.

### Connection
Realtime link state: **Live · connected** / **Reconnecting…** ("Checking every 15 s · last updated 10:42").

---

## 6. Known mock gaps / inconsistencies to decide on
1. BayControl does not return `stateLabel, sBg, sFg, soc, temp, tempC, tempPos`; derive from `M` (see §3.5).
2. Alerts "Track work order" for WO-1039 links to BayControl; should open Work order detail.
3. Unread counts differ (Stations badge 3, Notifications 2, Account 3).
4. Stations Station1 bay strip codes don't exactly match StationDetail bay data (e.g. C1 Bay 5 Reserved shown as ready). Use real bay states.
5. Inventory "empty bays" for Station2 = 1 while stock shows 0 empty.
6. ReportFault bay picker shows the same levels for C1 and C2.
7. "Filled in for you · mock mode" chip and "Mock: acknowledged/failed" buttons are prototype-only.
8. Work-order list cards in Alerts are not tappable in the mock.

---

## Appendix A — Theme tokens (identical in all 13 base files)
Selection: `t = T[theme ?? 'light'] || T.dark`. Text on `t.acc` surfaces is always `#0A0C0F` (hardcoded, both themes).

```js
const T = {
  dark:{bg:'#0A0C0F',surf:'#14171C',surf2:'#1D2128',line:'rgba(255,255,255,0.08)',line2:'rgba(255,255,255,0.18)',text:'#F3F5F6',mute:'#9AA3AD',acc:'#C8F560',accText:'#C8F560',accLine:'rgba(200,245,96,0.4)',chip:'rgba(200,245,96,0.12)',warn:'#FFB547',warnBg:'rgba(255,181,71,0.12)',bad:'#FF7A6B',badBg:'rgba(255,122,107,0.12)',onBad:'#0A0C0F',info:'#8DBBFF',infoBg:'rgba(141,187,255,0.12)',hero:'#16191F',hText:'#F3F5F6',hMute:'#A3ABB4',hSub:'#C9CFD5',hTint:'rgba(255,255,255,0.07)',hRing:'#C8F560',hAcc:'#C8F560',hLine:'transparent',hBar:'rgba(255,255,255,0.16)',hSel:'#F3F5F6',hSelText:'#0A0C0F',hSelSh:'none',casing:'#C9CED3',seg:'#C8F560',emptySlot:'rgba(255,255,255,0.30)',doorC:'rgba(255,255,255,0.10)',bar:'rgba(20,23,28,0.9)',scrim:'rgba(0,0,0,0.55)',map:'#101317',road:'#22272F',glow:'rgba(200,245,96,0.14)'},
  light:{bg:'#EDEFEA',surf:'#FFFFFF',surf2:'#E3E6E0',line:'rgba(10,12,15,0.09)',line2:'rgba(10,12,15,0.22)',text:'#0E1013',mute:'#56606B',acc:'#C8F560',accText:'#4A6A00',accLine:'rgba(74,106,0,0.45)',chip:'rgba(74,106,0,0.10)',warn:'#9A5B00',warnBg:'rgba(154,91,0,0.10)',bad:'#B3261E',badBg:'rgba(179,38,30,0.09)',onBad:'#FFFFFF',info:'#1F5FB8',infoBg:'rgba(31,95,184,0.09)',hero:'#FFFFFF',hText:'#0E1013',hMute:'#56606B',hSub:'#3E4650',hTint:'#EDEFEA',hRing:'#6E9A12',hAcc:'#4A6A00',hLine:'rgba(10,12,15,0.09)',hBar:'rgba(10,12,15,0.14)',hSel:'#FFFFFF',hSelText:'#0E1013',hSelSh:'0 1px 2px rgba(10,12,15,0.10), 0 4px 12px rgba(10,12,15,0.08)',casing:'#2A2F37',seg:'#9BCB2A',emptySlot:'rgba(10,12,15,0.30)',doorC:'rgba(10,12,15,0.12)',bar:'rgba(255,255,255,0.92)',scrim:'rgba(10,12,15,0.4)',map:'#E6E9E2',road:'#FFFFFF',glow:'rgba(200,245,96,0.45)'}
};
```
Tokens actually used by this app: bg, surf, surf2, line, line2, text, mute, acc, accText, accLine, chip, warn, warnBg, bad, badBg, onBad, info, infoBg, hero, hMute, hTint, hRing, hAcc, hLine, bar, scrim, glow. (hText, hSub, hBar, hSel*, casing, seg, emptySlot, doorC, map, road are defined but unused here — shared with the other apps.)

Semantic meaning: `acc` = brand lime (fills/primary buttons); `accText` = lime readable as text (dark-olive in light); `chip` = "ok" tint; `hRing` = "ready/healthy" fill colour; `line2` = empty/disabled outline.

## Appendix B — Icon path dictionary `I` (identical in all 13 base files)
```js
const I = {
  temp:'M14 14.8V5a2 2 0 0 0-4 0v9.8a4 4 0 1 0 4 0zM12 9v7', lock:'M7 11V7a5 5 0 0 1 10 0v4M5 11h14v10H5zM12 15v2',
  signal:'M2 8.8a15 15 0 0 1 20 0M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M12 20h.01', plug:'M9 2v6M15 2v6M6 8h12v4a6 6 0 0 1-12 0zM12 18v4',
  battery:'M3 7h15a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1zM22 11v2M6 10v4M10 10v4',
  fan:'M12 10a2 2 0 1 0 0 4 2 2 0 0 0 0-4zM12 10C11 6 13 3 16 4s1 5-2 6M14 12c4-1 7 1 6 4s-5 1-6-2M12 14c1 4-1 7-4 6s-1-5 2-6M10 12C6 13 3 11 4 8s5-1 6 2',
  bolt:'M13 2L4 14h7l-1 8 9-12h-7z', pin:'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z',
  clock:'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2', user:'M20 21a8 8 0 0 0-16 0M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z',
  users:'M16 19v-1a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v1M9 10a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM22 19v-1a4 4 0 0 0-3-3.9M16 4.1a3 3 0 0 1 0 5.8',
  wrench:'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.4-.6-.6-2.4z', check:'M5 12l5 5L20 7',
  alert:'M12 3l10 18H2zM12 10v4M12 17.5v.5', up:'M12 19V5M5 12l7-7 7 7',
  cpu:'M7 7h10v10H7zM10 3v4M14 3v4M10 17v4M14 17v4M3 10h4M3 14h4M17 10h4M17 14h4', camera:'M4 7h3l2-3h6l2 3h3v13H4zM12 17a4 4 0 1 0 0-8 4 4 0 0 0 0 8z',
  box:'M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8', cabinet:'M5 3h14v18H5zM5 9h14M5 15h14M15 6h1M15 12h1M15 18h1',
  shield:'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4', drop:'M12 3s7 7.5 7 12a7 7 0 0 1-14 0c0-4.5 7-12 7-12z',
  power:'M12 2v10M5.6 6.6a9 9 0 1 0 12.8 0', link:'M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1',
  latch:'M4 12h10M10 8l4 4-4 4M19 5v14', dots:'M5 12h.01M12 12h.01M19 12h.01', gauge:'M12 14l4-4M4 18a9 9 0 1 1 16 0', wave:'M3 12h4l3-7 4 14 3-7h4',
  cycle:'M21 12a9 9 0 1 1-3-6.7M21 4v5h-5', delta:'M12 4l9 16H3z', cal:'M4 6h16v15H4zM4 10h16M8 3v4M16 3v4',
  truck:'M3 7h11v10H3zM14 10h4l3 3v4h-7M7 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM17 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4z',
  phone:'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2', msg:'M21 12a8 8 0 0 1-11.8 7L4 20l1.1-4.6A8 8 0 1 1 21 12z',
  nav:'M3 11l18-8-8 18-2-8z', chevron:'M9 6l6 6-6 6', back:'M15 6l-6 6 6 6', x:'M6 6l12 12M18 6L6 18', plus:'M12 5v14M5 12h14',
  bell:'M6 8a6 6 0 1 1 12 0c0 7 3 8 3 8H3s3-1 3-8M10 20a2 2 0 0 0 4 0', flag:'M4 21V4h11l-1 4 1 4H4', mail:'M3 6h18v12H3zM3 7l9 6 9-6',
  logout:'M15 4h4a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-4M10 17l5-5-5-5M15 12H3', scan:'M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M4 12h16',
  history:'M12 7v5l3 2M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5', brief:'M4 8h16v12H4zM9 8V5h6v3M4 13h16', note:'M5 3h10l4 4v14H5zM14 3v5h5M8 13h8M8 17h5',
  home:'M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z', wo:'M9 3h6v3H9zM9 4.5H6a1 1 0 0 0-1 1V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V5.5a1 1 0 0 0-1-1h-3M9 12h6M9 16h4',
  key:'M15 7a4 4 0 1 1-3.9 4.9L4 19v2h3v-2h2v-2h2l1.1-1.1A4 4 0 0 1 15 7zM16 10h.01', star:'M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z',
  eye:'M2.5 12S6 5 12 5s9.5 7 9.5 7-3.5 7-9.5 7-9.5-7-9.5-7zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z',
  eyeOff:'M3 3l18 18M10.6 10.6a2 2 0 0 0 2.8 2.8M9.9 5.1A9.8 9.8 0 0 1 12 5c6 0 9.5 7 9.5 7a17 17 0 0 1-2.6 3.4M6.6 6.6C4 8.4 2.5 12 2.5 12S6 19 12 19a9.6 9.6 0 0 0 5.4-1.6'
};
```

## Appendix C — CSS keyframes / animation classes (verbatim, shared by all files)

Only `fu`, `d1..d5`, `up`, `pulse`, `chg`, `grow`, `float`, `spin`, `count`, `drop`, `ty` are used by this app; the rest (`st*`, `mv*`, `glow*`, `beam`, `coin`, `door`, `cell`, `ping`, `flow`, `ring`, `growy`, `dash`, `sweep`) are shared with other apps (rider swap animation) and unused here.

```css
@keyframes fill{0%,100%{opacity:.55}50%{opacity:1}}.chg{animation:fill 1.6s ease-in-out infinite}
@keyframes spin{to{transform:rotate(360deg)}}.spin{animation:spin 1s linear infinite;transform-origin:center}
@keyframes count{from{stroke-dashoffset:0}to{stroke-dashoffset:276.5}}.count{animation:count 15s linear forwards}
@keyframes drop{0%{transform:translateY(-40px);opacity:0}60%{transform:translateY(4px);opacity:1}100%{transform:none}}.drop{animation:drop .9s cubic-bezier(.16,1,.3,1) both .3s}
@keyframes type{from{opacity:0;transform:translateY(8px) scale(.8)}to{opacity:1;transform:none}}.ty{animation:type .4s cubic-bezier(.16,1,.3,1) both}
@keyframes fu{from{opacity:0;transform:translateY(18px)}to{opacity:1;transform:none}}
@keyframes up{from{transform:translateY(100%)}to{transform:none}}
@keyframes ring{from{stroke-dashoffset:314.2}}
@keyframes pulse{0%{box-shadow:0 0 0 0 var(--p)}100%{box-shadow:0 0 0 9px rgba(0,0,0,0)}}
@keyframes grow{from{transform:scaleX(0)}}
@keyframes growy{from{transform:scaleY(0)}}
@keyframes float{0%,100%{transform:translateY(0)}50%{transform:translateY(-6px)}}
@keyframes dash{to{stroke-dashoffset:-24}}
@keyframes sweep{from{transform:translateX(-120%)}to{transform:translateX(620%)}}
.fu{animation:fu .9s cubic-bezier(.16,1,.3,1) both}
.d1{animation-delay:.08s}.d2{animation-delay:.16s}.d3{animation-delay:.24s}.d4{animation-delay:.32s}.d5{animation-delay:.4s}
.up{animation:up .45s cubic-bezier(.16,1,.3,1) both}
.ring{animation:ring 1.8s cubic-bezier(.16,1,.3,1) both .3s}
.pulse{animation:pulse 1.6s ease-out infinite}
.grow{animation:grow 1.1s cubic-bezier(.16,1,.3,1) both .3s;transform-origin:left}
.growy{animation:growy 1s cubic-bezier(.16,1,.3,1) both .3s;transform-origin:bottom}
.float{animation:float 3.2s ease-in-out infinite}
.dash{animation:dash 1.2s linear infinite}
.sweep{animation:sweep 2.8s ease-in-out infinite}
@keyframes stA{0%,13%{opacity:1}15%,100%{opacity:0}}
@keyframes stB{0%,13%{opacity:0}15%,25%{opacity:1}27%,100%{opacity:0}}
@keyframes stC{0%,25%{opacity:0}27%,47%{opacity:1}49%,100%{opacity:0}}
@keyframes stD{0%,47%{opacity:0}49%,71%{opacity:1}73%,100%{opacity:0}}
@keyframes stE{0%,71%{opacity:0}73%,94%{opacity:1}97%,100%{opacity:0}}
@keyframes mvIn{0%,27%{transform:translateX(0);opacity:1}46%,94%{transform:translateX(-217px);opacity:1}99%,100%{transform:translateX(-217px);opacity:0}}
@keyframes mvOut{0%,49%{transform:translateX(0);opacity:1}70%,92%{transform:translateX(217px);opacity:1}97%,100%{transform:translateX(217px);opacity:0}}
@keyframes glowIn{0%,13%{box-shadow:0 0 0 0 rgba(200,245,96,0)}15%,47%{box-shadow:0 0 0 3px #C8F560,0 0 22px rgba(200,245,96,.5)}49%,100%{box-shadow:0 0 0 0 rgba(200,245,96,0)}}
@keyframes glowOut{0%,47%{box-shadow:0 0 0 0 rgba(200,245,96,0)}49%,71%{box-shadow:0 0 0 3px #C8F560,0 0 22px rgba(200,245,96,.5)}73%,100%{box-shadow:0 0 0 0 rgba(200,245,96,0)}}
@keyframes beam{0%{opacity:.9;transform:scale(.5)}13%{opacity:0;transform:scale(1.7)}100%{opacity:0;transform:scale(1.7)}}
@keyframes coin{0%,71%{opacity:0;transform:translateY(10px)}75%,92%{opacity:1;transform:none}97%,100%{opacity:0;transform:translateY(-8px)}}
@keyframes door{0%,13%{transform:scaleY(1)}17%,70%{transform:scaleY(.08)}74%,100%{transform:scaleY(1)}}
@keyframes cell{0%,100%{opacity:.35}50%{opacity:1}}
@keyframes ping{0%{box-shadow:0 0 0 0 rgba(200,245,96,.55)}100%{box-shadow:0 0 0 10px rgba(200,245,96,0)}}
@keyframes flow{to{stroke-dashoffset:-60}}
.cyc{animation-duration:8s;animation-iteration-count:infinite;animation-timing-function:cubic-bezier(.45,0,.2,1)}
.cell{animation:cell 1.2s ease-in-out infinite}
.ping{animation:ping 1.8s ease-out infinite}
.flow{animation:flow 1.6s linear infinite}
@media (prefers-reduced-motion: reduce){*{animation:none!important}}
```
