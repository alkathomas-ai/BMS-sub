# ICE Service app — implementation spec (from design mockups)

Source: `design/artifacts/service_app/` (canvas `SM-UI-v1`). The `*Light.dc.html` files are the source of truth. Each holds both the dark and the light token set and defaults to `theme: 'light'`. Phone frame is **390 × 844**, and boards are drawn with a 44 px corner radius (device frame only, not app UI). The app is Android-only.

Two roles share one app binary:

* **SM = Service Manager.** Persona **Vikram** (initials `VK`), "Service Manager · Kochi region", `vikram@iceswap.in`.
* **SE = Service Engineer.** Persona **Riya Nair** (initials `RN`), "Service Engineer · Kochi region", `98470 20002`.

Other people in the story:

* **Sneha Pillai** (`SP`). Station Manager at Station1 and later at Station7. She uses the separate Station Manager app.
* **Kiran Das**. Super Admin, and also named as "Admin" in onboarding.
* **Anil Kumar** (`AK`), **Joseph Mathew** (`JM`), **Sanjay P** (`SP`). The other engineers.
* **Rahul**. Station host at Station1.

Conventions in this doc:

* `t.xxx` means a theme token (§8.1). `I.xxx` means an icon path from the icon dictionary (§8.2).
* Sizes are in logical px (use Flutter dp 1:1).
* "strong" text is weight 700 unless another weight is stated.
* All copy is verbatim and uses typographic quotes/apostrophes (’ “ ”), `·` (U+00B7) separators, `–` (en dash) and `−` (U+2212 minus on steppers).

---

## 1. Screen inventory

### 1.1 Shared

| File | Board title | Purpose |
|---|---|---|
| `MainLight.dc.html` | 00 Sign in · Light | Sign in with work email/phone + password or one-time code. One sign-in for both roles; the account decides the landing screen. |

### 1.2 Service Manager (SM)

| File | Board title | Purpose |
|---|---|---|
| `HomeLight.dc.html` (+ `HomeFull.dc.html` wrapper, `full=true`, 390×1650) | SM 01 Home · Light | Dashboard: open work-order donut and mix, resolved-awaiting-verify link, station health carousel, "Needs you now" list, onboarding card, engineer strip. Tab **Home**. |
| `AssignLight.dc.html` | SM 01a Assign engineer · Light | Map plus radio list of your team to assign WO-1042, then a success overlay. |
| `WorkOrdersLight.dc.html` | SM 02 Work orders · Light | List with a 4-way segmented filter (Open / To verify / Closed / All) and status sub-chips. Tab **Work orders**. Prop `status` = all/Unassigned/Assigned/Repairing/Escalated preselects the sub-chip. |
| `WorkOrderLight.dc.html` | SM 03 Work order · Assign · Light | Work order detail. Prop `stage` = `unassigned` (default) / `assigned` / `onhold`. Has the assign radio list, priority sheet, escalate sheet and reassign sheet. |
| `WorkOrderHoldLight.dc.html` (wrapper → `WorkOrderLight stage="onhold"`) | SM 03c Work order · On hold | WO-1044 on hold: engineer can’t fix it and needs a part. Actions: Order part, Reassign, Escalate. |
| `VerifyLight.dc.html` | SM 04 Verify and close · Light | Verify WO-1037 (Charger no output, Joseph): evidence, 4 safety checks, Approve and close / Reopen / Escalate (links only). |
| `VerifyStoryLight.dc.html` | SM 04b Verify WO-1042 · Light | Story version for WO-1042 (Riya). Same idea with a richer interaction: icon checkboxes, Reopen sheet, Escalate sheet and three result overlays. |
| `OnboardingLight.dc.html` | SM 05 Station onboarding review · Light | Station7 onboarding at "Step 9 of 12": SM reviews the site report and stock verification, then Approve and send to Admin or Reject. |
| `OnbAssignLight.dc.html` | SM 05b Onboarding · assign engineer | Assign an engineer to the site inspection (`stage=site`, default) or to installation (`stage=install`). Shows an 8-stage tracker. |
| `NewWorkOrderLight.dc.html` | SM 06 New work order · Light | Create a WO: station, asset (cabinet bay / AC charger), fault type, priority, optional assign, notes, lock-out warning. |
| `CreatedLight.dc.html` | SM 06a Work order created · Light | Confirmation: "WO-1042 created · Bay 4 is locked out", cabinet bay map, Assign an engineer. |
| `TeamLight.dc.html` | SM 07 Team · Light | Engineers list with status, stats, current job, expandable Call/Message. Tab **Team**. |
| `AccountLight.dc.html` | SM 08 Account · Light | Profile, escalation contact, notifications list, Sign out. Tab **Account**. |
| `StationsLight.dc.html` | SM 09 Stations | Search and filter of 128 stations, bay health bar. Reached from Home "See all". |
| `NotificationsLight.dc.html` | SM 10 Notifications · Light | Notification feed with filter chips (All / Issues / Work orders / Escalations). |
| `IssueReviewLight.dc.html` | SM 11 Issue review · Light | Review an issue reported by Sneha. Prop `step` = `A3` (default) / `A4` (Sneha replied). Actions: Ask Sneha, Return to Sneha, Create work order. |
| `StoryA3Issue.dc.html` (wrapper → `IssueReviewLight step="A3"`) | A3 · 09:14 · Reviews and asks Sneha | Workflow A board. |

### 1.3 Service Engineer (SE)

| File | Board title | Purpose |
|---|---|---|
| `SEJobsLight.dc.html` | SE 01 My jobs · Light | Home for the engineer: availability toggle, counters, today’s jobs, Inspect a battery. Tab **My jobs**. Prop `step` = `none`/`A6` (A6 shows the "New job" bottom sheet). |
| `SEJobLight.dc.html` | SE 02 Job detail · Light | WO-1042 detail with a 5-step progress (Accept → Travel → Arrive → Repair → Resolve), map, bay readings, contact, Decline sheet. |
| `SERepairLight.dc.html` | SE 03 Repairing · Light | Door-open request, 5-item checklist, photos, parts from van stock, root cause, notes, Can’t fix it sheet, Mark resolved overlay. |
| `SEInspectLight.dc.html` | SE 04 Battery inspection · Light | Scan a pack, 8 metrics, active fault, verdict (OK / Needs maintenance / Damaged / Unsafe), photo and findings, Record inspection. |
| `SEHistoryLight.dc.html` | SE 05 History · Light | 30-day stats, bar chart, past jobs. Tab **History**. |
| `SEVanStockLight.dc.html` | (no title in canvas; dark sibling = "SE 06 Van stock (SHOW_VAN_STOCK)") | Van parts inventory and restock request. Only shown when the feature flag **SHOW_VAN_STOCK** is on. It adds a 4th tab **Van stock**. |
| `SEAccountLight.dc.html` | SE 07 Account · Light | Profile, skills, details, notifications, Sign out. Tab **Account**. |
| `SESiteVisitLight.dc.html` | SE 08 Site visit · Station7 | Onboarding site inspection job SV-0412: site checks, feasible counts, photos, Submit site report. |
| `SEInstallLight.dc.html` | SE 09 Installation and handover · Station7 | Installation job IN-0412: install-and-test checklist, handover to Station Manager, Send login and app to Sneha. |

### 1.4 Boards in `canvas.json` that were NOT downloaded

Dark variants:

* `Main`, `Home`, `WorkOrders`, `WorkOrder`, `Verify`, `Onboarding`, `NewWorkOrder`, `Team`, `Account`, `Assign`, `Created`
* `Notifications`, `IssueReview`, `VerifyStory`
* `SEJobs`, `SEJob`, `SERepair`, `SEInspect`, `SEHistory`, `SEVanStock` ("SE 06 Van stock (SHOW_VAN_STOCK)"), `SEAccount`

Each is `<name>.dc.html`.

Full-length wrappers (page "Full length (light)", `full=true`):

* `AccountFull`, `AssignFull`, `CreatedFull`, `NewWorkOrderFull`, `OnboardingFull`, `TeamFull`, `VerifyFull`, `WorkOrderFull`, `WorkOrdersFull`
* `SEJobsFull`, `SEJobFull`, `SERepairFull`, `SEInspectFull`, `SEHistoryFull`, `SEVanStockFull`, `SEAccountFull`

`HomeFull` *was* downloaded.

Light state wrappers. Their targets below are inferred from the props:

* `IssueReviewA4Light` ("SM 11 Issue review · Sneha replied · Light") → `IssueReviewLight step=A4`
* `WorkOrderAssignedLight` ("SM 03 Work order · assigned · Light") → `WorkOrderLight stage=assigned`
* `WorkOrdersUnassignedLight` → `WorkOrdersLight status=Unassigned`
* `WorkOrdersAssignedLight` → `status=Assigned`
* `WorkOrdersRepairingLight` → `status=Repairing`
* `WorkOrdersEscalatedLight` → `status=Escalated`

Workflow A story wrappers (page `wfa`). The base screen for each is inferred:

| Board | Title | Base screen |
|---|---|---|
| `StoryA3Notify` | A3 · 09:14 · Vikram is notified | Notifications |
| `StoryA4Reply` | A4 · 09:16 · Sneha replied | IssueReview A4 |
| `StoryA5Created` | A5 · 09:18 · Creates WO-1042 | Created |
| `StoryA6Assign` | A6 · 09:20 · Assigns Riya | Assign |
| `StoryA6NewJob` | A6 · 09:20 · Riya gets the job | SEJobs step=A6 |
| `StoryA7Job` | A7–A9 · Accept → travel → arrive | SEJob |
| `StoryA10Repair` | A10–A11 · Door request → repair → resolve | SERepair |
| `StoryA12Verify` | A12 · 10:20 · Vikram verifies and closes | VerifyStory |
| `StoryAX1Decline` | AX1 · Decline (Job detail → Decline) | SEJob |
| `StoryAX2Hold` | AX2 · Can’t fix → On hold → Order part | SERepair, then WorkOrderHold |
| `StoryAX4Escalate` | AX4 · Escalate to Super Admin | WorkOrder |

`StoryA3Issue` was downloaded. There is no AX3 board.

Canvas notes:

* "A1–A2 start on Sneha’s phone: station-manager-v1 › Workflow A. She reports the fault and the bay locks."
* "A12–A13 finish on Sneha’s phone: she confirms the fix (or taps Not fixed) and returns Bay 4 to service."
* A link note "Work order flow video" (motion artifact).

---

## 2. Navigation

### 2.1 Sign in and role

`MainLight` has a single **Sign in** CTA. Its href is `HomeLight.dc.html`. Below it, the footnote reads: "Managers land on Home, engineers on My jobs.<br>Your account decides which."

There is **no role picker**. The role comes from the authenticated account: SM goes to SM Home, SE goes to SE My jobs. **Sign out** on either Account screen links to `MainLight.dc.html`.

### 2.2 Bottom navigation

Floating pill nav, `position: absolute`:

* Placement: left 16, right 16, bottom 24. Height 68, radius 26.
* Fill `t.bar`, 1px `t.line` border.
* Shadow `0 20px 40px rgba(0,0,0,0.18)`, `backdrop-filter: blur(18px)`.
* Horizontal padding 0 10px. Items use `justify-content: space-between` for SM and the 4-tab SE variant, `space-around` for the 3-tab SE variant.

Each tab:

* Height 48, min-width 48, radius 18. Icon 21×21, stroke 1.9.
* **Active tab:** background `t.acc`, color `#0A0C0F`, horizontal padding 16, shows its label to the right of the icon (gap 8, 13px/600).
* **Inactive tab:** transparent background, color `t.mute`, padding 0, icon only (aria-label = label).

| Role | Order | Label | Icon key | Target |
|---|---|---|---|---|
| SM | 1 | Home | `I.home` | HomeLight |
| SM | 2 | Work orders | `I.wo` | WorkOrdersLight |
| SM | 3 | Team | `I.users` | TeamLight |
| SM | 4 | Account | `I.user` | AccountLight |
| SE (default) | 1 | My jobs | `I.brief` | SEJobsLight |
| SE | 2 | History | `I.history` | SEHistoryLight |
| SE | 3 | Account | `I.user` | SEAccountLight |
| SE (flag SHOW_VAN_STOCK) | 1 | My jobs | `I.brief` | SEJobsLight |
| | 2 | Van stock | `I.truck` | SEVanStockLight |
| | 3 | History | `I.history` | SEHistoryLight |
| | 4 | Account | `I.user` | SEAccountLight |

Screens with the nav bar:

* SM: Home (Home active), Work orders, Team, Account, Stations (Home tab active).
* SE: My jobs, History, Account, Van stock.

All other screens are pushed full-screen with a back button and no nav bar.

### 2.3 Every link (href) and navigation action

**Sign in (`MainLight`)**

* Sign in → `HomeLight` (SE accounts go to `SEJobsLight` per the footnote).

**SM Home (`HomeLight`)**

* `VK` avatar → AccountLight.
* Bell (badge 4) → NotificationsLight.
* Donut legend tiles:
  * Unassigned → `WorkOrdersUnassignedLight`
  * Assigned → `WorkOrdersAssignedLight`
  * Repairing → `WorkOrdersRepairingLight`
  * Escalated → `WorkOrdersEscalatedLight`
  * These all mean WorkOrders with the sub-filter preselected.
* "2 resolved, waiting for you" → VerifyLight.
* "See all" (Station health) → StationsLight.
* Station cards → WorkOrdersLight.
* "All 128 stations" card → StationsLight.
* "All" (Needs you now) → WorkOrdersLight.
* Needs-you-now rows:
  * WO-1042 → AssignLight
  * WO-1044 → WorkOrderHoldLight
  * WO-1039 → WorkOrderLight
  * WO-1037 → VerifyLight
* "New station · Station7" → OnboardingLight.
* "See team" and each engineer avatar → TeamLight.

**SM Assign (`AssignLight`)**

* Back → HomeLight.
* WO summary card → WorkOrderLight.
* Success overlay: "Back to home" → HomeLight; "View work order" → WorkOrderLight.

**SM Work orders (`WorkOrdersLight`)**

* "New" → NewWorkOrderLight.
* Onboarding card → OnboardingLight.
* Row taps:
  * Rows whose status is Resolved → VerifyLight.
  * WO-1044 → WorkOrderHoldLight.
  * All others → WorkOrderLight.

**SM Work order (`WorkOrderLight`)**

* Back → WorkOrdersLight.
* Call → `tel:+91<tel>`; Message → `sms:+91<tel>`.

**SM Verify (`VerifyLight`)**

* Back → WorkOrdersLight.
* Approve and close → WorkOrdersLight.
* Reopen → WorkOrderLight; Escalate → WorkOrderLight.

**SM Verify story (`VerifyStoryLight`)**

* Back → NotificationsLight.
* Every result overlay CTA "Back to home" → HomeLight.

**SM Onboarding (`OnboardingLight`)**

* Back → HomeLight.
* Approve and send to Admin → HomeLight.

**SM Onboarding assign (`OnbAssignLight`)**

* Back → HomeLight.
* Done overlay: Back to home → HomeLight.

**SM New work order (`NewWorkOrderLight`)**

* × (Cancel) → WorkOrdersLight.
* "Assign an engineer now" → WorkOrderLight.
* Create and lock out → CreatedLight.

**SM Created (`CreatedLight`)**

* × Close → WorkOrdersLight.
* Assign an engineer → AssignLight.
* View details → WorkOrderLight.
* Create another → NewWorkOrderLight.

**SM Team (`TeamLight`)**

* Current-job strip → WorkOrderLight.
* Call → `tel:+91…`; Message → `sms:+91…`.

**SM Account (`AccountLight`)**

* "4 Engineers" tile → TeamLight.
* Notification rows:
  * 1 → WorkOrderLight
  * 2 → VerifyLight
  * 3 → WorkOrderLight
  * 4 → OnboardingLight
  * 5 → WorkOrderLight
* Sign out → MainLight.

**SM Stations (`StationsLight`)**

* Back → HomeLight.
* Station rows → WorkOrdersLight.

**SM Notifications (`NotificationsLight`)**

* Back → HomeLight.
* Items (§4.12):
  * esc WO-1039 → WorkOrderLight
  * WO-1044 → WorkOrderHoldLight
  * Riya resolved → VerifyStoryLight
  * Joseph declined → WorkOrdersLight
  * Riya accepted → WorkOrderAssignedLight
  * Sneha replied → IssueReviewA4Light
  * New issue → IssueReviewLight

**SM Issue review (`IssueReviewLight`)**

* Back → NotificationsLight.
* Create work order → CreatedLight.
* Returned overlay: Back to notifications → NotificationsLight.

**SE My jobs (`SEJobsLight`)**

* `RN` avatar → SEAccountLight.
* Bell (badge 2) → SEAccountLight. Notifications live on the Account screen.
* "1 Awaiting verify" tile → SEHistoryLight.
* Job card buttons: View → SEJobLight; main button (Accept/Continue) → SEJobLight.
* Inspect a battery → SEInspectLight.
* New-job sheet: "Decline…" → SEJobLight; "View and accept" → SEJobLight.

**SE Job (`SEJobLight`)**

* Back → SEJobsLight.
* Navigate → `https://maps.google.com/?q=MG+Road+Ernakulam` (external maps).
* Site contact row → `tel:+919847055120`.
* Start repair → SERepairLight.
* Decline sheet "Decline job" → SEJobsLight.

**SE Repair (`SERepairLight`)**

* Back → SEJobLight.
* On-hold state "Back to My jobs" → SEJobsLight.
* Resolved overlay "Back to My jobs" → SEJobsLight.

**SE Inspect (`SEInspectLight`)**

* Back → SEJobsLight.
* Record inspection → SEJobsLight.

**SE History (`SEHistoryLight`)**

* Each past job → SEJobLight.

**SE Account (`SEAccountLight`)**

* Notifications: 1 → SEJobLight, 2 → SEHistoryLight, 3 → SEHistoryLight.
* Sign out → MainLight.

**SE Site visit (`SESiteVisitLight`)**

* Back → SEJobsLight.
* Navigate → `https://maps.google.com/?q=Edappally`.
* Done overlay → SEJobsLight.

**SE Install (`SEInstallLight`)**

* Back → SEJobsLight.
* Done overlay → SEJobsLight.

Known artifacts and quirks to ignore or fix:

* `WorkOrderLight.dc.html` contains a stray, unbound second scroll block after the root container. It is positioned at `left:-132px; top:-129px` and is a copy of SE Repair, with "Back to job" pointing at `SEJob.dc.html` and empty lists. It is a leftover paste and should **not** be built.
* The onboarding entry points (Home card, WorkOrders card) go to `OnboardingLight` (review step). `OnbAssignLight`, `SESiteVisitLight` and `SEInstallLight` are not linked from any downloaded board. Wire the Home / Work orders onboarding card to the screen for the current stage (see §6).
* In SE My jobs, the site-visit and install jobs would appear as job cards. They are not mocked in the list.

---

## 3. Common building blocks (use as shared widgets)

Font: **Urbanist** (Google Fonts weights 400/500/600/700/800), fallback system-ui. Body color `t.text` on `t.bg`.

| Component | Spec |
|---|---|
| Screen scaffold | 390×844, `t.bg`. Scroll body is a column with padding `54 20 <bottom>`. The bottom padding is 120 under the nav bar and 130–200 under bottom action bars, to clear them. Column gap is 14–18 (given per screen). Thin custom scrollbar (6px, thumb `rgba(128,134,140,.6)` r3, track margin 56 top / 110 bottom). |
| Back / close button | 44×44, radius 14, `t.surf`, 1px `t.line`. Icon 20, stroke 2 (`I.back` = `M15 6l-6 6 6 6`, or `I.x`). |
| Screen-header row | Row, gap 12, align center: back button + flexible title area + optional chips. |
| Large title (tab screens) | Overline 13px `t.mute`, then H1 `700 26px` letter-spacing −0.02em. Gap 2. |
| Section label ("overline") | 11px / 600, letter-spacing 0.06em, UPPERCASE, `t.accText`. Section column gap is 10. |
| Card | `t.surf`, 1px `t.line`, radius 18–22 (given per use), padding 12–14. |
| Hero card | `t.hero` bg, `t.hText` text, 1px `t.hLine`, radius 24–28, padding 16–18. Secondary text `t.hMute`. Tiles inside use `t.hTint`. |
| Status chip (list) | Padding 4×8 (or 3×7), radius 8 (7), 11px/700, colors from the status tone (§5.3). |
| Status chip (header) | Padding 6×10, radius 10, 12px/700. |
| Priority chip (header) | Padding 6×10, radius 10, `t.surf2` bg, 12px/700. Contents: 8×8 radius-2 square in the priority color + label. |
| Priority inline (list) | 8×8 r2 square + label, 12px/600, both in the priority color: High `t.bad`, Medium `t.warn`, Low `t.mute`. |
| Primary button | Height 54 (56 on Sign in / Create), radius 16 (18), `t.acc` bg, `#0A0C0F` text, 15–16px/700. Optional leading or trailing icon 18 stroke 2.2. |
| Secondary button | Height 44–48, radius 14, `t.surf` bg, 1px `t.line`, 14px/600. Destructive variant has text `t.bad`. |
| Disabled primary | `t.surf2` bg, `t.mute` text, no border. |
| Danger confirm (sheets) | Height 52, radius 16, bg `t.bad`, text `t.onBad`, 15px/700. |
| Bottom action bar | Absolute bottom, full width, padding `14 20 30`, `t.bar` bg, top border 1px `t.line`, blur 18, z 10. Content gap 8–10. |
| Bottom sheet | Full-screen scrim `t.scrim` (z 20). Tapping the area above the sheet closes it. Sheet: radius 28 top only, `t.surf`, padding `12 20 34` (or `12 20 30`), column gap 12–14. Slides up 0.45s `cubic-bezier(.16,1,.3,1)`. Grabber 40×5 r3 `t.surf2` centered. Title `strong` 19px. Subtitle 13px `t.mute`. |
| Textarea | Padding 14 (12 in compact sheets), radius 16 (14), 1px `t.line`, bg `t.bg` inside sheets and `t.surf` on screens, 15px (14), no resize. Label above: 13px/600 `t.mute`, gap 8 (6). |
| Checkbox row | Full-width button, min-height 52–56, padding 10–12×14, radius 16, `t.surf` bg. Border 1.5px: `t.accText` when on, `t.line` when off. Box 24×24 radius 8, border 1.5px: `t.acc` when on, else `t.line2`. Box fill is `t.acc` when on, with a 14px check (`#0A0C0F`, stroke 3). Label 14px/600. |
| Radio card | Same as the checkbox row: selected border 1.5px `t.accText`, otherwise `t.line`. Some variants also tint the selected bg `t.chip`. |
| Choice pill | Height 40, padding 0 14, radius 999, 13px/600, border 1.5px. Selected styling varies per screen (see each). |
| Segmented control | Container padding 4, gap 4, radius 16, `t.surf`, 1px `t.line`. Segments are height 40–44, radius 12. Active segment `t.surf2` bg + `t.text`; inactive transparent + `t.mute`. |
| Stepper (− / +) | 44×44 (40×40), radius 12, `t.surf2`, text `t.text` 20px/600, using the U+2212 minus glyph. Value 16–18px/700. |
| Avatar (initials) | Circle. Size 26 / 28 / 36 / 40 / 42 / 44 / 46 / 52 / 56 as noted. Default `t.surf2` with `t.text`. Highlighted avatar uses `t.acc` with `#0A0C0F`. |
| Success overlay (full screen) | `t.bg`, z 20–30, centered column, padding 40×28 (or 70 24 30 top-aligned), gap 18–22. Icon: 120 glow circle (`radial-gradient(closest-side, t.glow, transparent)`) around an 84×84 `t.acc` circle (or radius-26 rounded square) with a 40px check stroke 2.6–2.4. Title `700 26px` (or 24px/1.2). Body 15px/1.5 `t.mute`. CTAs at the bottom. |
| Toast/status strip | Rounded 12–18 strip, tinted bg (`t.badBg`, `t.warnBg`, `t.chip`), 36×36 radius-12 white (`t.surf`) icon tile + title 14px strong + 12px mute sub. |

Animations (optional polish, but they are in the mocks):

| Class | Effect | Used on |
|---|---|---|
| `fu` | Fade-up 18px, 0.9s `cubic-bezier(.16,1,.3,1)`. Stagger `d1…d5` = +0.08s each. | Section entrance |
| `up` | Sheet slide-up | Bottom sheets |
| `pulse` | Expanding box-shadow ring 0→9px using `--p` color, 1.6s ease-out infinite | Locked bay, map pin, new-job dot |
| `sweep` | 60×2 bar sliding across the top of a card, 2.8s | Urgent / new cards |
| `dash` | Dashed route stroke-dashoffset loop, 1.2s | Map routes |
| `ring` | Donut stroke draw-in, 1.8s | SOH ring |
| `grow` | ScaleX or ScaleY draw-in | Progress / bar charts |
| `pop` | Scale .85 → 1, 0.5s | Done icons |
| `dot` | Blink 1.4s | Current onboarding stage dot |
| `glowp` | Glow breathing, 3.2s | Sign-in |

Respect `prefers-reduced-motion` (all animations off). `spin` / `drop` classes are referenced (spinner and result icon) but not defined. Implement the spinner as a rotating 3/4 arc.

---
## 4. Screens in detail (top to bottom)

### 4.0 00 Sign in — `MainLight`

Root: padding `72 24 32`, column gap 28. It uses a reduced token set (§8.1). In the top-left corner sits a decorative glow circle: 320×320 at left −60, top −80, `radial-gradient(closest-side, t.glow, transparent)`, breathing (`glowp`).

1. **Brand block** (gap 18):
   * Logo tile 56×56, radius 18, `t.acc`, containing a bolt icon (`I.bolt`, **filled** `#0A0C0F`, 26px).
   * Text column (gap 6):
     * Overline "ICE Service" (11px/600, 0.06em, uppercase, `t.accText`).
     * H1 "Keep every bay<br>swapping." (`700 32px/1.1`, −0.02em).
     * "Sign in with your work email or phone number." (15px `t.mute`).
2. **Method segmented control** (2 columns, padding 4, gap 4, radius 16, `t.surf`, 1px `t.line`). Buttons are height 44, radius 12, 14px/600:
   * "Password" and "One-time code".
   * Active segment `t.surf2`/`t.text`; inactive transparent/`t.mute`.
   * State `mode` = `password` (default) or `code`.
3. **Fields** (gap 14):
   * Label "Work email or phone" (13px/600 `t.mute`, gap 8). Input height 54, padding 0 16, radius 16, 1px `t.line`, `t.surf`, 16px/500. Value `vikram@iceswap.in`.
   * If password mode: label "Password". Input value `123456`, right padding 56. At its right edge sits a 44×44 transparent eye toggle (right 5, top 5, `t.mute`, icon 20 stroke 1.9):
     * `I.eye` when hidden, `I.eyeOff` when shown.
     * aria "Show password" / "Hide password".
     * Toggles the obscured text.
   * If code mode:
     * Caption "6-digit code sent to your phone" (13px/600 mute).
     * 6 boxes (grid 6 columns, gap 8), each height 54, radius 14, `t.surf`, 1px border, `700 20px`. Values `1 2 3 4 _ _`. The 5th box (index 4, the active one) has border `t.accText`; the others `t.line`.
     * Row (space-between, 13px mute): "Didn’t get it? Resend in 0:24" and a text button "Send code" (`t.accText`, 13px/700, height 44).
4. **Footer** (margin-top auto, gap 14):
   * Primary "Sign in" + arrow (`M5 12h14M13 6l6 6-6 6`): height 56, radius 18, 16px/700.
   * Footnote centered 12px/1.5 `t.mute`: "Managers land on Home, engineers on My jobs." / "Your account decides which."

### 4.1 SM 01 Home — `HomeLight`

Scroll padding `54 20 120`, gap 16. Nav: Home active. With `full=true`, height is auto with no inner scroll (long board 390×1650).

1. **Greeting row** (gap 12):
   * Avatar link 44 circle `t.acc`, "VK" `700 15px`, `#0A0C0F`.
   * Column: "Good morning" (13px mute) / "Vikram" (strong 17px).
   * Bell button 44×44, radius 14, `t.surf`, 1px line, `I.bell` 20. Badge at top/right −4: min 20×20, radius 10, `t.acc`, "4" 11px/800, 2px `t.bg` border. aria "Notifications, 4 unread".
2. **Open work orders hero** (radius 28, `t.hero`, padding 18, gap 14):
   * Grid `112px | 1fr`, gap 16.
   * **Donut** 112×112, r50, stroke 8, rotated −90°. Track `t.hTint`. Segments in order:
     * Unassigned 3 `t.bad`
     * Assigned 3 `t.info`
     * Repairing 2 `t.hRing`
     * Escalated 1 `t.warn`
     * Dasharray / offset pairs: `100.72 213.44` / 0; `100.72 213.44` / −104.72; `65.81 248.35` / −209.44; `30.91 283.25` / −279.25.
   * Donut center: `I.wo` 18 in `t.hAcc`; "9" `700 30px/1` −0.04em; "open" 11px `t.hMute`. aria "9 open work orders: 3 unassigned, 3 assigned, 2 repairing, 1 escalated".
   * **Legend** 2×2 grid (gap 8). Tiles are links: padding 9×10, radius 14, `t.hTint`. Each tile: 8×8 r2 swatch + count (strong 18px/1.1), then label 11px `t.hMute`.
     * `3 Unassigned` (`t.bad`)
     * `3 Assigned` (`t.info`)
     * `2 Repairing` (`t.hRing`)
     * `1 Escalated` (`t.warn`)
   * **Resolved strip** (link → Verify): padding 10×12, radius 16, `t.hTint`.
     * 34×34 r11 `t.chip` tile with `I.shield` 17 `t.hAcc`.
     * "2 resolved, waiting for you" (strong 14) / "Not in the 9 open · check and close" (11px `t.hMute`).
     * Chevron 16.
3. **Station health** (gap 10):
   * Header row (align end):
     * Overline "Station health" + "**5** need attention · 128 stations" (13px mute; the "5" in strong `t.bad`).
     * Link "See all ›" (12px/600 mute, height 32).
   * Horizontal snap carousel (bleeds to the screen edges: margin 0 −20, left padding 20, gap 10, hidden scrollbar). Each card 122 wide, padding 12, radius 20, `t.surf`, 1px line, gap 10:
     * Title row: `I.pin` 16 + name 14px/700. Pin color is `t.bad` if any bay is locked, else `t.accText`.
     * 8-bay mini battery grid (4 columns, gap 4). Each bay is a 7×2 cap on top of a body (height 22, 1.5px border, radius 4, padding 2) with a fill bar from the bottom:
       * Live bay: color `t.hRing`, fill heights by index `[90,75,100,60,85,95,70,80]%`.
       * Locked bay: `t.bad`, fill 100%, `pulse` animation.
       * Empty bay: border `t.line2`, 0 fill.
     * "**N** of 8 live" (12px mute, N strong `t.text`).
   * Cards (locked bay indices are 0-based):

     | Station | Locked bays | Footer |
     |---|---|---|
     | Station1 | 3, 6 | 6 of 8 live |
     | Station12 | 2, 5 | 6 of 8 live |
     | Station2 | 1 | 7 of 8 live |
     | Station4 | 0 | 7 of 8 live |
     | Station27 | 4 | 7 of 8 live |

   * Final card "All 128 stations / Search and filter": dashed 1.5px `t.line2` border. 40×40 r13 `t.chip` tile with a 4-squares grid icon (`M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z`) in `t.accText`. Then a 10px spacer.
4. **Needs you now** (gap 10). Header: overline "Needs you now" + link "All ›". Each row is a link card: padding 14, radius 22, `t.surf`, line, gap 12.
   * Urgent rows have a `sweep` 60×2 `t.bad` bar on the top edge.
   * Icon tile 52×52 r16 in the tone colors; the fault icon is 26 stroke 1.8, via `F` map §7.5.
   * Middle column (gap 6):
     * Status chip (3×7, r7, 11px/700, tone) + ID 12px mute.
     * Title `600 16px`.
     * Meta row 12px mute: `I.pin` 13 + where; `I.clock` 13 + due (600, due color).
   * Right action pill: height 34, padding 0 12, radius 12, 13px/700.

   | ID | Status (tone) | Title | Where | Due (color) | Action (style) | Target |
   |---|---|---|---|---|---|---|
   | WO-1042 | Unassigned (bad), urgent | Cell over-temperature | Station1 · C1 B4 | 2 h 10 m (`t.warn`) | Assign (`t.acc`/#0A0C0F) | Assign |
   | WO-1044 | On hold (warn) | Cell over-temperature | Station3 · C2 B3 | Anil needs a part (`t.warn`) | Review (`t.surf2`/text) | WorkOrderHold |
   | WO-1039 | Escalated (bad) | Door lock won’t release | Station1 · C2 B6 | 1 h overdue (`t.bad`) | Open | WorkOrder |
   | WO-1037 | Resolved (ok) | Charger no output | Station3 · AC1 | 18 h left (`t.mute`) | Verify | Verify |

5. **Onboarding card** (link → Onboarding): padding 14, radius 22, `t.surf`, **1px dashed `t.accLine`**, gap 12.
   * 52×52 r16 `t.chip` tile with `I.pin` 24 `t.accText`.
   * "New station · Station7" (`600 15px`).
   * 12-segment progress (flex, gap 3, height 5, r3): segments 1–8 `t.hRing`, segment 9 `t.accText`, segments 10–12 `t.surf2`.
   * "Step 9 of 12 · your review" (12px mute).
   * Chevron 18.
6. **Engineers** (gap 10). Header: overline "Engineers" + link "See team ›". Card: padding 14×10, radius 22, 4-column grid gap 6. Each engineer (link → Team):
   * 52 avatar ring (2.5px border in the status color, padding 3, inner `t.surf2` circle, initials 13px/700).
   * Badge 20×20 at bottom-right (−3): status color fill, 2px `t.surf` border, 11px icon stroke 2.6.
   * Name 12px strong (ellipsis), status 11px/600.

   | Initials | Name | Status | Ring/badge | Badge icon | Label color |
   |---|---|---|---|---|---|
   | RN | Riya | Free | `t.hRing`, icon `#0A0C0F` | `I.check` | `t.accText` |
   | AK | Anil | Busy | `t.warn`, `#0A0C0F` | `I.wrench` | `t.warn` |
   | JM | Joseph | Busy | `t.warn` | `I.wrench` | `t.warn` |
   | SP | Sanjay | Off shift | `t.mute`, icon `t.surf` | `I.clock` | `t.mute` |

### 4.2 SM 01a Assign engineer — `AssignLight`

Scroll padding `54 20 130`, gap 16. No nav bar.

1. Header: back (→ Home) + H1 "Assign engineer" (`700 22px`, −0.02em).
2. **WO summary card** (link → WorkOrder): padding 14, radius 22.
   * 52 tile `t.badBg`/`t.bad` with `I.temp` 26.
   * Chip "High" (badBg/bad) + "WO-1042".
   * "Cell over-temperature" `600 16px`.
   * Meta: `I.pin` "Station1 · B4"; `I.clock` "2 h 10 m left" (`t.warn` 600).
   * Chevron.
3. **Map** (height 210, radius 24, `t.map`, 1px line). SVG 350×210 roads in `t.road`:
   * `M-10 150 L130 100 L360 125` w12
   * `M100 -10 L150 220` w9
   * `M250 -10 L275 220` w7
   * `M-10 45 L360 60` w6
   
   Other map elements:
   * The selected engineer’s route is dashed 3px `t.accText`, dash 6 6, animated.
   * Station pin: 40×40 radius 14 `t.bad` square at (160, 82) with `I.bolt` 20 in `t.onBad`, pulsing. Label "Station1" at (140, 126): padding 3×8, r8, `t.surf`, 11px/700, shadow.
   * Engineer map pins are buttons, 40 circle, padding 2, ring 2.5px. Inner fill is `t.acc` + `#0A0C0F` when selected, else `t.surf2`. Ring is `t.acc` when selected, else the status color. Tapping a pin selects that engineer. The off-shift pin is disabled at opacity 0.45.

   | Eng | Pin x, y | Route path |
   |---|---|---|
   | RN | 232, 38 | `M252 58 L262 120 L200 108 L182 104` |
   | AK | 96, 64 | `M116 84 L132 102 L160 102` |
   | JM | 40, 150 | `M60 160 L130 102 L160 102` |
   | SP | 290, 156 | (none) |

4. **Your team** (gap 10). Header: overline "Your team" + "`I.nav` Nearest first" (12px mute). Radiogroup of cards (gap 8):
   * Card padding 10×12, radius 18. Bg `t.chip` when selected, else `t.surf`. Border 1.5px `t.accText`/`t.line`.
   * 46 ring avatar (ring = status color).
   * Name 15px strong + optional "★ BEST FIT" badge (2×6, r6, `t.chip`/`t.accText`, 10px/800, `I.star` 10).
   * Sub row 12px mute with icon 13 (`I.clock` or `I.wrench`).
   * Right column: status chip (3×8, r8, 11px/700) + "`I.nav` km" (12px/600 mute).
   * Radio 24 circle, 2px border: `t.acc` filled with an `I.check` 12 when selected, else `t.line2` outline.

   Status colors (ring / chip bg / chip text):
   * Free = `t.hRing` / `t.chip` / `t.accText`
   * Busy = `t.warn` / `t.warnBg` / `t.warn`
   * Off shift = `t.mute` / `t.surf2` / `t.mute`

   | Ini | Name | Sub (icon) | Status | Km | Notes |
   |---|---|---|---|---|---|
   | RN | Riya Nair | Kaloor depot · ETA 6 min (clock) | Free | 1.2 km | BEST FIT, default selected |
   | AK | Anil Kumar | On WO-1035 · Comms loss (wrench) | Busy | 0.4 km | |
   | JM | Joseph Mathew | On WO-1040 · Pack (wrench) | Busy | 6.8 km | |
   | SP | Sanjay P | Back on shift at 14:00 (clock) | Off shift | 9.1 km | disabled, opacity 0.45 |

   Busy engineers **can** be selected.
5. **Bottom bar** (gap 8):
   * Hint "`I.bell` {First} gets a notification and the job in My jobs" (12px mute).
   * Primary "`I.user` Assign {First}" (height 54).
6. **Success overlay** (after Assign):
   * Glow + check circle.
   * H2 "{First} is on it".
   * "WO-1042 is now in {First}’s jobs. You’ll be told when they accept."
   * Engineer card: 46 ring avatar `t.hRing`, name, "`I.nav` {km} from Station1", chip "Assigned" (infoBg/info).
   * Buttons: primary "`I.home` Back to home"; secondary (height 48) "`I.wo` View work order".

### 4.3 SM 02 Work orders — `WorkOrdersLight`

Scroll padding `54 20 120`, gap 16. Nav: Work orders active.

1. **Header** (space-between):
   * "Kochi region" (13px mute) / H1 "Work orders" (`700 26px`).
   * Button "+ New" (height 44, padding 0 16, radius 14, `t.acc`, 14px/700, plus icon stroke 2.4).
2. **Main filter**: 4-column segmented tablist. Padding 4, gap 4, radius 20, `t.surf`, 1px line, shadow `0 1px 2px rgba(10,12,15,0.04)`.
   * Each tab is height 58, radius 16, column layout: icon 14 + count (`700 18px/1`, −0.02em) on top, label 11px/600 below.
   * Selected tab: `t.acc` bg, `#0A0C0F` fg/icon/label, shadow `0 2px 8px rgba(74,106,0,0.25)`.
   * Unselected tab: transparent, `t.text` count, `t.mute` label, icon in its own color.

   | Tab | Count | Icon path | Icon color |
   |---|---|---|---|
   | Open (default) | 9 | `I.alert` | `t.bad` |
   | To verify | 2 | `I.shield` | `t.accText` |
   | Closed | 31 | `I.check` | `t.mute` |
   | All | 42 | list `M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01` | `t.mute` |

   Selecting a tab resets the sub-filter to `all`.
3. **Status sub-chips** (only when Open is selected). Horizontal scroll bleeding to the edges, margin-top −4, gap 8.
   * Chips are height 38, padding 0 12, radius 999, 1px border, 13px/600.
   * Each chip: 8×8 r2 dot, label, count (12px/800, `t.mute` or `#0A0C0F` when selected).
   * Selected chip: `t.acc` bg/border + shadow. Unselected: `t.surf`/`t.line`.
   * Chips (dot color):
     * "All open 9" (`t.mute`)
     * "Unassigned 3" (`t.bad`)
     * "Assigned 3" (`t.info`)
     * "Repairing 2" (`t.accText`)
     * "Escalated 1" (`t.warn`)
4. **Station onboarding** (only when Open + All open, or the All tab):
   * Overline "Station onboarding".
   * Dashed `t.accLine` card (padding 14, radius 20): 40 r12 `t.chip` tile with pin-plus icon `M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 7v5M9.5 9.5h5`.
   * "Station7 · Edappally" (15px strong) / "Stock verified, SM review · step 9 of 12" (12px mute).
   * Chevron (`t.mute`).
5. **List**. Overline `{listLabel}`:
   * "All work orders" on All.
   * "{Sub} · open work orders" when a sub-chip is picked.
   * Otherwise "{Tab} work orders": "Open work orders", "To verify work orders", "Closed work orders".

   Card: padding 14, radius 20, gap 10.
   * Row 1: status chip (4×8 r8) + ID (12px mute) + right-aligned priority inline.
   * Row 2: title `600 16px` / where 13px mute.
   * Optional hold banner (WO-1044 only): padding 10×12, radius 12, `t.warnBg`. Contains `I.alert` 15 in `t.warn` and the text "**Needs a part** · “No spare 92 mm fan in van”" in `t.text`, 13px.
   * Footer (top border `t.line`, padding-top 10, space-between): 26 avatar `t.surf2` with initials (10px/700) + name (12px/600); due text (12px/600, due color).

   Sub-chip grouping:
   * Unassigned → Unassigned
   * Assigned, Accepted, En route, Reopened → **Assigned**
   * Repairing, On hold → **Repairing**
   * Escalated → Escalated

   Data (group = which main tab):

   | ID | Status | Title | Where | Prio | Ini / Who | Due (color) | Group | Tap → |
   |---|---|---|---|---|---|---|---|---|
   | WO-1042 | Unassigned | Cell over-temperature | Station1 · C1 · Bay 4 | High | — / Unassigned | Due in 2 h 10 m (warn) | Open | WorkOrder |
   | WO-1047 | Unassigned | Comms loss on bay | Station12 · C1 · Bay 2 | Medium | — / Unassigned | Due in 7 h (mute) | Open | WorkOrder |
   | WO-1046 | Unassigned | Door lock cycles slowly | Station4 · C2 · Bay 6 | Low | — / Unassigned | Due in 21 h | Open | WorkOrder |
   | WO-1045 | Assigned | Pack not detected | Station27 · C2 · Bay 4 | Medium | RN Riya Nair | Due in 6 h 30 m | Open | WorkOrder |
   | WO-1044 | On hold (+hold banner) | Cell over-temperature | Station3 · C2 · Bay 3 | High | AK Anil Kumar | Needs your call (warn) | Open | WorkOrderHold |
   | WO-1039 | Escalated | Door lock won’t release | Station1 · C2 · Bay 6 | Medium | AK Anil Kumar | 1 h overdue (bad) | Open | WorkOrder |
   | WO-1035 | Repairing | Comms loss on bay | Station1 · C2 · Bay 7 | Medium | AK Anil Kumar | Due in 5 h | Open | WorkOrder |
   | WO-1040 | En route | Pack not detected | Station4 · C2 · Bay 1 | High | JM Joseph Mathew | Due in 3 h 40 m | Open | WorkOrder |
   | WO-1033 | Reopened | Fan noise, high cabinet temp | Station2 · C1 | Low | RN Riya Nair | Due in 20 h | Open | WorkOrder |
   | WO-1037 | Resolved | Charger no output | Station3 · Charger 1 | Low | JM Joseph Mathew | Fixed in 1 h 24 m (accText) | To verify | Verify |
   | WO-1036 | Resolved | Door lock cycles slowly | Station5 · C2 · Bay 3 | Medium | RN Riya Nair | Fixed in 52 m (accText) | To verify | Verify |
   | WO-1031 | Closed | Fan failure | Station1 · C2 | Medium | AK Anil Kumar | Closed yesterday | Closed | WorkOrder |
   | WO-1028 | Closed | Loose DC connector | Station3 · C1 · Bay 6 | High | JM Joseph Mathew | Closed 2 days ago | Closed | WorkOrder |

   The tab counts (9 / 2 / 31 / 42) and sub-chip counts are fixed numbers. Only 13 rows are mocked.

### 4.4 SM 03 Work order — `WorkOrderLight` (stages `unassigned` | `assigned` | `onhold`)

Scroll padding `54 20 120`, gap 16. No nav bar. Local state:

* `eng`: `RN` by default; `AK` for onhold.
* `prio` = `High`.
* `sheet` ∈ {null, prio, esc, re}.
* `assigned`, `rePick`, `prevEng`, `leftHold`, `partOrdered`, `escalated`.

Derived values:

* `hold` = stage==onhold && !leftHold.
* `assigned` = state.assigned ?? (stage in assigned/onhold).
* WO id is **WO-1044** for onhold, else **WO-1042**.

Layout, top to bottom:

0. **Escalated banner** (after escalating): `t.badBg`, padding 12×14, radius 18.
   * 36 r12 `t.surf` tile with `I.up` `t.bad`.
   * "Escalated to Super Admin" (14 strong) / "Kiran Das notified · just now · stays open until he decides" (12 mute).
1. **Header row**:
   * Back → WorkOrders.
   * WO id (14px/600 mute, flex).
   * Status chip, header size. Unassigned = badBg/bad, Assigned = infoBg/info, On hold = warnBg/warn.
   * Priority chip (surf2 + color square + "High").
2. **Title + 8-step progress** (gap 12):
   * H1 "Cell over-temperature" (`700 26px/1.15`, −0.02em). The same title is used for WO-1044.
   * 8 bars (grid 8, gap 4, height 6, r3):
     * Unassigned: bar 1 `t.acc`, rest `t.surf2`.
     * Assigned: bars 1–2 `t.acc`.
     * On hold: bars 1–5 `t.acc`, bar 6 `t.warn`, 7–8 `t.surf2`.
   * Caption row (12px mute, space-between): left "Step 1 of 8 · New" / "Step 2 of 8 · Assigned" / "Step 6 of 8 · On hold"; right "Closed".
3. **Facts grid** (2×2, gap 10). Tiles padding 12, radius 18, label 11px mute, value 14px strong.
   * Asset: "Station1 · C1 · Bay 4" (onhold: "Station3 · C2 · Bay 3").
   * Due: by priority, see the table below. Color is `t.warn` if High, else `t.text`.
   * Raised by: "BMS auto-alert · 09:12".
   * Engineer: picked name, or "Not assigned" in `t.mute`.

   | Priority | Due text | Color | Sheet SLA label |
   |---|---|---|---|
   | High | "Due in 2 h 10 m" | `t.bad` | "Due in 4 h" |
   | Medium | "Due in 6 h 10 m" | `t.warn` | "Due in 8 h" |
   | Low | "Due in 22 h 10 m" | `t.mute` | "Due in 24 h" |

4. **On hold block** (hold only):
   * Overline "Engineer can’t fix it" in **`t.warn`**.
   * Card `t.warnBg`, padding 14, radius 20, gap 12:
     * Row: 42 avatar `t.surf` "AK"; "Anil Kumar" (15) / "Sent 11:05 · after 25 min on site"; pill "`I.alert` Needs a part" (`t.surf` bg, `t.warn`, 11px/700, padding 5×9, r9).
     * Quote box (`t.surf`, padding 12×14, radius 14, 14px/1.45): "“Fan seized. No spare 92 mm fan in my van.”"
     * Meta (12px/600 mute, gap 14): "`I.lock` Bay 3 still locked", "`I.check` 3 of 5 checks done".
     * After Order part, a status strip appears (`t.surf`, 24 `t.acc` check circle): "Fan requested from depot · Anil notified".
5. **Assigned engineer** (assigned, not hold):
   * Overline "Assigned engineer".
   * Card: 44 `t.acc` avatar with initials. Name (16) / "{km} from Station1 · notified 09:20". Chip "Waiting to accept" (infoBg/info).
   * 2-column buttons (height 44, radius 14, `t.surf2`, 14px/700): "`I.phone` Call" (`tel:+91{tel}`) and "`I.msg` Message" (`sms:+91{tel}`).
6. **Assign engineer** (not assigned):
   * Header: overline "Assign engineer" + "Your team only" (12 mute).
   * Radiogroup cards: padding 12, radius 18, `t.surf`, border 1.5px `t.accText` when selected. Each card: 40 avatar, name 15, sub 12 mute (ellipsis); right column has a status dot + label (12/700 in the status color) and km.
   * Off-shift engineers are disabled at opacity 0.5.

   | Ini | Name | Sub | Status (color) | Km | Tel |
   |---|---|---|---|---|---|
   | RN | Riya Nair | Base: Kaloor depot | Free (`t.accText`) | 1.2 km | 9847020002 |
   | AK | Anil Kumar | On WO-1035 · Comms loss | Busy (`t.warn`) | 0.4 km | 9847022871 |
   | JM | Joseph Mathew | On WO-1040 · Pack not detected | Busy | 6.8 km | 9847035560 |
   | SP | Sanjay P | Back on shift at 14:00 | Off shift (`t.mute`), disabled | 9.1 km | — |

7. **Timeline**: overline "Timeline". Card padding 14×16, radius 20, gap 14. Each entry: 10px dot (margin-top 4) in the entry color, then what (14 strong) / when (12 mute). Newest first. The base entries always show at the bottom:
   * "Bay locked out for riders" — "Today 09:12 · System" (`t.bad`)
   * "Work order raised: BMS_E12 cell over-temperature" — "Today 09:12 · BMS auto-alert" (`t.mute`)
   * "Pack PK-127 read 61 °C max cell" — "Today 09:11 · Telemetry" (`t.mute`)

   Entries added above the base, depending on state:
   * Assigned (not hold): "Assigned to {name}" — "Today 09:20 · Vikram" (`t.info`).
   * After reassign: "Reassigned from {prev} to {new}" — "Today 09:31 · Vikram" (`t.info`), shown above the Assigned entry. The Assigned entry then names the previous engineer.
   * On hold, in order:
     * (if part ordered) "Fan requested from depot" — "Today 11:12 · Vikram" (`t.info`)
     * "Anil can’t fix it: needs a part" — "Today 11:05 · Anil Kumar" (`t.warn`)
     * "Repair started" — "Today 10:40 · Anil Kumar" (`t.mute`)
     * "Assigned to Anil Kumar" — "Today 09:20 · Vikram" (`t.info`)

**Bottom bars** (one per stage):

* **Unassigned**: grid `52 | 52 | 1fr`, gap 10, height 52.
  * Icon button `I.flag` (aria "Change priority") opens the Priority sheet.
  * Icon button `I.up` in `t.bad` (aria "Escalate to Super Admin") opens the Escalate sheet.
  * Primary "Assign {First}" (15/700) sets assigned=true and switches to the assigned layout.
* **Assigned**: 3 equal column buttons. Each is height 60, radius 16, `t.surf`, 1px line, with a 20px icon over a 12px/700 label:
  * "Reassign" (swap icon `M16 3l4 4-4 4M20 7H9M8 21l-4-4 4-4M4 17h11`)
  * "Priority" (`I.flag`)
  * "Escalate" (`I.up`, `t.bad`)
* **On hold**: grid `1.4fr | 1fr | 1fr`.
  * "Order part" (`I.box`): primary `t.acc`. After tapping it becomes "Part ordered", disabled, `t.surf2`/`t.mute`.
  * "Reassign".
  * "Escalate" (`t.bad`).

**Sheets**:

* **Change priority**:
  * Title "Change priority".
  * Sub "The due time is recalculated from when the work order was raised."
  * 3 option buttons: height 56, padding 0 16, radius 16, `t.bg`, border 1.5px (`t.accText` on the current one). Each: 10×10 r3 color square + label 15/600 + right SLA (13/500 mute). Options: "High · Due in 4 h", "Medium · Due in 8 h", "Low · Due in 24 h".
  * Picking an option sets the priority and closes the sheet.
* **Escalate to Super Admin**:
  * Title "Escalate to Super Admin".
  * "Reason (required)" textarea, 4 rows, placeholder "What’s blocking this repair?".
  * Danger button "Escalate" sets escalated=true, closes the sheet and shows the banner (item 0).
* **Reassign engineer**:
  * Title "Reassign engineer".
  * Note "{CurrentFirst} is told the job has moved. The new engineer gets it in My jobs."
  * Radiogroup (cards padding 10×12, radius 16, `t.bg` bg, 36 avatars, name 14). The tag shows "Current" for the current engineer, else the status. Off-shift engineers are disabled.
  * Button: "Pick a different engineer" (disabled, `t.surf2`/mute) while the pick equals the current engineer; otherwise "Reassign to {First}" (primary).
  * Confirming sets prevEng and the new eng, leaves hold (stage becomes Assigned) and adds the timeline entry.

### 4.5 SM 03c Work order · On hold — `WorkOrderHoldLight`

This is a wrapper for `WorkOrderLight stage="onhold"` (§4.4) showing WO-1044 at Station3 · C2 · Bay 3, engineer Anil Kumar (AK), status "On hold", "Step 6 of 8 · On hold".

### 4.6 SM 04 Verify and close — `VerifyLight` (WO-1037)

Scroll padding `54 20 180`, gap 16.

1. Header: back (→ WorkOrders), "WO-1037 · Verify" (14/600 mute), chip "Resolved" (chip/accText).
2. H1 "Charger no output" (`700 26px/1.15`) / "Station3 · Charger 1 · Low priority" (14 mute).
3. **Hero** (radius 24, padding 16):
   * 44 `t.hTint` avatar "JM".
   * "Joseph Mathew" (15) / "Marked resolved · 11:48" (12 `t.hMute`).
   * Right: "1 h 24 m" (`700 20px` `t.hAcc`) / "time to repair" (11).
4. **Engineer’s evidence**: overline. Card padding 14, radius 20, gap 14:
   * 3 photo placeholders (grid 3, square, 1px **dashed** `t.line2`, radius 14, `t.surf2`, `I.camera` 20 + label 11/600 mute): "Before", "Relay", "After".
   * Notes paragraph 14px/1.5: "Output relay contacts burnt. Replaced relay and both 10 A fuses, cleaned the terminal block, ran a 10-minute test charge at full output."
   * Key/value rows (top border, 13px, mute label / strong value):
     * Root cause — Power supply
     * Output relay 40 A — × 1
     * Fuse 10 A — × 2
5. **Safety checks**: header overline + "{n} of 4". Checkbox rows (min-height 56, padding 12×14). Initial state: first two checked.
   1. Insulation and earthing within limits
   2. Temperatures normal under test charge
   3. Door lock cycles 5 times
   4. Engineer photos and notes reviewed
6. **Bottom bar** (gap 10):
   * When all 4 are ticked: primary link "`I.check` Approve and close" (→ WorkOrders).
   * Otherwise: disabled "Tick all 4 checks to close".
   * Then a 2-column row (height 48, radius 14): "Reopen" (→ WorkOrder) and "Escalate" (`t.bad`, → WorkOrder).

### 4.7 SM 04b Verify WO-1042 — `VerifyStoryLight` (Workflow A step A12)

Scroll padding `54 20 190`, gap 14.

1. Header:
   * Back → Notifications.
   * Column: "WO-1042 · Verify" (12/700 mute) / H1 "Cell over-temperature" (`700 21px`).
   * Chip "Resolved" (chip/accText).
2. **Hero** (radius 24, padding 16):
   * 46 `t.acc` avatar "RN" (14/800).
   * "Riya Nair" / "Station1 · C1 · Bay 4 · resolved 10:05".
   * Right: "32 min" (`700 22px` `t.hAcc`) / "to repair".
3. **Riya’s evidence**: overline. Card radius 22, padding 14, gap 12:
   * 3 photo thumbnails (radius 12). The illustrated cabinet SVG (76×76) has:
     * bg `#2A2F37`
     * body rect `#3A414C` (x14 y10 w48 h58 rx5)
     * fan circle r13 stroke `#C9CED3` 3
     * cross `M38 19v26M25 32h26` stroke 2
     * bottom bar (x20 y52 w36 h8 rx2) whose fill varies: `#FF7A6B` (before) / `#C9CED3` / `#C8F560` (after)
   * Notes: "Cabinet fan seized. Replaced the 92 mm fan, cleaned the filter, ran a 10-minute charge test: max cell 34 °C."
   * Fact rows (top border, 13px; icon 16 + mute label + strong value):

     | Icon (color) | Label | Value |
     |---|---|---|
     | `I.check` (`t.accText`) | Checklist | 5 of 5 |
     | `I.box` (`t.info`) | Parts used · from van stock | Fan 92 mm × 1 |
     | `I.fan` (`t.warn`) | Root cause | Fan failure |
     | `I.camera` (`t.mute`) | Photos | 3 |

4. **Safety checks** "{n} of 4". All start unchecked. Rows (min-height 56, padding 10×14):
   * 34 r11 icon tile: `t.chip`/`t.accText` when on, else `t.surf2`/`t.mute`.
   * Label (flex).
   * Trailing 24 checkbox with `I.check` 13 when on.

   | Icon | Label |
   |---|---|
   | `I.shield` | Insulation and earthing within limits |
   | `I.temp` | Temperatures normal under test charge |
   | `I.lock` | Door lock cycles 5 times |
   | `I.camera` | Riya’s photos and notes reviewed |

5. **Bottom bar**:
   * Primary "`I.check` Approve and close" when 4 of 4 are ticked; otherwise disabled "Tick all 4 checks to close" (14/700).
   * 2-column row (height 48, radius 16, 14/700): "`I.cycle` Reopen" opens the Reopen sheet; "`I.up` Escalate" (`t.bad`) opens the Escalate sheet.
6. **Reopen sheet**:
   * Title "Reopen WO-1042?"
   * Sub "It goes back to Riya as Reopened. Bay 4 stays locked."
   * Radiogroup (height 50, padding 0 14, radius 14, selected border `t.accText` + bg `t.chip`, else `t.bg`):
     * "Still overheating in the charge test" (default)
     * "Photos don’t show the new fan"
     * "Something else"
   * Primary "Send back to Riya" leads to the Reopened result.
7. **Escalate sheet**:
   * Title "Escalate to Super Admin".
   * Sub "Kiran Das is notified and can take it over."
   * "Reason (required)" textarea, 3 rows, placeholder "What needs Kiran’s decision?".
   * Danger "Escalate" leads to the Escalated result.
8. **Result overlays** (icon 84×84 radius 26):
   * **Closed** (acc + check):
     * "WO-1042 closed"
     * "Sneha has been asked to confirm Bay 4 works before it goes back to riders."
     * Status pill with spinner: "Waiting for Sneha to confirm"
     * Primary "Back to home"
   * **Reopened** (`t.warn` + `I.cycle`, glow `t.warnBg`):
     * "Reopened · back to Riya"
     * "“{reason}”. Riya sees it at the top of My jobs. Bay 4 stays locked."
     * "Back to home"
   * **Escalated** (`t.bad` + `I.up`, glow `t.badBg`):
     * "Escalated to Super Admin"
     * "Kiran Das has been notified. WO-1042 stays open until he decides."
     * "Back to home"

### 4.8 SM 05 Station onboarding review — `OnboardingLight`

Scroll padding `54 20 180`, gap 16.

1. Header: back (→ Home), "Station onboarding" (14/600 mute), "Step 9 of 12" (12/700 mute).
2. H1 "Station7 · Edappally" / "Applied by GreenMile Fleet · 18 Nov".
3. **Stage tracker card** (padding 16, radius 24, gap 12). Rows have a 26 circle and a label 14px:
   * Done: `t.acc` fill + check, label `t.text`/500.
   * Current: `t.accText` 1.5px border + blinking 8px `t.accText` dot, label 700, plus a "YOU" chip (chip/accText, 11/700).
   * Future: `t.line2` border, label `t.mute`/500.

   Stages (current = index 2):
   1. Needs site visit engineer ✓
   2. Site visit in progress ✓
   3. **Stock verified, SM review** (YOU)
   4. Waiting on Admin
   5. Approved or rejected
4. **Station specs**: overline. 3 tiles (padding 12, radius 18): **2** Cabinets, **24** Batteries, **2** AC chargers (`700 22px`). Below them a card of key/value rows (13px):
   * Location — NH 66 service road, Edappally
   * Applicant — GreenMile Fleet
   * Notes — Covered parking, 24 h access
5. **Step records**: overline.
   * Card "Site visit report" (15 strong) with "Riya Nair · 22 Nov" (12 mute) on the right. Then 5 checked rows (16px check `t.accText` stroke 2.6, 13px):
     * Power supply rated for 2 cabinets
     * Earthing pit tested
     * Covered, ventilated enclosure
     * Rider access and parking
     * Network signal for telemetry
   * Card "Stock verification" with "Riya Nair · 24 Nov":
     * "Battery packs scanned **24 of 24**" + full 6px `t.acc` bar
     * "Cabinet serials **2 of 2 matched**"
     * "Packs flagged **1 · Needs maintenance**" (value in `t.warn`)
6. **Bottom bar**:
   * Primary "Approve and send to Admin →" (→ Home).
   * Secondary "Reject this site" (height 48, `t.bad` text) opens the Reject sheet.
7. **Reject sheet**:
   * Title "Reject Station7?"
   * Sub "The applicant sees your reason. This can’t be undone from the app."
   * "Reason (required)" textarea, 4 rows, placeholder "e.g. Site floods in monsoon, no covered parking".
   * Danger "Reject site" closes the sheet (no result screen is mocked).

### 4.9 SM 05b Onboarding · assign engineer — `OnbAssignLight` (prop `stage` = site | install)

Scroll padding `54 20 150`, gap 16.

1. Header: back (→ Home), "Station onboarding", step text: "Step 3 of 8" (site) / "Step 7 of 8" (install).
2. H1 "Station7 · Edappally" / "SR-0412 · GreenMile Fleet · via tenant website".
3. **Status note** (`t.chip` bg, padding 14, radius 20). 40 r13 `t.surf` icon tile in `t.accText`:
   * Site: shield icon `M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z`. Title "Approved by Kiran Das · Admin". Sub "25 Nov · send an engineer to inspect the site".
   * Install: truck icon `M3 7h13v10H3zM16 10h4l1 3v4h-5M7 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM18 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4z`. Title "Hardware delivered to Station7". Sub "TR-224 · 2 cabinets, 24 batteries, 2 chargers · 30 Nov".
4. **8-stage tracker** (padding 14, radius 20, gap 11, 24 circles; same styling as §4.8). Current = index 2 (site) or 6 (install).
   1. Requested on tenant website
   2. Approved by Admin
   3. Site inspection
   4. Site report · your review
   5. Admin stock check
   6. Hardware delivered
   7. Installation and handover
   8. Station live
5. **Picker**: overline "Assign site inspection" / "Assign installation". Radio cards (padding 12, radius 18, selected border `t.accText`):
   * 42 avatar: `t.acc` when selected, else `t.surf2`; initials 13/800 `#0A0C0F`.
   * Name 15 + optional "BEST FIT".
   * Sub 12 mute.
   * Status chip: Free = chip/accText, Busy = warnBg/warn.

   | Ini | Name | Sub (site / install) | Status | Best fit |
   |---|---|---|---|---|
   | RN (default) | Riya Nair | Kaloor depot · 3.1 km / Did the site inspection · 3.1 km | Free | yes |
   | AK | Anil Kumar | On WO-1035 · Comms loss | Busy | |
   | JM | Joseph Mathew | Kaloor depot · 8.4 km | Free | |

6. **Bottom bar**: primary "Send {First} to inspect →" (site) / "Assign installation to {First} →" (install).
7. **Done overlay** (top-aligned, padding `70 24 30`, `pop` icon 84 radius 26):
   * Site:
     * Title "{First} has the site inspection"
     * Sub "A Site visit job is now in {First}’s list. Her report comes back to you."
     * Rows: Job — Site visit · SV-0412; Site — NH 66 service road, Edappally; Applicant — GreenMile Fleet
   * Install:
     * Title "{First} has the installation"
     * Sub "An Installation job is now in {First}’s list. She hands the station over when it’s tested."
     * Rows: Job — Install and hand over; Hardware — 2 cabinets · 24 packs · 2 chargers; Handover to — Sneha Pillai · Station Manager
   * Primary "Back to home" (margin-top auto).

### 4.10 SM 06 New work order — `NewWorkOrderLight`

Scroll padding `54 20 120`, gap 18. Defaults: station Station1, kind bay, cabinet C1, bay 4, charger "Charger 1", fault "Cell over-temperature", priority High.

1. Header: × close (→ WorkOrders, aria "Cancel") + H1 "New work order" (`700 22px`).
2. **Station**: overline + right button "`search` Search all 128" (12/600 mute; search icon `M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM21 21l-4.3-4.3`, not wired).
   * Horizontal snap radiogroup (height 64).
   * Cards 75 wide, height 64, padding 8, radius 16, 1px border.
     * Contents: a 26 r9 pin tile, name 13 strong, area 11/600.
     * Selected: `t.acc` bg/border, `#0A0C0F` text, tile `rgba(10,12,15,0.10)`, area `rgba(10,12,15,0.7)`, shadow `0 4px 14px rgba(74,106,0,0.25)`. Top-right 16 black check badge (`#C8F560` tick).
     * Unselected: `t.surf`, `t.line`, tile `t.chip`/`t.accText`, shadow `0 1px 2px rgba(10,12,15,0.04)`.
   * Stations: Station1 · MG Road; Station2 · Kaloor Hub; Station3 · Vyttila Hub; Station4 · Kakkanad; Station5 · Aluva.
3. **Asset**: overline.
   * Segmented "Cabinet bay" / "AC charger" (height 40).
   * **Cabinet bay** card (padding 14, radius 20, gap 12):
     * Row "Cabinet" (13 mute, width 64) + 44×44 r12 toggle buttons "C1" "C2". In light mode the selected one is `t.acc` fill/border + `#0A0C0F`. In dark mode the selected one is `t.text` fill + `t.bg` text.
     * 4×2 bay grid (gap 8). Buttons are height 52, radius 14, border 1.5. Each shows the bay number 14/700 and the pack 10/600 below.
       * Packs: Bay n → "PK-1(20+n)", i.e. PK-121 … PK-128. Bay 6 is "Empty".
       * Selected bay: border `t.accText`, bg `t.chip`, sub text `t.accText`.
   * **AC charger**: 2 buttons "Charger 1" / "Charger 2" (height 56, radius 16, `t.surf`, selected border `t.accText`).
4. **Fault type**: overline. Wrap of pills (same selected styling as the cabinet buttons): Cell over-temperature, Door lock fault, Comms loss, Pack not detected, Charger no output, Other.
5. **Priority**: overline + right "Due in {h} h from now" (12/700 mute). 3 tiles (height 64, radius 16, `t.surf`, selected border `t.accText`): color square + label 14/700, then hours 11/600 mute.
   * High — 4 h (`t.bad`)
   * Medium — 8 h (`t.warn`)
   * Low — 24 h (`t.mute`)
6. **Assign now** row (link → WorkOrder; min-height 56, radius 16):
   * 32 `t.surf2` circle with `I.user`.
   * "Assign an engineer now" (14 strong) / "Optional · Riya Nair is free, 1.2 km away".
   * Chevron.
7. **Notes**: "Notes for the engineer" textarea, 3 rows, placeholder "What did the rider or alert report?".
8. **Lock-out note** (`t.warnBg`, padding 14, radius 18): lock icon (`t.warn`) and the text "Creating this work order **locks out {asset}**. Riders can’t use it until the work order is closed."
   * Bay asset: "{Station} · {Cab} · Bay {n}".
   * Charger asset: "{Station} · AC charger 1".
9. **Primary** "Create and lock out" (height 56, radius 18, 16/700) → Created. This is inline in the scroll body, not in a bottom bar.

### 4.11 SM 06a Work order created — `CreatedLight`

Scroll padding `54 20 32`, gap 18. No nav bar.

1. Top-right × (→ WorkOrders).
2. **Hero** (centered): glow 120 + 84 `t.acc` check. Text: "WO-1042 created" (13/600 mute), H1 "Bay 4 is locked out" (`700 26px/1.15`), "Riders can’t use it until you close this work order." (15 mute).
3. **WO card** (padding 14, radius 22):
   * 52 `t.badBg` tile with `I.temp`.
   * "Cell over-temperature" / "`I.pin` Station1 · C1 · Bay 4".
   * 3 fact tiles (padding 10, radius 14, tinted, icon 16, value 14 strong, label 11 mute):
     * `I.flag` **High** Priority (badBg/bad)
     * `I.clock` **4 h** Due in (warnBg/warn)
     * `I.user` **None yet** Engineer (surf2/mute)
4. **Cabinet card** (padding 14, radius 24, grid `148 | 1fr`, gap 14):
   * Left cabinet graphic (padding 10, radius `16 16 6 6`, `t.surf2`):
     * Header "CABINET C1" / "8 BAYS" (10px/800, 0.04em, mute).
     * 2-column bay grid (gap 5). Each bay: height 26, radius 7, `t.bg`, border 1.5. Inside, a charge bar (`t.surf2` track, radius 3) and the bay number (9/800).
     * Levels per bay 1–8: 90, 60, 100, 100, 80, 0, 95, 70 %.
     * Bar color: `t.hRing` if ≥ 50%, else `t.warn`.
     * **Bay 4** is the fault bay: bar `t.bad`, border `t.bad`, number `t.bad`, pulsing.
     * aria "C1 with 8 bays, bay 4 locked".
   * Right column (gap 10):
     * "Bay 4 · PK-127" (15) / "Exicom · locked just now".
     * 34 `t.badBg` tile with `I.temp` + "61 °C" (`700 18px` `t.bad`) / "max cell".
     * SOC row: "`I.battery` SOC" … "72%", with a 6px bar at 72% `t.hRing` (grow animation).
     * "`I.lock` Locked for riders" (12/700 `t.warn`).
5. **Actions** (margin-top auto):
   * Primary "`I.user` Assign an engineer" (→ Assign).
   * 2-column secondary (height 48): "`I.wo` View details" (→ WorkOrder), "`I.plus` Create another" (→ NewWorkOrder).

### 4.12 SM 10 Notifications — `NotificationsLight`

Scroll padding `54 20 40`, gap 14. No nav bar.

1. Header:
   * Back → Home.
   * H1 "Notifications" (`700 22px`) / "{unread} unread · today". The count is 3, and 0 after Mark all read.
   * Button "Mark all read" (height 40, padding 0 12, radius 12, `t.surf`, line, 12/700).
2. **Filter chips** (horizontal, height 38, padding 0 13, radius 999, selected `t.acc`): All, Issues, Work orders, Escalations. Keys: all / issue / wo / esc.
3. **List card** (radius 22, rows separated by a 1px `t.line` bottom border). Row padding 13×14, gap 12:
   * 40 r13 tone tile with icon 19.
   * Title 14: weight 800 if unread, else 600.
   * Sub 12 mute.
   * Right column: time 11 mute + 8px dot (`t.accText` if unread, else transparent).

   | Type | Title | Sub | Time | Icon | Tone | Unread | Target |
   |---|---|---|---|---|---|---|---|
   | esc | WO-1039 is overdue · escalate? | Door lock · Station1 C2 B6 · Anil | 11:00 | `I.up` | bad | ✓ | WorkOrder |
   | wo | Anil can’t fix WO-1044 · on hold | Needs a part · Station3 C2 B3 | 10:40 | `I.alert` | warn | ✓ | WorkOrderHold |
   | wo | Riya resolved WO-1042 · verify | Fan replaced · 32 min · 3 photos | 10:05 | `I.shield` | ok | ✓ | VerifyStory |
   | wo | Joseph declined WO-1047 | “Van has no CAN cable” · back to New | 09:40 | `I.x` | warn | | WorkOrders |
   | wo | Riya accepted WO-1042 | On her way to Station1 | 09:21 | `I.check` | info | | WorkOrderAssigned |
   | issue | Sneha replied | “Fan is silent” · 1 photo | 09:16 | `I.msg` | info | | IssueReviewA4 |
   | issue | New issue at Station1 | C1 · Bay 4 · cell over-temperature · from Sneha | 09:12 | `I.temp` | bad | | IssueReview |

### 4.13 SM 11 Issue review — `IssueReviewLight` (prop `step` A3 | A4)

Scroll padding `54 20 130`, gap 14. State: `asked`, `replied` (both true when step=A4), `sheet` ∈ {ask, reject}, `rejected`.

1. **Header**:
   * Back → Notifications.
   * Column: "New issue · 09:12" (12/700 mute) / H1 "Cell over-temperature" (`700 21px`).
   * Status chip:
     * "New" (badBg/bad)
     * "Asked" (warnBg/warn) after asking
     * "Ready" (chip/accText) after the reply
2. **Reporter card** (padding 14, radius 22): 44 `t.acc` avatar "SP" (14/800). "Sneha Pillai · Station Manager" (15) / "Station1 · MG Road · asked for High priority".
3. **Asset card** (padding 14, radius 22, gap 12):
   * Row: 44 r14 `t.badBg` tile with `I.cabinet` 22. "Station1 · C1 · Bay 4" / "PK-127 · Exicom · locked for riders since 09:12".
   * 3 reading tiles (padding 10, radius 14; value 16 strong, label 11 mute):
     * **61 °C** max cell (badBg, value `t.bad`)
     * **BMS_E12** fault code (surf2)
     * **72%** charge (surf2)
   * Grid `92 | 1fr`: a photo thumbnail (cabinet SVG with the red bar, radius 14) + "SNEHA’S NOTE" (11/700 mute) + "“Bay reads 61 °C and the cabinet feels hot. I’ve locked it.”" (14/1.45).
4. **Conversation with Sneha**: overline. Card padding 14, radius 22, gap 10.
   * No messages: "Need more detail before creating the work order? Ask Sneha." (13 mute).
   * Messages are bubbles: avatar 28 (10/800); bubble padding 9×12, radius 14, 14/1.4, max-width 80%; meta 11 mute.
     * Mine (VK): right-aligned, avatar `t.surf2`, bubble `t.acc` + `#0A0C0F`. Text "Is the cabinet fan running?", meta "You · 09:14 · read".
     * Sneha (SP): left-aligned, avatar `t.acc`, bubble `t.surf2`. Text "Fan is silent. Photo attached.", meta "Sneha · 09:16 · 1 photo".
   * Waiting (asked, no reply): spinner + "Waiting for Sneha" (12 mute). Next to it, a prototype-only dashed button "Mock: Sneha replies". Do not ship it; it stands in for the real push from the Station Manager app.
   * Before asking: button "`I.msg` Ask Sneha a question" (height 44, radius 14, `t.bg`, line, 13/700) opens the Ask sheet.
5. **Bottom bar** (grid `1fr | 1.4fr`):
   * Secondary "Return to Sneha" (height 54, radius 16) opens the Reject sheet.
   * Primary "`I.wo` Create work order" → Created (WO-1042).
6. **Ask sheet**:
   * Title "Ask Sneha".
   * "Question" textarea, prefilled "Is the cabinet fan running?".
   * Primary "→ Send to Sneha" sets asked and closes the sheet.
7. **Return sheet**:
   * Title "Return this issue to Sneha?"
   * Sub "No work order is created. Sneha sees your reason and can report it again."
   * "Reason (required)" textarea, placeholder "e.g. Duplicate of WO-1035".
   * Secondary button "Return issue" leads to the overlay.
8. **Returned overlay** (warn icon `I.cycle`):
   * "Issue returned to Sneha"
   * "She’s been told why. Bay 4 stays locked until she reports it again."
   * Primary "Back to notifications".

### 4.14 SM 07 Team — `TeamLight`

Scroll padding `54 20 120`, gap 16. Nav: Team active.

1. "4 engineers · Kochi region" / H1 "Team".
2. **Summary** 3 tiles (`700 22px` value + 12 label): **1** Free (`t.accText`), **2** Busy (`t.warn`), **1** Off shift (`t.mute`).
3. **Engineer cards** (radius 22, border 1.5px `t.accText` when expanded, else `t.line`). The whole header is a button that toggles expansion (one expanded at a time; RN by default; tapping again collapses it).
   * Row: 44 `t.surf2` avatar; name 16 / "{base} · {phone}" 12 mute; status pill (padding 5×9, r9, dot 6 + label 12/700). Pill colors: Free chip/accText, Busy warnBg/warn, Off shift surf2/mute.
   * Stats grid of 3 (value 15 strong, label 11 mute): "{open} open", "{closed} closed · 30 d", "{avg} avg repair".
   * If on a job: a strip (margin `0 14 14`, padding 10×12, radius 14, `t.surf2`) with `I.wrench` (`t.warn`), "**WO-xxxx** · {where}" (ellipsis) and a chevron. It links to WorkOrder.
   * Expanded: 2 buttons (height 46, radius 14): "`I.phone` Call" (primary `t.acc`) and "`I.msg` Message" (`t.surf2`). Links: `tel:+91{digits}`, `sms:+91{digits}`.

   | Ini | Name | Base | Phone | Status | Open | Closed 30 d | Avg | Job |
   |---|---|---|---|---|---|---|---|---|
   | RN | Riya Nair | Kaloor depot | 98470 20002 | Free | 0 | 21 | 58 m | — |
   | AK | Anil Kumar | Vyttila depot | 98470 22871 | Busy | 2 | 26 | 1 h 12 m | WO-1035 · Comms loss · Station1 |
   | JM | Joseph Mathew | Kaloor depot | 98470 35560 | Busy | 1 | 19 | 1 h 05 m | WO-1040 · Pack not detected · Station4 |
   | SP | Sanjay P | Aluva depot | 98470 48802 | Off shift | 0 | 14 | 1 h 20 m | — |

### 4.15 SM 08 Account — `AccountLight`

Scroll padding `54 20 120`, gap 16. Nav: Account active.

1. H1 "Account".
2. **Hero** (radius 28, padding 18, gap 16):
   * 56 avatar `#C8F560` "VK" (`700 19px`).
   * "Vikram" (19) / "Service Manager · Kochi region" / "vikram@iceswap.in" (13 `t.hMute`).
   * 2 tiles (`t.hTint`, padding 12, radius 16): **4** Engineers (link → Team), **9** Stations.
3. **Escalation contact** card (padding 14, radius 20): 40 r12 `t.badBg` tile with `I.up`. "Escalation contact" (12 mute) / "Super Admin" (15) / "[Name] · [Phone]". The last line is a literal placeholder in the design; fill it from data (the Super Admin is Kiran Das elsewhere).
4. **Notifications · {unread} unread** (overline; 4, then 0) + text button "Mark all read". List card rows (padding 14): 8px dot (`t.acc` if unread) + title 14 (700 unread / 500 read) + when 12 mute.

   | Title | When | Unread | Target |
   |---|---|---|---|
   | WO-1042 raised: cell over-temperature at Station1 | 09:12 · High priority | ✓ | WorkOrder |
   | Joseph resolved WO-1037, ready to verify | 11:48 | ✓ | Verify |
   | WO-1039 is 1 h overdue | 10:30 · Escalated by you | ✓ | WorkOrder |
   | Station7 stock verified, waiting on your review | Yesterday | ✓ | Onboarding |
   | Anil accepted WO-1035 | Yesterday | | WorkOrder |

5. **Sign out**: centered, width 220, height 64, radius 18, `t.surf`, line, `t.bad` text 15/700, `I.logout` icon. Goes to Sign in.

### 4.16 SM 09 Stations — `StationsLight`

Scroll padding `54 20 120`, gap 16. Nav shown with Home active.

1. Header: back (→ Home) + H1 "Stations" (`700 24px`) / "128 in Kochi region".
2. **Search**: input height 50, radius 16, left padding 44, search icon at 14/15, placeholder "Search by station or area". Filters as you type (case-insensitive, on name + area).
3. **Filter pills** (height 40, padding 0 14, radius 999, border 1.5; selected `t.acc`). Each pill has a count badge (min 20×20, r10, 11/700, bg `t.surf2`, or `rgba(10,12,15,0.12)` when selected):
   * Needs attention **5** (default)
   * All **128**
   * Healthy **123**
4. **Bay summary card**:
   * Overline "All bays · 1,024" + "across 128 stations".
   * 10px stacked bar (gap 2, r5): live 1012 `t.hRing`, locked 7 `t.bad` (min 8px), empty 5 `t.line2` (min 6px).
   * Legend: **1,012** live · **7** locked · **5** empty.
5. **List**:
   * Overline: "Needs attention · worst first" / "All stations" / "Healthy stations".
   * Empty state: dashed card "No stations match “{q}”.".
   * Rows sort by locked count descending. Each row is a link to WorkOrders: padding 12, radius 18.
     * 40 r13 tone tile with `I.pin`.
     * Name 15 + area 12 mute.
     * 8 bay bars (height 6, r2, gap 3): `t.bad` locked, `t.line2` empty, `t.hRing` live.
     * Tag chip: "{n} locked" (badBg/bad), "{n} empty" (surf2/mute) or "All live" (chip/accText).
   * Footer (when not searching and the list is shorter than the total): "Showing {shown} of {total}" + button "Load more" (height 44, not wired).

   | Station | Area | Locked idx | Empty idx |
   |---|---|---|---|
   | Station1 | MG Road | 3, 6 | |
   | Station12 | Palarivattom | 2, 5 | |
   | Station2 | Kaloor Hub | 1 | |
   | Station4 | Kakkanad | 0 | |
   | Station27 | Fort Kochi | 4 | |
   | Station3 | Vyttila Hub | | 7 |
   | Station5 | Aluva | | |
   | Station31 | Thrippunithura | | |
   | Station44 | Kalamassery | | 2 |
   | Station58 | Panampilly Nagar | | |

---

### 4.17 SE 01 My jobs — `SEJobsLight`

Scroll padding `54 20 120`, gap 16. Nav: My jobs active (3-tab variant).

1. **Greeting row**:
   * Avatar 44 `t.surf2` "RN" (`600 15px`), links to SEAccount.
   * "Good morning" / "Riya".
   * Bell with badge "2" (aria "Notifications, 2 unread"), links to SEAccount.
2. **Your status hero** (radius 24, padding 16, gap 12):
   * Header: overline "Your status" (`t.hAcc`) + "“On job” is set for you" (12 `t.hMute`). "On job" is automatic, not user-selectable.
   * Radio segmented (2 columns, padding 4, radius 16, `t.hTint`). Buttons are height 44, radius 12, 14/700, each with a dot 8:
     * "Available" (dot `t.hRing`, default)
     * "Off shift" (dot `t.hMute`)
     * Selected in light mode: `#FFFFFF` bg, `t.hText`, shadow `0 1px 2px rgba(10,12,15,0.10), 0 4px 12px rgba(10,12,15,0.08)`. Selected in dark mode: `t.hText` bg, `t.hero` text.
   * Footer 13px `t.hSub`: "Reports to **Vikram** · Kochi region" / "Stations Station1 – Station5".
3. **Counters** (2 tiles, padding 12×14, radius 18, value `700 24px`):
   * **2** Assigned
   * **1** Awaiting verify (value `t.accText`, links to History)
4. **Today’s jobs** (overline "Today’s jobs"). Card padding 14, radius 20, gap 10. A new job gets border `t.accText` + the `sweep` bar in `t.acc`.
   * Row: status chip + ID + right "{prio} · {due}" (priority color).
   * Title `600 16` / where 13 mute.
   * Distance pill (padding 5×8, r10, `t.surf2`, `I.nav` 12): "{dist}".
   * 2 buttons (height 42, radius 12, 13/700): "View" (`t.surf2`) and the main action (`t.acc`). Both go to SEJob.

   | ID | Status (tone) | Title | Where | Dist | Prio · due | Main |
   |---|---|---|---|---|---|---|
   | WO-1042 | New (badBg/bad), new | Cell over-temperature | Station1 · C1 · Bay 4 | 1.2 km · 6 min | High · Due in 3 h 40 m | Accept |
   | WO-1038 | Accepted (infoBg/info) | Door lock cycles slowly | Station2 · C2 · Bay 6 | 4.6 km · 15 min | Medium · Due in 6 h | Continue |

5. **Inspect a battery** card (link → SEInspect): 44 r14 `t.chip` tile with `I.scan`. "Inspect a battery" / "Scan a pack and record a verdict". Chevron.
6. **New job sheet** (only when `step=A6` and not dismissed). Scrim `rgba(10,12,15,0.45)`, z 30. Tapping above the sheet = "Later" (dismiss).
   * Pulsing red dot + "New job from Vikram · 09:20" (12/700 mute).
   * 52 `t.badBg` tile with `I.temp`. "Cell over-temperature" (18) / "WO-1042 · High · due 13:18".
   * Info box (`t.bg`, padding 12, radius 16, 13px, icon 15):
     * `I.pin` "Station1 · C1 · Bay 4 · MG Road"
     * `I.clock` "1.2 km · about 6 min away"
     * `I.wo` "Sneha: “Fan is silent” · 2 photos"
   * Buttons (grid `1fr 1.4fr`, height 54): "Decline…" (secondary) → SEJob; primary "`I.check` View and accept" → SEJob.

### 4.18 SE 02 Job detail — `SEJobLight`

Scroll padding `54 20 170`, gap 16. Local `step` 0..3.

1. Header:
   * Back → SEJobs.
   * "WO-1042".
   * Status chip by step: 0 "New" (badBg/bad), 1 "Accepted", 2 "En route", 3 "On site" (all infoBg/info).
   * Priority chip "High".
2. H1 "Cell over-temperature" + **5-step progress**: Accept, Travel, Arrive, Repair, Resolve. Each step is a 6px bar + label 11px.
   * Bar: `t.acc` if done (index < step), `t.accText` if current, else `t.surf2`.
   * Label: `t.text` if ≤ step else `t.mute`; weight 700 for the current step.
3. **Map card** (radius 24): 150px map.
   * Roads: `M-10 110 L120 70 L360 90` w10; `M90 -10 L130 160` w8; `M220 -10 L250 160` w6; `M-10 30 L360 40` w5.
   * Dashed route `M60 125 L116 78 L240 86 L262 60`.
   * Origin dot (60, 125) r7 `t.info` with a `t.surf` 3px stroke.
   * Destination: pulsing `t.acc` circle r11 (black stroke 2) with a bolt `M263.5 53 L257 62 h5 l-1 6 l6.5 -9 h-5 z`.
   * Below the map: "Station1 · MG Road" / "1.2 km · ETA 6 min" + "`I.nav` Navigate" button (height 44, `t.surf2`) to external maps.
4. **Bay readings** (3 tiles, value `700 18px`):
   * **61 °C** Max cell temp (value + border `t.bad`)
   * **72%** SOC
   * **PK-127** Pack
5. **Details card**: rows "Asset — C1 · Bay 4 · PK-127 Exicom", "Reported — BMS auto-alert · 09:12". A divider, then a contact row (`tel:`): "Site contact" / "Rahul (station host) · 98470 55120" with a 44 `t.chip` phone tile.
6. **Lock note** (`t.warnBg`): "Bay 4 is locked out. Riders can’t use it until your manager closes this work order."
7. **Bottom bar**:
   * Steps 0–2: primary button "{label} →" advances the step. Labels: "Accept job" (0), "Start travel" (1), "I’ve arrived" (2).
   * Step 3: primary link "Start repair →" (→ SERepair).
   * Step 0 only: secondary "Decline" (height 46).
8. **Decline sheet**:
   * Title "Decline this job?"
   * Sub "It goes back to Vikram as New."
   * "Reason (required)" textarea, placeholder "e.g. Van has no BMS cable today".
   * Button "Decline job" (inverted: bg `t.text`, text `t.bg`) → SEJobs.

### 4.19 SE 03 Repairing — `SERepairLight`

Scroll padding `54 20 200`, gap 18. Initial state:

* Checks `[✓, ✓, ✓, ✗, ✗]`.
* Photos 0, parts qty `[1, 0, 0]`, no root cause.
* Door not asked, not sent, not resolved.

1. **Header**:
   * Back → SEJob.
   * "Cell over-temperature" (16) / "WO-1042 · Station1 · C1 · Bay 4" (12 mute).
   * Chip "Repairing", or "On hold" after sending (both warnBg/warn).
2. **Door request strip** (padding 12×14, radius 18). 36 r12 tile with `I.latch`.
   * Before: bg `t.surf`. "Bay door closed?" / "Sneha can open it remotely from her app". Primary small "Ask Sneha" (height 40, radius 12, 13/700).
   * After asking: bg `t.chip`, icon `t.accText`. "Door opened by Sneha" / "Station1 · C1 · Bay 4 · 09:34 · acknowledged". The button is hidden.
3. **Checklist** "{n} of 5":
   1. Isolate the bay
   2. Check fan and filter
   3. Read the BMS log
   4. Check charger output
   5. Run a 10-minute charge test
4. **Photos · at least 1**: grid of 4 (gap 8, square, radius 14).
   * Existing photos: `t.surf2` + image icon `M4 5h16v14H4zM4 15l4-4 4 4 3-3 5 5` + "Photo n" (10/600).
   * Then an "Add photo" dashed tile (camera-plus `M4 7h3l2-3h6l2 3h3v13H4zM12 10v6M9 13h6`, `t.accText`). Max 3 photos.
5. **Parts used · from van stock**: list card with rows (padding `10 10 10 14`):
   * Name 14 strong / "{left} in van" 11 mute.
   * − button, qty (`700 16`; `t.accText` if > 0, else mute), + button.
   * Qty is clamped to 0..stock. aria "One fewer {part}" / "One more {part}".

   | Part | Van stock | Initial qty |
   |---|---|---|
   | Cabinet fan 92 mm | 3 | 1 |
   | Air filter | 1 | 0 |
   | Temp sensor NTC | 4 | 0 |

6. **Root cause**: single-select pills. Selected: border/bg `t.text`, text `t.bg`. Options: Fan failure, Loose connector, Firmware bug, Worn latch, Power supply, Water ingress, Other. Then a "Notes" textarea (3 rows), placeholder "What you found and what you changed".
7. **Bottom bar (working)**:
   * When anything is missing, a status row "Still needed:" + warn chips. The chips are "{k} checklist item(s)", "a photo" and "root cause", each shown only if missing.
   * When nothing is missing: "Goes to Vikram to verify. You can’t edit it after this." (12/600 mute).
   * Grid `1fr | 1.35fr`, height 54:
     * Secondary "`I.alert` Can’t fix it" (icon `t.warn`) opens the sheet.
     * "Mark resolved": disabled (`t.surf2`/mute) while blocked, otherwise primary with `I.check`.
8. **Can’t fix it sheet**:
   * Title "Can’t fix it?"
   * Sub "The job goes back to Vikram as On hold. Bay 4 stays locked for riders."
   * 2×2 reason radiogroup (min-height 86, padding 10, radius 16; selected border `t.accText` + bg `t.chip`, else `t.bg`). Each has a 30 r10 tone tile with icon 16, title 13 strong and sub 11 mute.

     | Key | Title | Sub | Icon | Tone |
     |---|---|---|---|---|
     | part | Needs a part | Not in my van | `I.box` | infoBg/info |
     | help | Needs help | Another engineer or specialist | `I.users` | chip/accText |
     | unsafe | Unsafe to continue | Manager alerted now | `I.alert` | badBg/bad |
     | other | Something else | Explain below | `I.dots` | surf2/mute |

   * "What did you find? (required)" textarea, 2 rows, placeholder "e.g. Fan seized, no spare 92 mm fan in van".
   * Button "Pick a reason" (disabled) until a reason is chosen, then "Send to Vikram" (primary). Sending sets `sent=true`.
9. **Bottom bar (sent / On hold)**:
   * Strip `t.warnBg` with a pause icon (`M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM10 9v6M14 9v6`): "On hold · sent to Vikram" / "{reason title} · Bay 4 stays locked".
   * Grid: "Resume repair" (secondary, sets sent=false) and "Back to My jobs" (primary link).
10. **Resolved overlay** (after Mark resolved; full screen, scrollable, padding `54 20 30`):
    * 76 r24 `t.acc` check. "WO-1042 resolved" (22). "Sent to Vikram to verify · 10:05 · read-only now".
    * Summary card rows:
      * Checklist — 5 of 5 done
      * Photos — {count or 1}
      * Parts used — e.g. "Cabinet fan 92 mm × 1" (or "None")
      * Root cause — {cause or —}
      * Time on job — 32 min
    * Lock note (`t.surf2`, `I.lock`): "Bay 4 stays locked until Vikram closes it and Sneha confirms."
    * Primary "Back to My jobs".

### 4.20 SE 04 Battery inspection — `SEInspectLight`

Scroll padding `54 20 130`, gap 16.

1. Header: back (→ SEJobs) + H1 "Battery inspection" (`700 22`).
2. **Hero** (radius 28, padding 16, grid `104 | 1fr`):
   * SOH ring 104 (r50, stroke 8, track `t.hTint`, arc `t.hRing` round cap, dasharray 314.2, offset 34.6 = 89%, animated).
   * Center: "89" (`700 26`) + "%" (13), "SOH" (11 `t.hMute`).
   * Right: "PK-127 · Exicom" (18) / "Station1 · C1 · Bay 4".
   * Buttons (height 40, radius 12, 13/700): "`I.scan` Scan" (`#C8F560` bg, `#0A0C0F`) and "Pick pack" (`t.hTint`). Neither is wired.
3. **Metrics grid** 4×2 (gap 8). Tiles: padding 10×8, radius 16, value `700 15`, label 11 mute. Out-of-range tiles use bg `t.badBg`, border `t.bad`, value `t.bad`.
   * SOC 72%
   * SOH 89%
   * Voltage 51.8 V
   * Current 0.0 A
   * **Max cell 61 °C** (out of range)
   * **Cell delta 85 mV** (out of range)
   * Insulation >500 MΩ
   * Cycles 812
4. **Active fault strip** (`t.badBg`, padding 12×14, radius 18): `I.alert` (`t.bad`) + "**BMS_E12** Cell over-temperature · active".
5. **Verdict** (overline). 2×2 radio (height 52, radius 16; selected border `t.text` + bg `t.surf2`). Each has a dot + label 14/700:
   * OK (`t.accText`)
   * Needs maintenance (`t.warn`, default)
   * Damaged (`t.bad`)
   * Unsafe (`t.bad`)

   If the verdict ≠ OK, show: "This flags PK-127 for the Inventory Manager. It’s pulled from rider swaps until they clear it." (13 mute).
6. **Evidence** grid `80 | 1fr`:
   * Add-photo dashed tile (height 92).
   * "Findings" textarea (height 68), placeholder "Swelling, smell, damage…".
7. **Bottom bar**: primary "Record inspection" → SEJobs.

### 4.21 SE 05 History — `SEHistoryLight`

Scroll padding `54 20 120`, gap 16. Nav: History active.

1. "Last 30 days" / H1 "History".
2. **Hero** (radius 28, padding 18, gap 16):
   * Stats (3 columns, `700 26`): **26** Completed (`t.hAcc`), **1 h 12** Avg repair, **1** Reopened (labels 12 `t.hMute`).
   * Bar chart (height 56, gap 5, radius 4, grow-from-bottom). Bar heights are (8 + n·15) px for n = `[1,2,0,1,3,1,2,1,0,2,1,3,2,1,2]`. The last bar is `t.hRing`; the others are `t.hBar`.
3. **Past jobs** (overline). List card, rows link to SEJob. Each row: title 15 (ellipsis) / "{id} · {where} · {when}" 12 mute; right side has a status chip and the time-to-repair (12 mute).

   | Title | ID | Where | When | Status (tone) | TTR |
   |---|---|---|---|---|---|
   | Door lock cycles slowly | WO-1036 | Station5 | Today | Awaiting verify (chip/accText) | 52 m |
   | Fan failure | WO-1029 | Station1 | Yesterday | Closed (surf2/mute) | 48 m |
   | Quarterly cabinet check | PM-0412 | Station3 | 23 Nov | Preventive (infoBg/info) | 1 h 30 m |
   | Worn latch, Bay 2 | WO-1019 | Station2 | 21 Nov | Reopened (warnBg/warn) | 1 h 40 m |
   | Loose DC connector | WO-1012 | Station5 | 19 Nov | Closed | 36 m |
   | Firmware bug, BMS reboot loop | WO-1004 | Station4 | 16 Nov | Closed | 2 h 10 m |

### 4.22 SE 06 Van stock — `SEVanStockLight` (behind SHOW_VAN_STOCK)

Scroll padding `54 20 200`, gap 16. Nav: 4 tabs, Van stock active.

1. "Van KL-07 BX 3318 · Kaloor depot" / H1 "Van stock".
2. Two tiles:
   * **{ok} Parts OK** (`t.surf`)
   * **{low} Low · 1 or fewer** (`t.warnBg`, value `t.warn`)
   * With the mock data that is 5 OK and 3 Low.
3. **Parts list** (rows padding 12×14): name 14 / SKU 11 mute; qty `700 18` right-aligned (width 28); badge (width 70, 11/700): "Low" (warnBg/warn) when qty ≤ 1, else "OK" (chip/accText).

   | Part | SKU | Qty |
   |---|---|---|
   | Cabinet fan 92 mm | FAN-092 | 2 |
   | Air filter | FLT-200 | 0 |
   | Temp sensor NTC | NTC-10K | 4 |
   | Door latch assembly | LCH-A3 | 1 |
   | Fuse 10 A | FUS-10A | 6 |
   | Output relay 40 A | RLY-40 | 1 |
   | DC connector pair | CON-DC2 | 5 |
   | BMS comms cable | CBL-CAN | 3 |

4. **Floating CTA** (absolute, bottom 104, sides 20, above the nav):
   * Before: primary "`I.truck` Restock {low} low parts from depot", shadow `0 12px 30px rgba(0,0,0,0.25)`.
   * After tapping: status pill (`t.surf`, 1px `t.accText` border, `t.accText` text) "✓ Restock requested · Kaloor depot".

### 4.23 SE 07 Account — `SEAccountLight`

Scroll padding `54 20 120`, gap 16. Nav: Account active.

1. H1 "Account".
2. **Hero** (radius 28, padding 18, gap 14):
   * 56 `#C8F560` "RN".
   * "Riya Nair" / "Service Engineer · Kochi region" / "98470 20002".
   * Skill pills (padding 5×10, radius 999, `t.hTint`, 12/600): BMS diagnostics, Cabinet electrical, Door locks, AC chargers.
3. **Details card** (padding 4×14; rows padding 12, 14px, bottom border except the last):
   * Reports to — Vikram
   * Stations — Station1 – Station5
   * Base — Kaloor depot
   * Shift — 08:00 – 17:00, Mon – Sat
4. **Notifications** (overline) + "Mark all read":

   | Title | When | Unread | Target |
   |---|---|---|---|
   | New job WO-1042: cell over-temperature at Station1 | 09:14 · High priority | ✓ | SEJob |
   | Vikram is verifying WO-1036 | 10:40 | ✓ | SEHistory |
   | WO-1029 closed, bay back in service | Yesterday | | SEHistory |

5. **Sign out** (full width, height 52, radius 16, `t.bad` text) → Sign in.

### 4.24 SE 08 Site visit · Station7 — `SESiteVisitLight`

Scroll padding `54 20 150`, gap 16. State:

* site checks `[✓, ✓, ✗, ✗, ✗]`
* cab 2, bat 20, chg 2
* photos 1

1. Header: back (→ SEJobs), "SV-0412 · Site visit", chip "In progress" (infoBg/info).
2. H1 "Inspect Station7 site" / "From Vikram · report what the site can take".
3. **Map card** (120 high).
   * Roads: `M-10 90 L120 60 L360 76` w12; `M100 -10 L140 140` w8; `M-10 24 L360 34` w5.
   * Site rect (180, 82, 60×30, rx7) in `t.chip`.
   * Pin: circle (210, 72) r11 `t.acc` with a bolt.
   * Below: "NH 66 service road, Edappally" / "GreenMile Fleet · asked for 2 cabinets" + "Navigate" button (height 42).
4. **Site checks** "{n} of 5" (rows min-height 50, padding 8×12, radius 14):
   1. Power supply rated for 2 cabinets
   2. Earthing pit tested
   3. Covered, ventilated enclosure
   4. Rider access and parking
   5. Network signal for telemetry
5. **What’s feasible here** card with 3 stepper rows (40×40 buttons, value 18 strong):
   * Cabinets: range 1–6, step 1.
   * Batteries: range 8–96, step 4.
   * AC chargers: range 0–4, step 1.
6. **Photos · {n}**: grid of 3. Photo tiles use placeholder colors `#7FA0B8` / `#9DB7A0` / `#B8A98F` with a `#E9E4D8` block. Add-photo tile uses camera icon `M4 8h3l2-3h6l2 3h3v11H4zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z`. Max 3.
7. **Bottom bar**:
   * Ready (5/5 checks and ≥1 photo): primary "Submit site report →".
   * Otherwise disabled, labelled "Finish the site checks" or "Add at least one photo".
8. **Done overlay**:
   * "Site report sent to Vikram"
   * "He reviews it and sends it to Admin for the stock check."
   * Rows:
     * Site checks — 5 of 5 passed
     * Feasible — "{cab} cabinets · {bat} batteries · {chg} chargers"
     * Photos — n
     * Sent — 22 Nov · 11:40
   * Primary "Back to My jobs".

### 4.25 SE 09 Installation and handover · Station7 — `SEInstallLight`

Scroll padding `54 20 150`, gap 16. Install checks start `[✓, ✓, ✓, ✗, ✗]`.

1. Header: back (→ SEJobs), "IN-0412 · Installation", chip (infoBg/info): "Installing", or "Ready to hand over" when 5/5.
2. H1 "Install Station7" / "Hardware delivered 30 Nov · TR-224".
3. **Kit tiles**: **2** Cabinets, **24** Batteries, **2** AC chargers.
4. **Install and test** "{n} of 5":
   1. Mount and anchor 2 cabinets
   2. Connect 3-phase power and earthing
   3. Commission cabinet controllers
   4. Load and scan 24 batteries
   5. Test swap on every bay
5. **Hand over to the Station Manager** card:
   * 44 `t.acc` "SP". "Sneha Pillai" / "GreenMile Fleet · +91 98470 10000".
   * Divider, then 3 items, each with a 22 circle: filled `t.acc` + check when install is ready, else `t.surf2` with an invisible tick.
     * Station Manager login created
     * App link sent by SMS
     * Station shown in her app
6. **Bottom bar**: primary "Send login and app to Sneha →" when 5/5; otherwise disabled "Finish install and test first".
7. **Done overlay**:
   * "Station7 handed over"
   * "Sneha has her login and the Station Manager app. Vikram and Admin are told the station is live."
   * Rows:
     * Station — Station7 · Edappally
     * Bays tested — 16 of 16
     * Station Manager — Sneha Pillai
     * Live from — 1 Dec · 16:20
   * Primary "Back to My jobs".

---
## 5. Lifecycles

### 5.1 Work order statuses (labels exactly as designed)

| Status | Shown where | Tone (bg / fg) | Meaning |
|---|---|---|---|
| **Unassigned** | SM lists, WO header, Home | `t.badBg` / `t.bad` | Created, no engineer. SM progress "Step 1 of 8 · New". |
| **New** | SE job chip, SE job detail step 0, decline copy ("back to New") | `t.badBg` / `t.bad` | Same state seen by the engineer: assigned to me, not yet accepted. Also the SM label for a declined WO going back to the queue. |
| **Assigned** | SM lists, WO header, assign success chip | `t.infoBg` / `t.info` | Engineer picked. SM sees the sub-badge "Waiting to accept". "Step 2 of 8 · Assigned". |
| **Accepted** | SE job chip / detail | `t.infoBg` / `t.info` | Engineer accepted. SM sub-filter groups it under Assigned. |
| **En route** | SM list (WO-1040), SE detail | `t.infoBg` / `t.info` | Engineer started travel. |
| **On site** | SE detail step 3 | `t.infoBg` / `t.info` | Engineer arrived. Only seen on the SE side. |
| **Repairing** | SM list (WO-1035), SE repair header | `t.warnBg` / `t.warn` | Repair started. |
| **On hold** | SM list/detail (WO-1044), SE repair after "Can’t fix it" | `t.warnBg` / `t.warn` | Engineer can’t fix it and gave a reason. SM progress "Step 6 of 8 · On hold" (6th bar `t.warn`). Grouped under Repairing. |
| **Escalated** | SM lists, Home, WO banner, notifications | `t.badBg` / `t.bad` | Sent to the Super Admin (Kiran Das). "Stays open until he decides." |
| **Reopened** | SM list (WO-1033), SE history (WO-1019) | `t.warnBg` / `t.warn` | SM rejected the fix during verify and the job went back to the same engineer. Grouped under Assigned. |
| **Resolved** | SM "To verify", Verify headers | `t.chip` / `t.accText` | Engineer marked it resolved. The job is read-only for the engineer. |
| **Awaiting verify** | SE history / counters | `t.chip` / `t.accText` | SE-side label for Resolved. |
| **Closed** | SM Closed tab, SE history | `t.surf2` / `t.mute` | SM approved the fix. The bay goes back to riders only after the Station Manager confirms (A13). |
| **Preventive** | SE history (PM-0412) | `t.infoBg` / `t.info` | Planned-maintenance job type, not a status in the WO flow. |

SM 8-step progress bar labels. Only steps 1, 2 and 6 are labelled in the mocks; the full order below is **inferred**:

1. New
2. Assigned
3. Accepted
4. En route
5. On site
6. Repairing / On hold
7. Resolved
8. Closed

The right-hand caption is always "Closed".

SE 5-step progress: Accept → Travel → Arrive → Repair → Resolve.

Sub-filter grouping used by SM Work orders and Home counts:

* Unassigned = {Unassigned}
* Assigned = {Assigned, Accepted, En route, Reopened}
* Repairing = {Repairing, On hold}
* Escalated = {Escalated}

Main tabs:

* Open = everything not Resolved or Closed
* To verify = Resolved
* Closed = Closed
* All

Home counts: 9 open = 3 Unassigned + 3 Assigned + 2 Repairing + 1 Escalated. "2 resolved, waiting for you" is not part of the 9.

### 5.2 Transitions

| From → To | Trigger (who, where) | Required input | What the other party sees |
|---|---|---|---|
| (none) → Unassigned | **System** BMS auto-alert ("Raised by BMS auto-alert · 09:12"), **SM** "Create and lock out" (New WO), or **SM** "Create work order" from Issue review | Station, asset, fault type, priority; notes optional | Bay is locked for riders immediately ("Bay locked out for riders · System"). Created screen. |
| Unassigned → Assigned | **SM**: Assign screen "Assign {First}" or WO detail "Assign {First}" | Engineer (Off shift is disabled) | **SE**: notification "New job WO-1042…", a "New job from Vikram" bottom sheet, and a card in Today’s jobs with status **New** and the main action "Accept". **SM**: "Waiting to accept", timeline "Assigned to … · Vikram". |
| Assigned → Unassigned ("back to New") | **SE**: Job detail "Decline" (only at step 0) or "Decline…" on the new-job sheet | Reason (required) | **SM**: notification "Joseph declined WO-1047 · “Van has no CAN cable” · back to New" (warn, `I.x`). |
| Assigned → Accepted | **SE**: "Accept job" (or "View and accept") | — | **SM**: notification "Riya accepted WO-1042 · On her way to Station1" (info). Opens WorkOrderAssigned. |
| Accepted → En route | **SE**: "Start travel" | — | SM list shows "En route". |
| En route → On site | **SE**: "I’ve arrived" | — | — |
| On site → Repairing | **SE**: "Start repair" | — | Timeline "Repair started · {engineer}". |
| (during repair) | **SE**: "Ask Sneha" (door) | — | **Station Manager**: request to open the bay door remotely. The SE strip turns into "Door opened by Sneha … acknowledged". |
| Repairing → On hold | **SE**: "Can’t fix it" → "Send to Vikram" | Reason (Needs a part / Needs help / Unsafe to continue / Something else) + "What did you find?" (required) | **SM**: notification "Anil can’t fix WO-1044 · on hold" (warn). WO detail shows "Engineer can’t fix it" with the quote. Home "Needs you now" shows "Anil needs a part" with a Review action. "Unsafe to continue" also alerts the manager immediately ("Manager alerted now"). Bay stays locked. |
| On hold → Repairing | **SE**: "Resume repair" | — | — |
| On hold (part) | **SM**: "Order part" | — | Strip "Fan requested from depot · Anil notified". Timeline "Fan requested from depot · Vikram". The button changes to the disabled "Part ordered". |
| Assigned / On hold → Assigned (other engineer) | **SM**: Reassign sheet | New engineer (different from the current one; Off shift disabled) | The old engineer "is told the job has moved". The new engineer gets it in My jobs. Timeline "Reassigned from X to Y · 09:31". |
| Repairing → Resolved | **SE**: "Mark resolved" | 5/5 checklist, ≥1 photo, root cause. Parts and notes are optional. | **SM**: notification "Riya resolved WO-1042 · verify" (ok, `I.shield`). The WO moves to "To verify" and Home "N resolved, waiting for you". SE: read-only; History shows "Awaiting verify". |
| Resolved → Closed | **SM**: Verify, "Approve and close" | All 4 safety checks ticked | **Station Manager**: asked to confirm the bay works (A13; "Not fixed" is possible there). SM sees "Waiting for Sneha to confirm". SE notification "WO-1029 closed, bay back in service". |
| Resolved → Reopened | **SM**: Verify, "Reopen" → "Send back to Riya" | Reason radio | **SE**: the job appears at the top of My jobs as Reopened. Bay stays locked. |
| Any open → Escalated | **SM**: "Escalate" (WO detail unassigned/assigned/on-hold bars, Verify) | Reason (required) | **Super Admin** Kiran Das notified "and can take it over". The WO stays open. SM banner "Escalated to Super Admin". The system also prompts SM with "WO-1039 is overdue · escalate?" when the SLA is overdue. |
| Priority change | **SM**: Priority sheet | High / Medium / Low | The due time is recalculated from the raise time (SLA 4 / 8 / 24 h). |

Engineer availability:

* Self-set on SE My jobs: **Available** | **Off shift**.
* "On job" is set automatically while working a job.
* SM sees **Free** / **Busy** / **Off shift**. Off shift engineers cannot be picked. Off shift sub text example: "Back on shift at 14:00".

Bay lock rule: a bay locks when the issue is reported or the WO is created. It stays locked through Assigned, Repairing, On hold, Resolved and Reopened. It is returned to service only after SM closes **and** the Station Manager confirms.

### 5.3 Status tone mapping (one helper)

Use the `tone(k)` helper from the mocks:

| Tone | bg | fg |
|---|---|---|
| bad | `t.badBg` | `t.bad` |
| warn | `t.warnBg` | `t.warn` |
| info | `t.infoBg` | `t.info` |
| ok | `t.chip` | `t.accText` |
| mute (default) | `t.surf2` | `t.mute` |

Status → tone:

* Unassigned, Escalated, New → bad
* Assigned, Accepted, En route, On site, In progress, Installing, Ready to hand over, Preventive → info
* Repairing, On hold, Reopened → warn
* Resolved, Awaiting verify, Ready (issue) → ok
* Closed → mute
* Issue "Asked" → warn

### 5.4 Issue lifecycle (pre-work-order report from the Station Manager)

| State | Chip | How you get there |
|---|---|---|
| New | "New" (bad) | Station Manager reports a fault in her app (A1–A2). The bay locks. SM notification "New issue at Station1 · C1 · Bay 4 · cell over-temperature · from Sneha" (09:12, `I.temp`, bad). |
| Asked | "Asked" (warn) | SM "Ask Sneha a question" → sheet → "Send to Sneha". A bubble appears ("You · 09:14 · read") and the screen shows "Waiting for Sneha". Only one question round is mocked; the Ask button disappears after asking. |
| Ready | "Ready" (ok) | Sneha replies from her app. SM notification "Sneha replied · “Fan is silent” · 1 photo" (09:16). |
| Converted | — | SM "Create work order" (available in any state) → WO-1042 created (Created screen). |
| Returned | — | SM "Return to Sneha" with a reason (required). No WO is created. Sneha sees the reason and can report again. "Bay 4 stays locked until she reports it again." |

The issue carries:

* Reporter: name + role, station + area, requested priority.
* Asset: station · cabinet · bay, pack id + make, "locked for riders since".
* Readings: max cell temp, fault code, charge %.
* Photo and note.
* Conversation thread.

### 5.5 Workflow A (canvas page "Workflow A · Vikram and Riya")

| Step | Time | Actor / screen | What changes |
|---|---|---|---|
| A1–A2 | 09:12 | Sneha, Station Manager app | Reports the fault. The bay locks. |
| A3 | 09:14 | Vikram, **Notifications** | "New issue at Station1" at the top of the list. Opens Issue review. |
| A3 | 09:14 | Vikram, **Issue review** (`step=A3`) | Asks "Is the cabinet fan running?". Chip New → Asked. "Waiting for Sneha". |
| A4 | 09:16 | Vikram, **Issue review** (`step=A4`) | Sneha’s reply bubble "Fan is silent. Photo attached." Chip Ready. Ask button hidden. |
| A5 | 09:18 | Vikram, **Created** | "Create work order" → "WO-1042 created · Bay 4 is locked out", Priority High, due in 4 h, Engineer None yet. |
| A6 | 09:20 | Vikram, **Assign** | Picks Riya (BEST FIT, 1.2 km), "Assign Riya" → "Riya is on it". |
| A6 | 09:20 | Riya, **My jobs** (`step=A6`) | Bottom sheet "New job from Vikram · 09:20 … WO-1042 · High · due 13:18". Buttons "Decline…" / "View and accept". |
| A7–A9 | 09:21→ | Riya, **Job detail** | Accept job → Start travel → I’ve arrived. Chip New → Accepted → En route → On site. Vikram gets "Riya accepted WO-1042 · On her way to Station1" (09:21) and the WO shows Assigned/accepted. |
| A10–A11 | 09:34–10:05 | Riya, **Repairing** | "Ask Sneha" → "Door opened by Sneha · 09:34 · acknowledged". She completes the 5 checks, adds photos, parts "Cabinet fan 92 mm × 1" and root cause "Fan failure", then Mark resolved → "WO-1042 resolved · Sent to Vikram to verify · 10:05", time on job 32 min. |
| A12 | 10:20 | Vikram, **Verify WO-1042** | Notification "Riya resolved WO-1042 · verify" (10:05). He ticks 4 safety checks → Approve and close → "WO-1042 closed … Waiting for Sneha to confirm". |
| A12–A13 | — | Sneha, Station Manager app | Confirms the fix (or taps Not fixed). Bay 4 returns to service. |

Exception paths:

* **AX1 · Decline (Job detail → Decline).**
  * SE Job detail at step 0 → "Decline" → sheet "Decline this job?", "It goes back to Vikram as New.", reason required → "Decline job" → back to My jobs.
  * SM receives "Joseph declined WO-1047 · “Van has no CAN cable” · back to New". The WO is Unassigned again and appears under Unassigned.
* **AX2 · Can’t fix → On hold → Order part.**
  * SE Repairing → "Can’t fix it" → reason "Needs a part" + "Fan seized, no spare 92 mm fan in van" → "Send to Vikram".
  * SE bottom bar shows "On hold · sent to Vikram / Needs a part · Bay 4 stays locked" with "Resume repair" / "Back to My jobs".
  * SM receives "Anil can’t fix WO-1044 · on hold" and opens **WorkOrderHold**: "Engineer can’t fix it" card (Sent 11:05 · after 25 min on site; Bay 3 still locked; 3 of 5 checks done).
  * SM taps **Order part** → "Fan requested from depot · Anil notified". Alternatives: Reassign or Escalate.
* **AX4 · Escalate to Super Admin.**
  * SM WO detail → Escalate (icon button when unassigned, labelled button otherwise) → sheet with a required reason → "Escalate".
  * Red banner "Escalated to Super Admin · Kiran Das notified · just now · stays open until he decides".
  * From Verify: "Escalated to Super Admin · Kiran Das has been notified. WO-1042 stays open until he decides."
  * Trigger example: "WO-1039 is overdue · escalate?".

---

## 6. Station onboarding flow (Station7 · Edappally)

Request **SR-0412** from applicant **GreenMile Fleet**, "via tenant website":

* Applied 18 Nov.
* Location "NH 66 service road, Edappally".
* Asked for 2 cabinets / 24 batteries / 2 AC chargers.
* Notes "Covered parking, 24 h access".

8-stage tracker (`OnbAssignLight`, the canonical stage list):

| # | Stage | Actor | Screen |
|---|---|---|---|
| 1 | Requested on tenant website | Applicant | — |
| 2 | Approved by Admin | Kiran Das (Admin), 25 Nov | — |
| 3 | Site inspection | SM assigns (`OnbAssign stage=site`, "Step 3 of 8"), SE performs | `OnbAssignLight` → `SESiteVisitLight` (job **SV-0412**) |
| 4 | Site report · your review | SM | `OnboardingLight` (review + Approve and send to Admin / Reject this site) |
| 5 | Admin stock check | Admin | — |
| 6 | Hardware delivered | Logistics: **TR-224**, 30 Nov, 2 cabinets, 24 batteries, 2 chargers | — |
| 7 | Installation and handover | SM assigns (`OnbAssign stage=install`, "Step 7 of 8"), SE performs | `OnbAssignLight` → `SEInstallLight` (job **IN-0412**) |
| 8 | Station live | System | Live from 1 Dec · 16:20 |

SM assign-site-inspection step:

* Pick an engineer (Riya, BEST FIT) → "Send Riya to inspect".
* Done: "Riya has the site inspection", Job "Site visit · SV-0412".

SE site visit:

* 5 site checks. Feasible counts with steppers: cabinets 1–6, batteries 8–96 in steps of 4, chargers 0–4. At least 1 photo.
* "Submit site report" → "Site report sent to Vikram · He reviews it and sends it to Admin for the stock check." (Sent 22 Nov · 11:40).

SM review (`OnboardingLight`):

* Uses an older 5-stage model: Needs site visit engineer → Site visit in progress → **Stock verified, SM review** (YOU) → Waiting on Admin → Approved or rejected.
* Shows the Site visit report (Riya Nair · 22 Nov) and the Stock verification (Riya Nair · 24 Nov): 24 of 24 packs scanned, 2 of 2 cabinet serials matched, 1 pack flagged "Needs maintenance".
* Actions:
  * "Approve and send to Admin".
  * "Reject this site" (reason required; "The applicant sees your reason. This can’t be undone from the app.").
* Home and Work orders show it as "Step 9 of 12" with a 12-segment bar. **Inconsistent with the 8-stage model.** Pick one with product. The 8-stage list is the newer one: it has explicit SR/SV/IN ids and a stage-specific header.

SM assign installation:

* Pick an engineer (Riya, "Did the site inspection · 3.1 km") → "Assign installation to Riya".
* Done: "Riya has the installation", rows Job "Install and hand over", Hardware "2 cabinets · 24 packs · 2 chargers", Handover to "Sneha Pillai · Station Manager".

SE installation:

* 5 install/test checks.
* Handover card for Sneha Pillai (GreenMile Fleet · +91 98470 10000) with 3 auto-ticks once ready: login created, app link sent by SMS, station shown in her app.
* "Send login and app to Sneha" → "Station7 handed over … Vikram and Admin are told the station is live." Bays tested 16 of 16.

---

## 7. Domain model (inferred)

### 7.1 Entities

**User**
* `name`, `initials`, `role` ∈ {Service Manager, Service Engineer}
* `region` ("Kochi region"), `email` (`vikram@iceswap.in`), `phone` ("98470 20002")
* SM: `escalationContact` (Super Admin name/phone)
* SE: `reportsTo`, `stations` ("Station1 – Station5"), `base` (depot), `shift` ("08:00 – 17:00, Mon – Sat"), `skills[]`, `availability`

**Engineer** (as seen by SM)
* `initials`, `name`, `baseDepot` (Kaloor depot, Vyttila depot, Aluva depot), `phone`
* `status` ∈ {Free, Busy, Off shift}
* `distanceKm`, `etaMin`, `currentJob` (WO id + title + station), `backOnShiftAt`
* `openCount`, `closed30d`, `avgRepair`, `bestFit` flag

**Station**
* `name` ("StationN"), `area`, `region`
* `cabinets[]` (C1, C2), `acChargers[]` ("Charger 1", "Charger 2"; short form "AC1")
* Counts of live / locked / empty bays
* Region totals: 128 stations, 1,024 bays

**Cabinet**: `id` (C1/C2), 8 `bays`.

**Bay**
* `number` 1–8
* `pack` (PK-121…PK-128) or Empty
* `state` ∈ {live, locked, empty}, `socLevel`

**BatteryPack**
* `id` (PK-127), `make` (Exicom)
* `soc` 72%, `soh` 89%, `voltage` 51.8 V, `current` 0.0 A
* `maxCellTemp` 61 °C, `cellDelta` 85 mV, `insulation` >500 MΩ, `cycles` 812
* `activeFault` (BMS_E12 "Cell over-temperature")

**Issue**
* `reportedBy` (Station Manager), `station`, `asset`, `faultTitle`, `requestedPriority`
* `note`, `photos`, `readings` (61 °C max cell, BMS_E12 fault code, 72% charge)
* `messages[]` {author, text, time, read, attachments}
* `status` ∈ {New, Asked, Ready, Converted, Returned}, `returnReason`

**WorkOrder**
* `id` ("WO-1042"), `title` (fault), `status` (§5.1), `priority`
* `asset` (station · cabinet · bay, or station · charger)
* `raisedBy` ("BMS auto-alert" | SM | from issue), `raisedAt`, `dueAt` / SLA
* `engineer`, `timeline[]` {what, when, actor, tone}
* `hold` {reason key, finding text, sentAt, minutesOnSite}, `partRequested`
* `checklist[5]`, `photos[]`, `partsUsed[]` {part, qty}, `rootCause`, `notes`, `timeToRepair`
* `safetyChecks[4]`, `reopenReason`, `escalation` {reason, to, at}, `declineReason`
* `doorRequest` {requestedAt, openedBy, ackAt}
* `bayLocked` flag

**PreventiveJob**: "PM-0412" "Quarterly cabinet check".

**Inspection**
* `pack`, `metrics`, `verdict`, `photos`, `findings`
* A verdict other than OK flags the pack for the Inventory Manager and pulls it from swaps.

**OnboardingRequest** ("SR-0412")
* `applicant` (GreenMile Fleet), `stationName` (Station7), `area`, `location`
* `requested` {cabinets 2, batteries 24, chargers 2}, `notes`, `stage`
* `siteVisit` (SV-0412): checks[5], feasible counts, photos, sentAt
* `stockVerification`: packs scanned, serials matched, packs flagged
* `delivery` (TR-224)
* `installation` (IN-0412): checks[5], handover items[3], liveFrom

**Van**: `reg` "KL-07 BX 3318", `depot`, `parts[]` {name, sku, qty, low = qty ≤ 1}, restock request.

**Notification**
* `type` ∈ {issue, wo, esc}
* `title`, `subtitle`, `time`, `icon`, `tone`, `unread`, `target`

### 7.2 Enums and lists (verbatim)

* **Priority:** High (SLA 4 h, `t.bad`), Medium (8 h, `t.warn`), Low (24 h, `t.mute`).
* **Fault type** (create form): Cell over-temperature, Door lock fault, Comms loss, Pack not detected, Charger no output, Other.
* **WO titles seen:** Cell over-temperature, Comms loss on bay, Door lock cycles slowly, Door lock won’t release, Pack not detected, Fan noise, high cabinet temp, Charger no output, Fan failure, Loose DC connector, Worn latch, Bay 2, Firmware bug, BMS reboot loop, Quarterly cabinet check.
* **Root cause:** Fan failure, Loose connector, Firmware bug, Worn latch, Power supply, Water ingress, Other.
* **Can’t-fix reason:** Needs a part ("Not in my van"), Needs help ("Another engineer or specialist"), Unsafe to continue ("Manager alerted now"), Something else ("Explain below").
* **Reopen reason:** Still overheating in the charge test, Photos don’t show the new fan, Something else.
* **SE repair checklist:** Isolate the bay; Check fan and filter; Read the BMS log; Check charger output; Run a 10-minute charge test.
* **SM safety checks:** Insulation and earthing within limits; Temperatures normal under test charge; Door lock cycles 5 times; Engineer photos and notes reviewed (story wording: "Riya’s photos and notes reviewed", i.e. "{First}’s photos and notes reviewed").
* **Inspection verdict:** OK, Needs maintenance, Damaged, Unsafe.
* **Inspection metrics:** SOC, SOH, Voltage, Current, Max cell, Cell delta, Insulation, Cycles.
* **Site checks:** Power supply rated for 2 cabinets; Earthing pit tested; Covered, ventilated enclosure; Rider access and parking; Network signal for telemetry.
* **Install checks:** Mount and anchor 2 cabinets; Connect 3-phase power and earthing; Commission cabinet controllers; Load and scan 24 batteries; Test swap on every bay.
* **Handover items:** Station Manager login created; App link sent by SMS; Station shown in her app.
* **Engineer status (SM view):** Free, Busy, Off shift.
* **Engineer self status:** Available, Off shift (+ automatic "On job").
* **Engineer skills:** BMS diagnostics, Cabinet electrical, Door locks, AC chargers.
* **Parts (van stock):** see §4.22. Repair picker parts: Cabinet fan 92 mm, Air filter, Temp sensor NTC. Verify parts: Output relay 40 A × 1, Fuse 10 A × 2; Fan 92 mm × 1.
* **Station filters:** Needs attention, All, Healthy.
* **Notification filters:** All, Issues, Work orders, Escalations.
* **Work order tabs:** Open, To verify, Closed, All.
* **Sub-filters:** All open, Unassigned, Assigned, Repairing, Escalated.

### 7.3 Stations and areas

| Station | Area |
|---|---|
| Station1 | MG Road |
| Station2 | Kaloor Hub |
| Station3 | Vyttila Hub |
| Station4 | Kakkanad |
| Station5 | Aluva |
| Station7 | Edappally (onboarding) |
| Station12 | Palarivattom |
| Station27 | Fort Kochi |
| Station31 | Thrippunithura |
| Station44 | Kalamassery |
| Station58 | Panampilly Nagar |

### 7.4 People and phones

| Person | Role | Phone |
|---|---|---|
| Riya Nair | Engineer | 98470 20002 |
| Anil Kumar | Engineer | 98470 22871 |
| Joseph Mathew | Engineer | 98470 35560 |
| Sanjay P | Engineer | 98470 48802 |
| Rahul | Station host, Station1 | 98470 55120 |
| Sneha Pillai | Station Manager (Station7 handover) | +91 98470 10000 |

Dial strings are `tel:+91` followed by the digits.

### 7.5 Fault → icon map (`F`, verbatim) and helper

```js
const F = {'Cell over-temperature':'temp','Door lock fault':'lock','Door lock won’t release':'lock','Door lock cycles slowly':'lock','Comms loss':'signal','Comms loss on bay':'signal','Charger no output':'plug','Pack not detected':'battery','Fan failure':'fan','Fan noise, high cabinet temp':'fan','Loose connector':'link','Loose DC connector':'link','Firmware bug':'cpu','Firmware bug, BMS reboot loop':'cpu','Worn latch':'latch','Worn latch, Bay 2':'latch','Power supply':'power','Water ingress':'drop','Other':'dots','Quarterly cabinet check':'shield'};
const fi = (title) => I[F[title] || 'wrench'];
const tone = (k) => ({ bad:[t.badBg,t.bad], warn:[t.warnBg,t.warn], info:[t.infoBg,t.info], ok:[t.chip,t.accText], mute:[t.surf2,t.mute] })[k] || [t.surf2,t.mute];
```

---

## 8. Shared tokens and icons

### 8.1 Theme tokens `T` (full superset, verbatim from `IssueReviewLight` / `NotificationsLight` / `StationsLight` / `VerifyStoryLight`)

```js
const T = {
  dark:{bg:'#0A0C0F',surf:'#14171C',surf2:'#1D2128',line:'rgba(255,255,255,0.08)',line2:'rgba(255,255,255,0.18)',text:'#F3F5F6',mute:'#9AA3AD',acc:'#C8F560',accText:'#C8F560',accLine:'rgba(200,245,96,0.4)',chip:'rgba(200,245,96,0.12)',warn:'#FFB547',warnBg:'rgba(255,181,71,0.12)',bad:'#FF7A6B',badBg:'rgba(255,122,107,0.12)',onBad:'#0A0C0F',info:'#8DBBFF',infoBg:'rgba(141,187,255,0.12)',hero:'#16191F',hText:'#F3F5F6',hMute:'#A3ABB4',hSub:'#C9CFD5',hTint:'rgba(255,255,255,0.07)',hRing:'#C8F560',hAcc:'#C8F560',hLine:'transparent',hBar:'rgba(255,255,255,0.16)',hSel:'#F3F5F6',hSelText:'#0A0C0F',hSelSh:'none',casing:'#C9CED3',seg:'#C8F560',emptySlot:'rgba(255,255,255,0.30)',doorC:'rgba(255,255,255,0.10)',bar:'rgba(20,23,28,0.9)',scrim:'rgba(0,0,0,0.55)',map:'#101317',road:'#22272F',glow:'rgba(200,245,96,0.14)'},
  light:{bg:'#EDEFEA',surf:'#FFFFFF',surf2:'#E3E6E0',line:'rgba(10,12,15,0.09)',line2:'rgba(10,12,15,0.22)',text:'#0E1013',mute:'#56606B',acc:'#C8F560',accText:'#4A6A00',accLine:'rgba(74,106,0,0.45)',chip:'rgba(74,106,0,0.10)',warn:'#9A5B00',warnBg:'rgba(154,91,0,0.10)',bad:'#B3261E',badBg:'rgba(179,38,30,0.09)',onBad:'#FFFFFF',info:'#1F5FB8',infoBg:'rgba(31,95,184,0.09)',hero:'#FFFFFF',hText:'#0E1013',hMute:'#56606B',hSub:'#3E4650',hTint:'#EDEFEA',hRing:'#6E9A12',hAcc:'#4A6A00',hLine:'rgba(10,12,15,0.09)',hBar:'rgba(10,12,15,0.14)',hSel:'#FFFFFF',hSelText:'#0E1013',hSelSh:'0 1px 2px rgba(10,12,15,0.10), 0 4px 12px rgba(10,12,15,0.08)',casing:'#2A2F37',seg:'#9BCB2A',emptySlot:'rgba(10,12,15,0.30)',doorC:'rgba(10,12,15,0.12)',bar:'rgba(255,255,255,0.92)',scrim:'rgba(10,12,15,0.4)',map:'#E6E9E2',road:'#FFFFFF',glow:'rgba(200,245,96,0.45)'}
};
```

Token roles:

* **Backgrounds:** `bg` page; `surf` card; `surf2` sunken/neutral fill.
* **Borders:** `line` hairline; `line2` strong/dashed border.
* **Text:** `text`, `mute`.
* **Brand:** `acc` brand lime (fill, always with `#0A0C0F` content); `accText` lime/olive for text and icons on surfaces; `accLine` dashed accent border; `chip` accent tint.
* **Semantic:** `warn` / `warnBg`, `bad` / `badBg` / `onBad`, `info` / `infoBg`.
* **Hero card:** `hero`, `hText`, `hMute`, `hSub`, `hTint`, `hRing` (healthy/live green), `hAcc`, `hLine`, `hBar`.
* **Selected segment:** `hSel` / `hSelText` / `hSelSh`.
* **Chrome:** `bar` (translucent nav/bottom bar), `scrim`.
* **Maps:** `map`, `road`.
* **Glow:** `glow` (success / sign-in halo).
* **Unused in these screens:** `casing`, `seg`, `emptySlot`, `doorC` (likely the Station Manager app’s cabinet illustration).

Hard-coded colours outside the tokens:

* `#0A0C0F` is the content colour on `acc`.
* `#C8F560` is used directly for avatar fills and the Inspect Scan button.

Per-file differences: files only declare the subset they use. The values are identical, except:

* `bar`:
  * light `rgba(255,255,255,0.9)` / dark `rgba(20,23,28,0.88)` in WorkOrders, Team, Account, SEJobs, SEHistory, SEVanStock, SEAccount
  * `0.94` / `0.92` in SERepair, SEInspect
  * `0.92` / `0.9` elsewhere
* `line2`:
  * light `rgba(10,12,15,0.2)` / dark `rgba(255,255,255,0.16)` in Verify, Onboarding, OnbAssign, SESiteVisit, SEInstall
  * `0.25` / `0.2` in SERepair, SEInspect
  * `0.22` / `0.18` elsewhere
* `warnBg` dark is `rgba(255,181,71,0.10)` (instead of `0.12`) in NewWorkOrder, SEJob, OnbAssign, SESiteVisit, SEInstall.
* `MainLight` (sign-in) uses only `bg, surf, surf2, line, text, mute, acc, accText, glow`.
* `OnbAssign` / `SESiteVisit` / `SEInstall` fall back to light (not dark) for an unknown theme.

Recommendation: normalise to the superset above (`bar` 0.92 / 0.9, `line2` 0.22 / 0.18, `warnBg` 0.10 / 0.12).

Theme switching:

* Default is **light**. Dark is a full alternate palette.
* NewWorkOrder pills: selected = `acc` fill in light, but `text` fill with `bg` text in dark.
* SE status toggle: selected = white card + shadow in light, `hText` fill in dark.

### 8.2 Icon path dictionary `I` (verbatim; identical in all 7 files that declare it)

All icons are 24×24 viewBox, `fill="none"`, `stroke="currentColor"`, round caps and joins, stroke width as noted per use (usually 1.9–2.2).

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

The other files inline the same paths. Extra inline icons that are **not** in `I` (add them to the icon set):

| Name (suggested) | Path | Used in |
|---|---|---|
| `swap` | `M16 3l4 4-4 4M20 7H9M8 21l-4-4 4-4M4 17h11` | Reassign |
| `list` | `M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01` | "All" tab |
| `search` | `M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM21 21l-4.3-4.3` | Stations, New WO |
| `grid` | `M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z` | All stations card |
| `pinPlus` | `M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 7v5M9.5 9.5h5` | Onboarding card |
| `cameraPlus` | `M4 7h3l2-3h6l2 3h3v13H4zM12 10v6M9 13h6` | Add photo |
| `cameraAlt` | `M4 8h3l2-3h6l2 3h3v11H4zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z` | Site visit add photo |
| `image` | `M4 5h16v14H4zM4 15l4-4 4 4 3-3 5 5` | Photo thumbnails |
| `pause` | `M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM10 9v6M14 9v6` | On hold strip |
| `shieldPlain` | `M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z` | Onboarding note |
| `truckAlt` | `M3 7h13v10H3zM16 10h4l1 3v4h-5M7 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM18 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4z` | Hardware note |
| `arrowRight` | `M5 12h14M13 6l6 6-6 6` | CTAs |
| `spinner` | `M12 3a9 9 0 0 1 9 9` | Rotating, stroke 2.6 |
| `lockOpen-ish` | `M7 11V7a5 5 0 0 1 10 0v4M5 11h14v10H5z` | `I.lock` without keyhole |
| map bolt | `M263.5 53 L257 62 h5 l-1 6 l6.5 -9 h-5 z` | Map pin; filled `#0A0C0F` |

The Sign-in logo uses `I.bolt` **filled**.

---

## 9. Data inconsistencies to resolve with product (do not copy blindly)

* **WO-1042 due time** differs by screen:
  * "2 h 10 m" (Home, Work orders, Assign, WO detail)
  * "Due in 4 h" (Created, a fresh SLA)
  * "Due in 3 h 40 m" (SE My jobs)
  * "due 13:18" (new-job sheet, = 09:18 + 4 h)
  * Compute from `raisedAt + SLA`.
* **WO-1042 origin:** the SM WO detail timeline says "Raised by BMS auto-alert · 09:12" and "Work order raised: BMS_E12…", but Workflow A says Sneha’s issue was converted at 09:18. The SE job says "Reported BMS auto-alert · 09:12". Decide whether WOs record "from issue by Sneha" or "BMS auto-alert".
* **New-job sheet** says "Sneha: “Fan is silent” · 2 photos", while the issue reply says 1 photo.
* **SE notification time:** "New job WO-1042 … 09:14" in SE Account, but it was assigned at 09:20.
* **Onboarding step count:** "Step 9 of 12" with a 5-stage list (OnboardingLight, Home, WorkOrders) vs the 8-stage list "Step 3/7 of 8" (OnbAssignLight).
* **Stations count:** SM Account shows "9 Stations" but the region has 128.
* **Escalation contact** on SM Account is a literal placeholder "[Name] · [Phone]". Elsewhere it is Kiran Das.
* **Verify approve:** `VerifyLight` routes to WorkOrders on Approve, Reopen and Escalate (no sheets). `VerifyStoryLight` has the full sheets and results. Build the VerifyStory behaviour for both.
* **Mock-only controls** (do not ship):
  * "Mock: Sneha replies" button in Issue review.
  * Unwired Scan / Pick pack, Load more and "Search all 128".
* **Stray leftover block** in `WorkOrderLight.dc.html` (see §2.3).
