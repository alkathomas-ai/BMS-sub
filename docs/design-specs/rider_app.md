# SnapGo Rider — Implementation Spec (from HTML design mockups)

Source: `design/artifacts/rider_app/*.dc.html` (+ `canvas.json`). Android phone frames, **390 × 844 px**, board corner radius 44. All sizes below are in logical px (map 1:1 to Flutter logical pixels). This document is self-contained: developers should not need to open the HTML.

Conventions used in this doc:

- `t.xxx` = theme token (see §5). Hard-coded colours are given as hex (e.g. `#C8F560`, `#0A0C0F`) — keep them hard-coded; they do **not** change with theme.
- Font is **Urbanist** everywhere (Google Fonts weights loaded: 400, 500, 600, 700, 800 normal; 700, 800 italic; some places request italic 900 which falls back to italic 800). Fallback `system-ui, sans-serif`.
- "fs 13/600" = font-size 13, weight 600. "lh" = line-height. "ls" = letter-spacing (em values: multiply by font-size).
- Icons are 24×24 viewBox stroke icons (`fill none, stroke currentColor, round caps/joins`) unless noted "filled". Icon keys refer to the icon dictionary in §5.3.
- `Cards`: unless stated, a "card" = background `t.surf`, 1px border `t.line`.
- Screen padding: most screens use `padding: 54 20 28` (top, sides, bottom) or `54 20 0` for tab screens (the floating nav overlays the bottom).
- Entry animation `fu` ("fade-up"): opacity 0→1 and translateY 18→0, 0.9 s, `cubic-bezier(.16,1,.3,1)`; stagger classes d1…d6 = 0.08 s steps (d1 .08, d2 .16, d3 .24, d4 .32, d5 .40, d6 .48). Swap-flow screens use 0.8 s duration.

---

## 1. Screen inventory

| # | Board title (canvas.json) | Light file (source of truth) | Dark counterpart (not downloaded) | Purpose |
|---|---|---|---|---|
| 00 | 00 Splash | `SplashLight.dc.html` | `Splash.dc.html` | Brand splash / onboarding hero with "Get started" and "Log in". |
| 01 | 01 Sign in | `MainLight.dc.html` | `Main.dc.html` | Phone number + 6-digit OTP sign-in. |
| 03 | 03 Home | `HomeLight.dc.html` (+ `Home.dc.html` = dark) | `Home.dc.html` | Dashboard: vehicle hero, battery SoC ring, quick stats, best nearby swap station, quick actions, bottom nav. |
| 03a | 03a Battery details | `HomeBatteryLight.dc.html` | `HomeBattery.dc.html` | Home with a bottom sheet showing battery pack details. |
| 04 | 04 Stations | `StationsLight.dc.html` | `Stations.dc.html` | Map (top) + station list sheet with filter segmented control. |
| 04b | 04b Full-screen map | `StationsMapLight.dc.html` | `StationsMap.dc.html` | Full-screen map with search, filter chips, zoom controls and selected-station card. |
| 05 | 05 Station detail | `StationLight.dc.html` | `Station.dc.html` | Station info: distance/time/battery needed, cabinet bay grid with states, chargers, CTAs. |
| 06 | 06 Reservation | `ReserveLight.dc.html` | `Reserve.dc.html` | Active pack hold with 15-minute countdown ring. |
| 07a | 07a Swap · How it works | `SwapLight.dc.html` | `Swap.dc.html` | Swap intro (step 1 of 5) with animated explainer and the 5 steps list. |
| 07a2 | 07a2 Swap · Scan to unlock | `SwapScanLight.dc.html` | `SwapScan.dc.html` | QR scanner viewfinder + method selector (QR / Card / NFC / OTP). |
| 07b | 07b Swap · Checking | `SwapCheckingLight.dc.html` | `SwapChecking.dc.html` | Eligibility checklist in progress. |
| 07c | 07c Swap · Cabinet locked | `SwapLockedLight.dc.html` | `SwapLocked.dc.html` | Failure state: a check failed (unpaid dues). |
| 07d | 07d Swap · Verified | `SwapVerifiedLight.dc.html` | `SwapVerified.dc.html` | All checks passed; open the cabinet. |
| 07e | 07e Swap · Return pack | `SwapReturnLight.dc.html` | `SwapReturn.dc.html` | Return old pack into the lit bay. |
| 07f | 07f Swap · Checking pack | `SwapVerifyingPackLight.dc.html` | `SwapVerifyingPack.dc.html` | Cabinet reads returned pack. |
| 07g | 07g Swap · Take new pack | `SwapPickupLight.dc.html` | `SwapPickup.dc.html` | Take the charged pack from the lit bay. |
| 07h | 07h Swap · Fit pack | `SwapFitLight.dc.html` | `SwapFit.dc.html` | Instructions to fit the pack into the scooter. |
| 07i | 07i Swap · Receipt | `SwapReceiptLight.dc.html` | `SwapReceipt.dc.html` | Swap complete receipt + CO₂ saved. |
| 08 | 08 Wallet | `WalletLight.dc.html` | `Wallet.dc.html` | Balance card, plan, transactions. |
| 09 | 09 Activity & Impact | `ImpactLight.dc.html` | `Impact.dc.html` | CO₂ impact chart, milestone, activity history. Bottom-nav label "Activity". |
| 10 | 10 Support | `SupportLight.dc.html` | `Support.dc.html` | Call / call-back, report an issue, open ticket status. |
| 11 | 11 Account | `AccountLight.dc.html` | `Account.dc.html` | Profile, vehicle, plan, low-battery alerts, settings rows, sign out. |
| 11b | 11b Appearance sheet | `AccountThemeLight.dc.html` | `AccountTheme.dc.html` | Account with bottom sheet to pick Dark / Light / System. |
| 12 | 12 Charging session | `ChargingLight.dc.html` | `Charging.dc.html` | Live plug-in charging session at a station charger. |

(`Artboard-tvhj.dc.html` "Artboard 1" on Page 2 is an unrelated scratch board.)

Canvas notes: "SnapGo Rider — Dark" row (y=0) and "SnapGo Rider — Light" row (y=1264), plus "Swap flow — Dark/Light" rows for 07a2–07i.

Each file exposes a `theme` prop (`'dark' | 'light'`). The markup is identical between dark and light variants except where noted (Home: dark has extra scooter spotlight and rim-light glow, and a dark "hero" battery card — see §3.03).

### Image assets (blob ids in the mockups)

| Blob | Used on | Content | Bundled as (`apps/rider_app/assets/images/`) |
|---|---|---|---|
| `/_blob/8e01e438a9a11b5911347b99607f5734` | Splash (48×48 r14), Wallet card (24×24 r7) | SnapGo app logo | `snapgo_logo.png` |
| `/_blob/0b2f86d6b1ca15f9af0374f538be589c` | Splash | SnapGo S1 scooter, side view (340×252) | `splash_vehicle.png` |
| `/_blob/89e789d0fe75943b187ee1523ddf46df` | Home, Battery details | SnapGo S1 scooter (hero) | `home_vehicle.png` |
| `/_blob/a264cde08f0619f1992ae01bd141b3ec` | Account | SnapGo S1, rear three-quarter view | `account_vehicle.png` |
| `/_blob/85ecc5e935733b268d717daadcc7d0cd` | Swap receipt | SnapGo S1 from the front | `swap_receipt_vehicle.png` |
| `/_blob/e8556183fd8649181b874bc18b733a37` | Swap fit | Open seat showing battery bay with pack and lime handle | `swap_fit_pack.png` |
| `/_blob/9d38423d4662fdad7be4e23061e68178` | Charging | Charging port on the scooter | not supplied yet |

---

## 2. Navigation

### 2.1 Bottom navigation bar (floating pill)

Order, labels, icon keys, destinations:

| idx | Label | Icon key | Destination |
|---|---|---|---|
| 0 | Home | `home` | 03 Home |
| 1 | Stations | `pin` | 04 Stations |
| 2 | Activity | `activity` | 09 Activity & Impact |
| 3 | Wallet | `wallet` | 08 Wallet |
| 4 | Support | `headset` | 10 Support |

Shown on: **Home (active 0), Battery details (active 0, under the sheet scrim), Stations (active 1), Activity & Impact (active 2), Wallet (active 3), Support (active 4)**.
Not shown on: Splash, Sign in, Full-screen map, Station detail, Reservation, all Swap flow screens, Account, Appearance sheet, Charging.

Layout: `position absolute; left 16; right 16; bottom 24; height 68; radius 26; bg t.bar; border 1px t.line; shadow 0 20 40 rgba(0,0,0,0.18); backdrop blur 18; padding 0 10; row, space-between, center`.
Each tab: height 48, min-width 48, radius 18, centred row, gap 8, fs 13/600. Icon 21×21, stroke 1.9.
- Active: bg `t.acc` (#C8F560), fg `#0A0C0F`, horizontal padding 16, shows icon + label text.
- Inactive: transparent, fg `t.mute`, padding 0, icon only (label used as accessibility label).

### 2.2 Link / button map (every interactive element)

**00 Splash**: "Get started" → 01 Sign in. "Log in" (inline link) → 01 Sign in.

**01 Sign in**: Back (chevron-left) → 00 Splash. "Need help?" → 10 Support. "Verify & continue" → 03 Home.

**03 Home**
- Avatar "AK" → 11 Account.
- Bell (notifications, 3 unread) → 10 Support.
- "SnapGo S1 ⌄" button = switch vehicle (no destination; would open a vehicle picker).
- Whole vehicle hero card (full-bleed overlay link) → 03a Battery details.
- Stat tiles: information only (no links) — navigation lives in the quick actions and the bottom tabs. *(Changed from the artifact, where each tile linked to Stations / Impact / Wallet.)*
- "See all 3 ›" → 04 Stations.
- Nearby card "Navigate" → 05 Station detail; "Reserve" → 06 Reservation.
- Quick actions: Reserve → 06 Reservation; Charge → 12 Charging; Scan → 07a Swap; Stations → 04 Stations.
- Bottom nav as §2.1.

**03a Battery details (sheet)**: scrim tap → 03 Home (close). Close (X) → 03 Home. "Edit" (alerts) → 11 Account. "Find a swap" → 04 Stations. Everything behind the scrim is the Home screen (not interactive while sheet open).

**04 Stations**
- Map pins (all 8) → 05 Station detail. Hover/focus on a pin reveals its tooltip card (name + packs ready) — on mobile treat as tap-to-preview / long-press.
- Expand (full-screen) button → 04b Full-screen map.
- Search field (placeholder "Search stations"), "Use my location" button (no destination).
- Filter segmented control (All / Swap / Charge / In range) — local filter.
- Station rows → 05 Station detail.
- Bottom nav.

**04b Full-screen map**: "Exit full-screen" → 04 Stations. Search ("Search area or station"). Filter chips (All/Swap/Charge/In range). Zoom in / Zoom out / Center on my location. Pins → 05 Station detail. Selected-station card: list icon ("Show list") → 04 Stations; "Navigate" → 05 Station detail; "Reserve pack" → 06 Reservation.

**05 Station detail**: Back → 04 Stations. Cabinet tabs C1 / C2 (local switch). "Charge here" → 12 Charging. "Reserve a pack →" → 06 Reservation.

**06 Reservation**: Back → 05 Station. Charger slot "Book" → 05 Station. "I'm at the station" → 07a Swap. "Navigate" → 05 Station. "Cancel hold" → 03 Home.

**07 Swap flow** — see §2.3.

**08 Wallet**: "+ Top up", "Pay dues", plan "Switch", "See all" — buttons with no destination in mock. Bottom nav.

**09 Activity & Impact**: Day/Week/Month segmented, Swaps/Reservations/Charging tabs, "Invoice ↓"/"Invoice" links — no destinations in mock. Bottom nav.

**10 Support**: Call button (`tel:`) — dials support. Call-back time radio group, "Request call back" button, issue tiles (6), ticket card — no destinations. Bottom nav.

**11 Account**: Back → 03 Home. Edit profile (pencil) — no destination. Vehicle card (chevron) — no destination. "Monthly plan … Switch" card → 08 Wallet. Low-battery alert chips (toggle). Rows: Appearance → 11b Appearance sheet; Notifications → 10 Support; Wallet and payments → 08 Wallet; Help and support → 10 Support. "Sign out" → 01 Sign in.

**11b Appearance sheet**: Close (X) → 11 Account. Option cards: Dark → dark theme variant of sheet; Light → light variant; System → stays (current theme). "Done" → 11 Account. (Scrim is not a link here.)

**12 Charging**: Back → 05 Station detail. Mode radio (Normal / Fast). Notify checkbox. "Stop charging" → 03 Home.

### 2.3 Swap flow sequence (07a → 07i)

Header on all swap screens: title "Swap at Kaloor Hub", right "Step N of 5", 5-segment progress bar. Step numbering:
Step 1 = 07a, 07a2 · Step 2 = 07b, 07c, 07d · Step 3 = 07e, 07f · Step 4 = 07g · Step 5 = 07h. Receipt (07i) has no header.

| From | Trigger | To |
|---|---|---|
| 06 Reservation | "I'm at the station" | 07a How it works |
| 03 Home | Quick action "Scan" | 07a How it works |
| 07a How it works | "Scan QR" (primary) or "Use card, NFC or OTP" (secondary) | 07a2 Scan to unlock |
| 07a How it works | Back | 06 Reservation |
| 07a2 Scan | Successful scan (mock: "Mock: Simulate scan" chip, or "Scan QR" button) | 07b Checking |
| 07a2 Scan | Back ("Back to how it works") | 07a |
| 07b Checking | Auto: all checks pass (mock chip "Mock: All checks pass") | 07d Verified |
| 07b Checking | Auto: a check fails (mock chip "Mock: Unpaid dues") | 07c Cabinet locked |
| 07b Checking | Back | 07a |
| 07c Locked | "Pay ₹455" | 08 Wallet (pay dues; cabinet would then unlock) |
| 07c Locked | "Back" button or header Back | 07a |
| 07d Verified | "Open the cabinet" | 07e Return pack |
| 07d Verified | "Cancel" | 03 Home |
| 07d Verified | Back | 07a |
| 07e Return | "I've returned my pack" (in production: cabinet detects pack) | 07f Checking pack |
| 07e Return | "Cancel swap" | 03 Home |
| 07f Checking pack | Auto when cabinet accepts pack (mock chip "Mock: Pack accepted, continue") | 07g Take new pack |
| 07g Pickup | "I've taken the new pack" | 07h Fit pack |
| 07h Fit | "Pack fitted, finish" | 07i Receipt |
| 07i Receipt | "Done" | 03 Home |
| 07i Receipt | "Invoice" | (self / invoice view) |
| 07i Receipt | CO₂ card "See your impact ›" | 09 Activity & Impact |

Timers / auto-advance in the mocks:
- No screen auto-navigates; transitions are driven by buttons and the dashed "Mock: …" chips, which stand in for real cabinet/back-end events. Treat 07b and 07f as **auto-advancing** loading states (the primary button on 07b is disabled and reads "Checking…"; 07f has no primary button).
- 07b checklist rows resolve sequentially (pop-in check badges at 0.20 s, 0.45 s, 0.70 s; "No unpaid dues" still "Checking…" with 3 bouncing dots; "Vehicle active" pending empty circle).
- 07i shows a "Swap complete" toast for 3.2 s (starts at 0.3 s, then fades out).
- 06 Reservation countdown: 1 s tick, starts at 14:32 (872 s) of a 15:00 (900 s) hold (mock wraps to 900 at 0). On expiry → booking released, marked "no-show".

Failure / edge states shown:
- **07c Cabinet locked** — "No unpaid dues" check fails with "₹455 unpaid dues"; red banner "Clear your dues to swap"; CTA "Pay ₹455" → Wallet.
- **Pack check failure (07f)** — NOT designed. Only the success path ("Mock: Pack accepted, continue") exists. Developers need a design for rejected pack (wrong pack, damaged, overheating). Ticket example in Support "Door did not open" and issue tiles ("Door did not open", "Wrong charge level", "Station offline", "Battery overheating") imply other failure categories.
- Cancel paths: 07d "Cancel", 07e "Cancel swap" → Home.
- Reservation: "Cancel hold"; late arrival → no-show (copy only).

---

## 3. Screens (top to bottom)

Shared header pattern A (sub-screens): row, space-between, center.
- Back button: 44×44, radius 14, bg `t.surf`, border 1 `t.line`, icon `chevronLeft` 18 stroke 2.2, colour `t.text`.

Shared "kicker" style: fs 11/600, ls 0.06em, UPPERCASE, colour `t.accText`.

### 3.00 Splash (`SplashLight`)

Root: bg `t.bg`, colour `t.text`, position-absolute layout (no flex). Tokens: Splash uses its own small token set (§5.2: `ghost, spot, btn, btnText, logoGo, rimLight`).

1. **Spotlight**: absolute left −40, top 110, 440×440 circle, radial gradient `t.spot` → transparent (light: white 0.9; dark: rgba(214,222,230,0.16)).
2. **Ghost wordmark**: "SNAPGO", absolute left 392, top 96, width 520, transform-origin 0 0, rotated 90° (vertical text running down the right edge, mostly off-screen), font 800 112/1, ls 0.04em, colour `t.ghost`. Animation `rise`: from translateY(60)+opacity 0 to rest, 1.2 s, delay .1 s.
3. **Logo row** (fu): absolute left 24, top 56, row gap 10: logo image 48×48 radius 14, shadow 0 4 12 rgba(0,0,0,0.22); wordmark "SNAP" + "GO" — italic 900 24/1, ls 0.01em; "GO" colour `t.logoGo` (light #4E9A12, dark #C8F560).
4. **Pedestal** SVG 340×70 at left 6, top 410: glow ellipse (cx170 cy34 rx160 ry30, radial lime #C8F560 0.55→0, pulsing `glowp` 3.2 s opacity .55↔1 scale 1↔1.06), base ellipse rx136 ry20 fill `t.ped` stroke `t.pedRim` 1.5, inner ring rx104 ry11 stroke #C8F560 opacity .55 width 1.5.
5. **Scooter image** 340×252 at left 6, top 196, `object-fit contain`, filter `t.rimLight` (dark only). Animations: `ride` slide in from translateX(−80) scale .94, 1.2 s delay .25 s; then `bob` infinite 2.2 s (translateY 0 → −12 at 40–60%), delay 1.5 s.
6. **Headline block** absolute left/right 24, top 530, column gap 12:
   - H1 (fu d1, delay .5 s): italic 800 40/1.04, ls −0.02em: "Ride further." line break, then "Swap in " (weight 500) + highlighted pill "seconds." (inline-block, padding 0 8, radius 10, bg #C8F560, colour #0A0C0F, with a white 45% shine bar sweeping left→right, 2.4 s infinite, delay 1.2 s).
   - Paragraph (fu d2): fs 15, lh 1.5, `t.mute`: "Find a station, hold a charged pack and swap it in under a minute."
7. **Bottom CTA block** absolute left/right 24, bottom 34, column gap 14:
   - "Get started" button (fu d3): height 58, radius 999 (pill), bg `t.btn` (light #0E1013, dark #F3F5F6), text `t.btnText`, fs 16/700, padding 0 6 0 24, label left + right circular 46×46 #C8F560 with `arrowRight` 18 stroke #0A0C0F 2.4.
   - (fu d4) centred fs 14 `t.mute`: "Already riding with us? " + link "Log in" (`t.text`, 700).
   - Splash stagger delays here: d1 .5 s, d2 .65 s, d3 .8 s, d4 .95 s.

### 3.01 Sign in (`MainLight`)

Root: padding 56 24 32, column gap 24, bg `t.bg`.

1. **Header** (fu): Back button (→ Splash) | "Need help?" pill: height 44, padding 0 14, radius 14, `t.surf` + border, fs 14/600, icon `headsetSmall` 16 stroke `t.accText` 2, gap 6.
2. **Battery illustration** height 230, centred:
   - 2 expanding halo rings: 180×180 circle border 1 `t.acc`, anim `halo` 2.6 s ease-out infinite (scale .8→1.6, opacity .6→0), second delayed 1.3 s.
   - Battery body (`float` 5 s: translateY −8 & rotate −2° at 50%): 116×188, radius 26, `t.surf`, border `t.line`, shadow 0 30 60 `t.glow`, padding 14, column-reverse gap 7. Terminal cap: absolute top −9, left 38, 40×10, radius 5 5 0 0, `t.surf2`. 5 cells: height 22, radius 7, `t.acc`, each pulsing `cell` 1.6 s (opacity .25↔1) with delays 0, .2, .4, .6, .8 s.
3. **Title** (fu d1) column gap 8: H1 italic 800 34/1.05 ls −0.02em "Sign in to" ⏎ "start riding." (second line weight 500). Paragraph fs 15 lh 1.5 `t.mute`: "Sign in with your phone number. We’ll send a one-time code."
4. **Phone field** (fu d2) column gap 8:
   - Label fs 12/600 ls .06em uppercase `t.mute`: "Phone number".
   - Field: height 56, padding 0 16, radius 18, `t.surf` + border, row gap 12: "+91" (600) | 1×22 divider `t.line` | input value "98470 12345" (500 16, ls .04em, `t.text`) | check icon 20 stroke `t.accText` 2.2 (valid state).
5. **OTP** (fu d3) column gap 8:
   - Row: "One-time code" (label style) and right "Resend in 0:24" (no uppercase, weight 500, ls 0).
   - 6-column grid gap 8; each box height 52, radius 14, `t.surf`, border 1 `t.line`, digit 600 22. Values: "4", "7", "2", [active box: border 1.5 `t.accText`, blinking caret 2×22 `t.accText` (1 s steps)], [empty], [empty].
6. **CTA** (fu d4, margin-top auto): "Verify & continue" height 58, radius 20, bg `t.acc`, text #0A0C0F 16/600, gap 10, trailing `arrowRight` 18.

### 3.03 Home (`HomeLight`; dark = `Home.dc.html`)

Root: padding 54 20 0, column gap 14.

1. **Greeting header** (fu) row gap 12:
   - Avatar link 44×44 circle `t.surf2`, text "AK" 600 15.
   - Column (flex 1, gap 2): "Good evening" fs 13 `t.mute`; "Arjun" fs 17 bold.
   - Bell button 44×44, radius 14, `t.surf` + border, icon `bell` 20 stroke 1.9; unread dot absolute top 9 right 10, 8×8 circle `t.acc` with 2px border `t.surf`. A11y "Notifications, 3 unread".
2. **Vehicle hero card** (fu d1): height 200, radius 28, `t.surf` + border, clip.
   - Top row (absolute left 18, top 16, right 16, z3, space-between): "SnapGo S1" + `chevronDown` 16 (600 17) button (switch vehicle) | status pill "Parked": padding 7 12, radius 999, bg `t.acc`, text #0A0C0F 12/600, leading 6×6 dot #0A0C0F blinking (`dot` 1.4 s opacity 1↔.3).
   - Plate: absolute left 18, top 42, fs 12 `t.mute`, ls .04em: "KL-07 EV 2041".
   - Dark only: spotlight ellipse left 54, top 0, 240×190, radial `t.spot`→transparent.
   - Pedestal SVG 320×64 at left 14, top 126: glow ellipse (cx160 cy30 rx150 ry26, radial `t.acc` .55→0, pulsing `glowp` 3.2 s scale 1↔1.05), base rx128 ry18 fill `t.ped` stroke `t.pedRim` 1.5, ring rx96 ry10 stroke `t.acc` opacity .5.
   - Scooter image: light = left 103, top 18, 142×144; dark = left 96, top 2, 156×158 with `t.rimLight` filter. `ride` in from translateX(70), 1.2 s, delay .2 s; `bob` light 2.2 s −12 px / dark 4 s −5 px, delay 1.4 s.
   - Page dots (bottom 10, centred, gap 5): active 16×5 radius 3 `t.text`; inactive 5×5 `t.surf2` (suggests swipeable multi-vehicle carousel).
   - Full-card invisible tap target (z2) → Battery details.
3. **Battery + stats row** (fu d2): grid columns 132 px | 1fr, gap 10.
   - **SoC card**: radius 22, padding 10, centred column gap 4. Light: bg `t.surf` + border, text `t.text`. Dark: bg `t.hero` (#16191F), text #F3F5F6, no border.
     - Ring 96×96 (viewBox 108, r 50, stroke 8, rotated −90°): track (light `t.surf2`, dark rgba(255,255,255,0.08)), progress #C8F560 round cap, dasharray 314.2, dashoffset 100.5 (=68%). Animates from 0 (`ring` 1.8 s, delay .4 s).
     - Centre: "68" + "%" (600 28/1, ls −0.04em; "%" 14) and "Good" fs 11/600 (light `t.accText`, dark #C8F560), margin-top 3.
     - Caption: "Pack PK-2041" fs 11, ls .04em (light `t.mute`, dark #A3ABB4).
   - **Stat tiles** (read-only status summary, not tappable): 2×2 grid gap 10; each tile: padding 10 12, radius 18, card, column centred gap 4. Value 600 18 (nowrap); label row fs 11 `t.mute` with 13 px icon stroke `t.accText` 2.2, gap 5. Values follow the vehicle in view.
     | Value | Label | Icon key | Source |
     |---|---|---|---|
     | 54 km | range | `road` | pack `rangeKm` |
     | 96% | health | `heart` | pack `healthPct` |
     | 2 h ago | last swap | `swap` | pack `lastSwapAt` ("None" if never swapped) |
     | ₹1,240 | wallet | `wallet` | wallet balance |

     *(The artifact's "14/mo swaps" tile was replaced by "last swap": time since the pack in the scooter was swapped in tells the rider whether a swap is due.)*
4. **Nearby swaps** (fu d3), full-bleed (margin 0 −20), column gap 8:
   - Header (padding 0 20): kicker "NEARBY SWAPS" (`t.accText`) | link "See all 3" fs 12/600 `t.mute` + `chevronRight` 14.
   - Stacked card deck (padding 0 20 10): two "peek" layers behind the card — layer 2: left/right 44, bottom 0, height 40, radius 0 0 18 18, `t.stack2`, border `t.line`; layer 1: left/right 32, bottom 5, height 40, radius 0 0 19 19, `t.stack1`, border `t.line`.
   - Front card: padding 12, radius 20, `t.surf`, border 1 colour = `t.accText` when best, column gap 10. When best: a 60×2 `t.acc` segment travels round the card's whole rounded border, on top of the 1px border (one lap every 5.2 s, linear, infinite). *(The artifact's bar crossed the top edge only.)*
     - Row gap 10: icon tile 36×36 radius 12 bg `t.acc` with filled `bolt` 16 #0A0C0F | name "Kaloor Hub" 600 15 (ellipsis) + "1.8 km · 6 min" fs 12 `t.mute` | badge "BEST" (padding 3 7, radius 6, bg `t.chip`, `t.accText`, 10/700, ls .04em).
     - Chips row gap 6, fs 12/600: [filled `bolt` 12 + "6"] (padding 5 8, radius 10, `t.surf2`), [`plug` 12 + "2"], then reach indicator: 6×6 dot + "Reachable" in `t.accText`.
     - Buttons grid 2 cols gap 8, height 38 radius 12, fs 13/600, gap 6: "Navigate" (`t.surf2`, icon `navigate` 14) | "Reserve" (bg `t.acc`, fg #0A0C0F, icon `bookmark` 14).
5. **Quick actions** (fu d4): row space-between, padding 0 2; each 64 wide column gap 6, label fs 11/500 `t.mute`; circle 52×52 `t.surf` + border, icon 21 stroke 1.9 colour `t.accText`.
   | Label | Icon | Dest |
   |---|---|---|
   | Reserve | `bookmark` | Reservation |
   | Charge | `plug` | Charging |
   | Scan | `scan` | Swap (07a) |
   | Stations | `map` | Stations |
6. **Bottom nav** (active Home).

Mock data object `nearby[0]`: `{ name:'Kaloor Hub', dist:'1.8 km · 6 min', packs:6, chg:2, reach:'Reachable', best:true, action:'Reserve' }`. "See all 3" implies 3 nearby stations (matches the Stations list).

### 3.03a Battery details sheet (`HomeBatteryLight`)

Underlying screen = Home (identical, light variant). Overlay:

- **Scrim**: full screen, z40, rgba(5,6,8,0.55), fade in .5 s delay .2 s; tap closes → Home.
- **Sheet**: absolute bottom 0, width 390, height 464, z41, radius 30 30 0 0, bg `t.sheet`, border-top `t.line`, padding 10 20 26, column space-between gap 12, shadow 0 −20 60 rgba(0,0,0,0.3). Slides up from 100% (.7 s, delay .3 s).
  1. Grab handle 40×5 radius 3 `t.surf2`, centred.
  2. Header row gap 16:
     - Battery glyph: cap 20×6 radius 3 3 0 0 `t.casing`; body 46×80, radius 10, border 3 `t.casing`, bg `t.surf`, padding 3, column-reverse gap 3, 5 cells `t.acc` with opacities [1, 1, 1, .45, 0] (bottom→top), each fading in (`cellin` .4 s) at .60/.72/.84/.96/1.08 s.
     - Column gap 3: H2 "Battery · Pack PK-2041" 13/700 `t.mute`; "68%" 800 38/1 ls −0.03em ("%" 19); "Good · about 54 km left" 13/700 `t.accText`; "Last swap today, 6:12 PM · Kaloor Hub" fs 12 `t.mute`.
     - Close: 36×36 radius 12 `t.surf2`, icon `close` 15 stroke 2.4, aligned top.
  3. Metrics grid 2×2 gap 8. Tile: padding 10 12, radius 16, bg `t.surf2s`, border `t.line`, row gap 10: icon tile 32×32 radius 10 bg `t.chip`, icon 16 stroke `t.accText` 2.2 | column gap 3: label 11/600 `t.mute`, value 800 17/1, optional bar (height 4 radius 2 track `t.surf2`, fill `t.acc`).
     | Label | Value | Icon | Bar |
     |---|---|---|---|
     | Health · Good | 96% | `heart` | 96% |
     | Temperature · Normal | 31 °C | `thermometer` | — |
     | Capacity | 2.4 kWh | `bolt` | — |
     | Charge cycles | 214 / 1,500 ("/ 1,500" 11/600 `t.mute`) | `history` | 14% |
  4. Alerts row gap 8, fs 12 `t.mute`: `bell` 15 stroke `t.accText` | "Low-battery alerts at 25%, 15% and 10%" (flex 1) | link "Edit" 700 `t.accText` → Account.
  5. CTA "Find a swap": height 52, radius 18, `t.acc`, #0A0C0F 15/700, icon `swap` 16, gap 8 → Stations.

### 3.04 Stations (`StationsLight`)

Root: column, no padding, bg `t.bg`.

**A. Map area** (height 476, bg `t.map`, clipped). Stylised vector map of Kochi (Ernakulam). In Flutter, implement with a real map SDK styled with these tokens; the mock layers are:
- Water body on the left edge (`t.water`) with label "Vembanad Lake" (italic 600 10, ls .06em, `t.waterLabel`, rotated −90°).
- Parks `t.park`, building blocks `t.block` (radius 2).
- Roads: casing `t.roadCase` (5 px minor / 9 px arterial / 12 px highway) under fill `t.roadMajor` (3.6 / 7.5 / 10 px).
- Labels have a 3 px halo stroke in `t.map`:
  - Metro stations (5 px circle `t.metroLabel` with white "M" glyph; label 600 10 `t.metroLabel`): Edapally, Palarivattom, Kaloor, Town Hall, M.G. Road.
  - Areas (700 10, `t.areaLabel`): Edappally, Ernakulam North, Kadavanthra, Ernakulam South, Vyttila.
  - Roads (600 8.5, `t.roadLabel`, rotated along road): M.G. Road, Marine Drive, Banerji Rd, NH 66, Kaloor–Kadavanthra Rd, S.A. Road.
  - POIs (600 10, `t.poiLabel`): JLN Stadium, Rajendra Maidan, Changampuzha Park.
- **Route** from user to best station: polyline (150,262)→(170,258)→(174,230)→(182,198)→(210,190), stroke #C8F560 width 5, round; draws in (dashoffset anim 1.6 s, delay .4 s).
- **User location** at (150,262): 16×16 white dot with 4 px #0E1013 border; pulse 44 px rgba(200,245,96,0.55) scale .4→2.6 fade, 2.2 s infinite.
- **ETA bubble** at (186,236): "6 min", padding 5 10, radius 12, #C8F560, #0A0C0F 700 12, shadow 0 6 14 rgba(120,170,0,0.3); drop-in animation (.8 s, delay .5 s, overshoot).
- **Station pins** (centre coords; tap → Station detail; hover/focus shows tooltip card above: padding 8 12, radius 14, bg `t.hubBg`, text `t.hubText`, shadow 0 10 28 rgba(10,12,15,0.16); name 700 13 + sub 11/600 `t.hubMute`; transitions opacity .2 s, translateY 6→0 .25 s):
  | Station | x,y | Pin style | Tooltip sub |
  |---|---|---|---|
  | Kaloor Hub (best) | 210,190 | 34 px #C8F560 circle, 4 px white border, shadow 0 4 10 rgba(0,0,0,0.15), filled `bolt` 11 #0A0C0F; static halo 52 px + pulsing halo 70 px rgba(200,245,96,0.45) | 6 packs ready |
  | Edappally Junction | 318,140 | 32 px circle `t.mkBg`, shadow 0 3 10 rgba(10,12,15,0.18), inner 20×20 radius 6 #C8F560 square with `bolt` 11 | 3 packs ready |
  | Palarivattom | 338,222 | same | 4 packs ready |
  | Kadavanthra | 258,338 | same | 2 packs ready |
  | M.G. Road | 104,372 | same | 5 packs ready |
  | Marine Drive | 74,282 | same | 3 packs ready |
  | Ernakulam South | 184,404 | same | 1 pack ready |
  | Vyttila Mobility Hub | 318,420 | charger-only: inner square **#FFB547** with `plug` 11 stroke #0A0C0F 2.6 | 2 chargers free |
- **Search row** (fu) absolute top 54, left/right 16, gap 10: search field (flex 1, height 50, radius 18, bg `t.bar`, border `t.line`, blur 18, shadow 0 10 30 rgba(0,0,0,0.15), padding 0 16, gap 10; `search` icon 18 stroke `t.mute`; placeholder "Search stations", 500 15) + "Use my location" button 50×50 radius 18 `t.bar` + border, icon `crosshair` 20.
- **Full-screen button** (fu d1): absolute left 16, top 384, 50×50 radius 18 `t.bar` + border, icon `expand` 20 → 04b.

**B. List sheet**: margin-top −28 (overlaps map), radius 30 30 0 0, bg `t.bg`, padding 12 16 0, column gap 14.
1. Grab handle 40×5 `t.surf2`.
2. **Filter segmented control** (fu d1, role radiogroup): 4 equal columns gap 2, padding 3, radius 14, track `t.track`. Segment: height 36, radius 11, fs 13, gap 5, icon 14 stroke 2.
   - Selected ("All"): bg `t.surf`, colour `t.text`, weight 700, shadow 0 1 2 rgba(10,12,15,0.08), 0 2 8 rgba(10,12,15,0.06).
   - Unselected: transparent, `t.mute`, weight 600.
   - Items: All (`filter`), Swap (`swap`), Charge (`plug`), In range (`pinSimple`).
3. **Station rows** (column gap 10; fu d2/d3/d4). Row: padding 14, radius 22, `t.surf`, border (best: `t.accText`; else `t.line`), row gap 14:
   - Icon tile 52×52 radius 16 (best: bg `t.acc`, filled bolt #0A0C0F; else `t.surf2`, bolt `t.text`), icon 22.
   - Middle column gap 4: name 15 bold (+ "BEST" badge padding 2 7, radius 6, `t.chip`/`t.accText` 10/700); distance fs 12 `t.mute`; reach "● Reachable" fs 12/600 coloured.
   - Right column (end-aligned, gap 4, fs 12 `t.mute`): "**6** packs" (number 600 18 `t.text`), "**2** chargers free".
   | Name | Distance | Reach (colour) | Packs | Chargers free | Best |
   |---|---|---|---|---|---|
   | Kaloor Hub | 1.8 km · 6 min | Reachable (`t.accText`) | 6 | 2 | yes |
   | Edappally Junction | 4.2 km · 12 min | Reachable (`t.accText`) | 3 | 0 | no |
   | Vyttila Mobility Hub | 9.6 km · 24 min | Tight (`t.warnText`) | 0 | 2 | no |
   (`t.critText` exists for an "Out of range" state, not shown.)
4. Bottom nav (active Stations) overlays the list.

### 3.04b Full-screen map (`StationsMapLight`)

Root bg `t.map`. Whole map layer zooms in on enter (`zoomin` scale 1.15→1, opacity .4→1, 1.2 s). Same map as 04 but scaled to fill 844 high (map transform translate(0,70) scale(1,1.2)), so pin y' = 70 + 1.2·y. Pin positions: Kaloor Hub (210,298), Edappally Junction (318,238), Palarivattom (338,336.4), Kadavanthra (258,475.6), M.G. Road (104,516.4), Marine Drive (74,408.4), Ernakulam South (184,554.8), Vyttila Mobility Hub (318,574). User dot (150,384.4); "6 min" bubble (186,353.2). Route draws 1.8 s delay .6 s.

Overlays:
1. **Top controls** (fade-down `fd`: translateY −16→0, .8 s, delay .2 s) absolute top 54, left/right 16, column gap 10:
   - Row gap 10: "Exit full-screen" 50×50 radius 18 `t.bar` + border, blur, icon `collapse` 20 | search field (as 04 but no shadow) placeholder "Search area or station".
   - Filter chips row gap 8: height 36, padding 0 12, radius 999, border `t.line`, fs 12/600, gap 6, icon 14 stroke 2.2, blur. Selected "All": bg `t.chipOn`, text `t.chipOnText`. Others: bg `t.bar`, text `t.text`. Items: All, Swap, Charge, In range (same icons as 04).
2. **Zoom stack** (fd) absolute right 16, top 380, radius 16, `t.bar` + border, blur, column: Zoom in (`plus` 18), 1 px divider `t.line`, Zoom out (`minus` 18), divider, Center on my location (`navigate` 18). Each 46×46.
3. **Selected-station card** (fu, delay .5 s, translateY 24) absolute left/right 16, bottom 28, padding 16, radius 28, bg `t.card`, text `t.cardText`, border `t.line`, shadow 0 30 60 rgba(0,0,0,0.25), column gap 14:
   - Row gap 12: 48×48 radius 16 #C8F560 tile with filled bolt 22 | "Kaloor Hub" 600 18, under it 6 px #C8F560 dot + "Open · Reachable" fs 12 `t.cardMute` | "Show list" 40×40 circle `t.cardTint` with `list` icon 18 → Stations.
   - Feature grid 4 cols gap 6: tile padding 9 6, radius 14, `t.cardTint`, column centred gap 5, icon 16 stroke `t.cardAcc` 2.2, value 600 14:
     `bolt` "6" · `plug` "2" · `pinSimple` "1.8km" · `clock` "6 min".
   - Buttons grid 1fr | 1.4fr gap 10, height 50 radius 16, fs 14/600, gap 8: "Navigate" (`t.cardTint`, `navigate` 16) → Station detail | "Reserve pack" (#C8F560, #0A0C0F, `bookmark` 16) → Reservation.

(The JS also defines an unused `pins` array: `pin(152,262,'6 · Kaloor Hub',best)`, `pin(298,202,3)`, `pin(288,538,'Charge')`, `pin(220,430,4)`, `pin(50,394,2)` with best style bg #C8F560 / shadow 0 10 24 rgba(200,245,96,0.4), else bg `t.pin`, fg `t.text`, border `t.line`, stem `t.mute`. Not rendered — ignore or use as an alternative "label pin" style.)

### 3.05 Station detail (`StationLight`)

Root: padding 54 20 28, column gap 16.

1. **Header** (fu): Back (→ Stations) | title column (flex 1, padding 0 12, gap 1): H1 "Kaloor Hub" 700 20/1.15 ls −0.02em; address "Stadium Link Road, Kaloor" fs 12 `t.mute` (ellipsis) | status pill "Open now": padding 7 12, radius 999, `t.chip` bg, `t.accText` 12/600, blinking 7 px dot `t.accText`.
2. **Trip stats** (fu d2): 3-col grid gap 8, height 62. Each: padding 12, radius 18, card. Value 600 20; label fs 12 `t.mute`.
   "1.8 km" distance · "6 min" ride time · "~4%" battery needed.
3. **Battery bays card** (fu d3): padding 16, radius 24, card, column gap 14.
   - Header row (baseline): "Battery bays" 15 bold | "2 cabinets · 16 bays" fs 12 `t.mute`.
   - **Cabinet tabs** (tablist): 2 cols gap 2, padding 3, radius 12, track `t.surf2`. Tab height 34, radius 9, fs 13. Unselected "C1 · 4 ready" (transparent, `t.mute`, 600). Selected "C2 · 4 ready · your pack" (bg `t.pill`, `t.text`, 700, shadow 0 1 2 rgba(0,0,0,0.12), 0 2 8 rgba(0,0,0,0.08)).
   - **Bay grid** 4 columns, gap 10 (row) × 14 (col). Each bay (pop-in scale .7→1, .6 s, delays .30 + i·.05 s): column gap 6:
     - Battery glyph 46 wide: cap 42% width × 6 h, radius 3 3 0 0, colour = casing; body height 82, radius 9, border 2.5 casing, bg `t.surf`, padding 3, column-reverse gap 2, 5 segments radius 3; plus a 3 px gloss bar (left 4, top/bottom 4, white 50%).
     - Optional corner badge (absolute right −5, top 0): 18×18 circle, border 2 `t.surf`, icon 9 stroke 3.2.
     - Bay number below: fs 10/800 ls .04em, "01".."08".
   - **Bay states**:
     | State | Casing | Segments | Badge | Number colour |
     |---|---|---|---|---|
     | ready (100%) | `t.casing` | 5 × `t.acc` | — | `t.text` |
     | charging | `t.casing` | 5 × `t.acc`, start opacity 0, fill bottom-up one by one over a 3 s loop (seg1..seg5 at 16.67/33.33/50/66.67/83.33%) | centred 20 px filled bolt #0A0C0F with white 1.6 stroke, pulsing scale 1↔1.18 (1.2 s) | `t.text` |
     | empty | `t.emptyLine` | transparent with 1 px dashed `t.emptySlot` border | — | `t.mute` |
     | reserved (100%) | `t.resv` | 5 × `t.resv` | bg `t.resv`, `lock` icon stroke `t.resvInk` | `t.text` |
     | fault / out of service | `t.crit` | 5 × `t.critSoft` | bg `t.crit`, `alertMark` icon stroke #FFFFFF | `t.text` |
   - **Cabinet C2 mock bays**: 01 ready · 02 ready · 03 ready · 04 charging · 05 ready · 06 empty · 07 reserved · 08 fault. Accessibility label format "Bay 7, reserved, 100 percent".
   - **Legend** (wrap, gap 12, fs 11 `t.mute`): "Station total" (700 `t.text`), then 10×10 radius 3 swatches: Ready 8 (`t.acc`), Charging 3 (`t.chargeFill`), Reserved 1 (`t.resv`), Empty 2 (1.5 dashed `t.emptyLine`), Fault 2 (`t.crit`).
4. **Chargers** (fu d4) column gap 8. Row: padding 12 14, radius 18, card, gap 12; 40×40 radius 12 badge text 700 12; title 14 bold; sub fs 12 `t.mute`; status fs 12/600.
   - "DC" badge (`t.chip` bg, `t.accText`) · "Fast charger · CCS2" · "Charger 1" · status "Free" (`t.accText`).
   - "AC" badge (`t.surf2`) · "Slow charger · Type 2" · "Charger 2" · status "In use" (`t.warn`).
5. **CTAs** (fu d5, margin-top auto) grid 1fr | 1.4fr gap 10, height 56 radius 18: "Charge here" (card, 600 14) → Charging | "Reserve a pack" + `arrowRight` 16 (bg `t.acc`, #0A0C0F 600 15) → Reservation.

### 3.06 Reservation (`ReserveLight`)

Root: padding 54 20 28, column gap 18.

1. **Header** (fu): Back (→ Station) | "Pack reserved" 16 bold | 44 px spacer.
2. **Countdown** (fu d1) height 290 centred, layered:
   - Breathing glow 250×250 circle `t.glow`, blur 30, scale 1↔1.06 opacity .5↔.9 (3 s).
   - Rotating dotted ring 270×270 (r128, stroke 1 `t.line`, dash 2 8), rotates 360° per 20 s.
   - Progress ring 230×230 (r100, stroke 14, rotated −90°, filter `t.ringShadow`): track `t.ringTrack`; progress #C8F560 round cap, dasharray 628.3, **dashoffset = 628.3 × (1 − left/900)** (i.e. the elapsed portion is removed as time runs out), transition 1 s linear.
   - Centre disc 170×170 circle `t.surf` + border, shadow 0 18 40 rgba(10,12,15,0.10), column gap 4: "HELD FOR" 12/600 ls .08em uppercase `t.mute`; timer `M:SS` 700 48/1 ls −0.04em tabular numbers (initial "14:32"); "min remaining" fs 13 `t.mute`.
   - Logic: `left` starts 872 s, decrements every 1 s; hold length 900 s (15 min).
3. **Reservation card** (fu d2) padding 16, radius 24, card, column gap 14:
   - Row gap 12: 44×44 radius 14 `t.acc` tile with filled bolt 20 | "Kaloor Hub · C2 · Bay 7" 16 bold; "Pack PK-103 · 98% · health 98%" fs 13 `t.mute`.
   - 1 px divider `t.line`.
   - Row gap 10 fs 13 `t.mute`: `bell` 16 + "We’ll remind you when 5 minutes are left."
4. **Charger slot** (fu d3): padding 14 16, radius 20, **dashed** 1 px `t.lineStrong` border, gap 12: 40×40 radius 12 `t.surf2` with `calendar` 18 | "Charger slot" 14 bold; "None booked · 1 pack + 1 slot allowed" fs 12 `t.mute` | link "Book" 13/600 `t.accText` → Station.
5. **Note** (fu d4) margin-top −4, padding 0 4, gap 8, fs 12 lh 1.45 `t.mute`: `clock` 15 stroke `t.noteIcon` + "Arrive before the timer ends. If you’re late, your pack is released and the booking is marked as a **no-show**." ("no-show" 700 `t.text`).
6. **Actions** (fu d4, margin-top auto) column gap 10:
   - "I’m at the station" height 58 radius 20 `t.acc` #0A0C0F 600 16, `scan` 18 → Swap 07a.
   - Grid 2 cols gap 10, height 50 radius 18, 600 14: "Navigate" (card) → Station | "Cancel hold" (transparent, border `t.line`, text `t.crit`) → Home.

### 3.07 Swap flow — shared layout

Root: padding 54 20 28, column gap 16 (07a uses 14), bg `t.bg`.

- **Header** (fu, min-height 44): left = Back button (07a–07d) or "Cabinet open" chip (07e–07h: height 34, padding 0 12, radius 999, `t.chip` bg, `t.accText` 12/700, `unlock` icon 14, gap 6) | centre "Swap at Kaloor Hub" 16/700 | right "Step N of 5" 12/700 `t.mute` (min-width 44, right-aligned).
- **Progress** (fu d1): 5 flex segments, gap 5, height 5, radius 3; completed = `t.acc`, remaining = `t.surf2`.
- **Title block** (fu d2) column gap 6: H1 800 26/1.15 ls −0.02em; paragraph fs 14 lh 1.45 `t.mute` (bold spans in `t.text` default weight bold).
- **Primary CTA**: height 56, radius 18, `t.acc`, #0A0C0F 16/700, icon 18 stroke 2.2, gap 8. Secondary button: same height, border `t.line`, `t.surf`, 15/700. Two-button rows use grid 1fr | 1.6fr gap 10.
- **Mock chips** (dev-only, do not ship): fs 12/700 `t.mute`, padding 6 10, radius 10, 1 px dashed `t.line`, centred.
- **Checklist rows** (07b/07c/07d): card padding 6 16, radius 22, flex 1 with rows distributed (`space-around`). Row: padding 12 0, divider 1 `t.line` (not on last), gap 12: 36×36 radius 12 `t.surf2` icon tile (17 stroke 2.2) | title 15/700 (+ optional sub fs 12) | status 26×26 circle:
  - pass: bg `t.acc`, `check` 14 stroke #0A0C0F 3, pop-in (scale .4→1.12→1, .5 s).
  - checking: three 5×5 dots `t.accText`, opacity pulse 1.2 s staggered .2 s.
  - pending: empty circle 2 px border `t.surf2`.
  - fail: bg `t.crit`, `close` 13 stroke #FFFFFF 3.
  - Checks in order: Account active (`user`), KYC verified (`idCard`), Plan active (`calendarAlt`), No unpaid dues (`wallet`), Vehicle active (`scooterSmall`).

#### 07a How it works (`SwapLight`) — Step 1 of 5, progress 1/5, gap 14

- Back → Reservation.
- Title "Swap your battery"; sub "Takes about a minute at the cabinet." (gap 4).
- **Explainer card** (fu d4) padding 14, radius 24, bg `t.frame`, border; column gap 10:
  - Kicker row: 8×8 #C8F560 dot with ping ring (1.8 s) + "HOW YOUR SWAP WORKS" 11/700 ls .06em `t.accText`.
  - Stage 316×150 centred:
    - Two dashed flow lines (stroke `t.mute` 50%, width 2, dash 4 8, flowing 1.6 s): top y40 from x128→250 (cabinet→scooter), bottom y110 from x250→128 (scooter→cabinet).
    - **Cabinet** left 0, 128×150, radius 16, bg `t.body`, border, padding 8, 2×2 grid gap 6; cells radius 11, bg `t.bay`, border `t.line`, label bottom-right 800 9 `t.mute`:
      - top-left "C2·7": has a door overlay (`t.doorC`, scaleY from top) — this is the charged pack's bay.
      - top-right "C2·8": full pack (4 segments `t.seg`).
      - bottom-left "C1·4": empty, 1.5 dashed `t.emptySlot` border, door overlay — return bay.
      - bottom-right "C1·5": pack 3/4 with middle segment pulsing (charging).
    - Mini pack glyph: cap 10×3, body 24×40 radius 6 border 2 `t.casing`, bg `t.surf`, 4 segments.
    - **Scooter tile** right 0, top 42, 66×66 radius 20 `t.body` + border, icon `scooter` 34 stroke `t.text` 1.8; "beam" ring (2 px #C8F560 radius 24, inset −6) pulse at cycle start; "On plan" coin chip (64×24, radius 12, #C8F560, 800 12) above it late in the cycle.
  - **8 s loop** (`cubic-bezier(.45,0,.2,1)`): 0–13% scan beam + step 1 active → 13–17% both doors open (scaleY→.08), stay open until 70%, close by 74% → 15–47% C1·4 glows (3 px #C8F560 ring + 22 px glow) → 27–46% old pack (1 segment `t.warn`) moves from scooter (240,88) left 217 px into C1·4 → 49–71% C2·7 glows → 49–70% charged pack (4 × `t.seg`) moves from C2·7 (23,19) right 217 px to scooter → 75–92% "On plan" coin shows → loop.
- **Steps list** (fu d5, `<ol>`): each li row gap 14; left rail 30 wide: 30×30 number circle (`t.surf2`, `t.mute` 600 13) with two overlays animated in the same 8 s loop — "active" (2 px `t.accText` ring on `t.bg` + spinning arc icon 14) and "done" (`t.acc` fill with check 14); connector line 2 px `t.surf2` (min-height 8) with a `t.acc` overlay that appears when done. Text: padding 4 0 10, title 15 bold, sub fs 13 `t.mute`.
  | # | Title | Sub | active window | done from |
  |---|---|---|---|---|
  | 1 | Scan to unlock | QR, card, NFC or cabinet OTP | 0–13% (initially visible) | 15% |
  | 2 | Bay opens | C1 · Bay 4 opens for your return | 15–25% | 27% |
  | 3 | Return old battery | PK-2041 into C1 · Bay 4 | 27–47% | 49% |
  | 4 | Take charged battery | PK-103 from C2 · Bay 7 | 49–71% | 73% |
  | 5 | Ride on | Covered by your plan | 73–94% | never (no line) |
- **CTAs** (fu d6, margin-top auto, gap 8): "Scan QR" (primary, `qr` icon) → 07a2; "Use card, NFC or OTP" (height 48, radius 16, border `t.line`, `t.surf`, 14/600, `keypad` icon 16) → 07a2.

#### 07a2 Scan to unlock (`SwapScanLight`) — Step 1 of 5

- Back ("Back to how it works") → 07a.
- Title "Unlock the cabinet"; sub "Scan the QR code on the cabinet screen, or tap your card, use NFC or enter the cabinet OTP."
- **Method segmented control** (fu d3, radiogroup "Sign-in method"): 4 cols gap 2, padding 3, radius 14, track `t.surf2`. Segment height 40, radius 11, fs 13, icon 15 stroke 2.2, gap 6. Selected QR: `t.surf`, `t.text`, 700, shadow 0 1 2 rgba(0,0,0,0.1), 0 2 8 rgba(0,0,0,0.08). Others `t.mute` 600. Items: QR (`qr`), Card (`card`), NFC (`nfc`), OTP (`keypad`). Selecting changes the panel below (only QR designed).
- **Viewfinder** (fu d4) flex 1, radius 28, bg `t.frame`, border, clip: 4 corner brackets 38×38 at 18 inset, 4 px `t.accText` strokes with 12 radius on the outer corner; faint 120 px `qr` glyph at 18% opacity centred; scan line left/right 26, height 3, radius 2, #C8F560 with 0 0 14 #C8F560 glow, moving top 14%↔82% (2.4 s ease-in-out infinite). In production this is the live camera preview.
- Bottom (fu d5) gap 10: mock chip "Mock: Simulate scan" → 07b; primary "Scan QR" (`qr`) → 07b.

#### 07b Checking (`SwapCheckingLight`) — Step 2 of 5

- Back → 07a. Title "Checking you can swap"; sub "Hold on while we confirm your account with the cabinet."
- Checklist: Account active ✓ (.20 s), KYC verified ✓ (.45 s), Plan active ✓ (.70 s), No unpaid dues — sub "Checking…" (fs 12 `t.mute`) with animated dots, Vehicle active — pending.
- Bottom: two mock chips side by side (gap 8): "Mock: All checks pass" → 07d, "Mock: Unpaid dues" → 07c. Disabled primary button "Checking…" (opacity .55, no pointer).

#### 07c Cabinet locked (`SwapLockedLight`) — Step 2 of 5 (failure)

- Back → 07a. Title "Cabinet stays locked"; sub "One check didn’t pass. Sort it out and try again."
- Checklist: Account active ✓ (.20), KYC verified ✓ (.45), Plan active ✓ (.70), **No unpaid dues ✗** (.95, red; sub "₹455 unpaid dues" fs 12/600 `t.crit`), Vehicle active ✓ (1.20).
- **Alert banner** (fu d4, role status): padding 14 16, radius 18, bg `t.critBg`, gap 12, align start: 32×32 radius 10 `t.crit` tile with `lock` 16 stroke #FFFFFF 2.6 | "Clear your dues to swap" 15 bold `t.crit`; "Pay ₹455 from your wallet and the cabinet will unlock right away." fs 13 lh 1.4 `t.mute`.
- Buttons grid 1fr | 1.6fr: "Back" (secondary) → 07a | "Pay ₹455" (bg #C8F560, `wallet` icon) → Wallet.

#### 07d Verified (`SwapVerifiedLight`) — Step 2 of 5

- Back → 07a. Title "You’re all set"; sub "Every check passed. Open the cabinet to start the swap."
- Checklist: all five ✓ (delays .20/.45/.70/.95/1.20 s).
- **Status card** (fu d4): padding 12 14, radius 20, card + shadow 0 10 30 rgba(10,12,15,0.05), gap 12: 40×40 circle `t.acc` with check 18 (pop at 1.4 s, shadow 0 6 14 rgba(140,190,20,0.35)) | "Verified · reserved pack PK-103" 15 bold; "Your charged pack is waiting in **C2 · Bay 7**." fs 13 `t.mute`.
- Buttons: "Cancel" (secondary, text `t.crit`) → Home | "Open the cabinet" (`unlock` icon) → 07e.

#### 07e Return pack (`SwapReturnLight`) — Step 3 of 5

- Header left chip "Cabinet open". Title "Return your pack"; sub "Put **PK-2041** into **C1 · Bay 4**. The door is open and lit."
- **Pack card** (fu d3): padding 16, radius 22, card, gap 18: large pack glyph (cap 23×7, body 56×92 radius 12 border 3 `t.casing`, padding 4, 5 segments gap 3: bottom one `t.warn`, rest empty) with bouncing down-arrow (`arrowDown` 20 stroke `t.accText` 2.6, 8 px bob 1.2 s) under it | "YOUR OLD PACK" 12/700 `t.mute`; "PK-2041" 800 22; "18% charge left" fs 13 `t.mute`.
- **Cabinet diagram** (fu d4, flex 1): padding 12, radius 22, bg `t.tower`, border, column gap 10:
  - Cabinet header bar: height 44, padding 0 12, radius 12, bg #0E1013, text #F3F5F6: "Cabinet C1" 15/800 | "Left side, near the entrance" fs 12 #A3ABB4 (flex 1) | 8 px #C8F560 online dot.
  - 2 cols × 4 rows door grid gap 8. Door: radius 10, bg `t.door`, border `t.line`; number top-left (left 10, top 8, 10/800 `t.mute`); handle slot bar (left 12, right 18, centred, 4 h, `t.slot`); status LED 6×6 top-right (7,7).
    - LEDs: 1 `t.accText`, 2 `t.accText`, 3 `t.warn`, **4 = target**, 5 `t.crit`, 6 `t.accText`, 7 `t.warn`, 8 `t.accText`.
    - Target door 4: bg `t.acc`, #0A0C0F 14/800, `arrowDown` 15 + "Bay 4", pulsing glow (box-shadow 0→10 px rgba(200,245,96,.55), 1.8 s).
  - Footer row fs 12/700 `t.mute`: left 10×10 `t.acc` swatch + "Return here" (`t.accText`) | right "+1 other cabinet at this station".
- Bottom: "Cancel swap" text link 14/700 `t.crit` → Home; primary "I’ve returned my pack" (`check`) → 07f.

#### 07f Checking pack (`SwapVerifyingPackLight`) — Step 3 of 5

- Header chip "Cabinet open". Title "Checking your pack"; sub "The cabinet is reading PK-2041. This only takes a moment."
- **Spinner** (fu d3, flex 1, centred): 200×200 ring (viewBox 170, r 78, stroke 8): track `t.surf2`, quarter arc #C8F560 round cap, whole SVG spins 1 s linear. Centre: large pack glyph (same as 07e, 18% = 1 `t.warn` segment).
- **Readout card** (fu d4): padding 4 16, radius 22, card. Rows: padding 12 0, divider, gap 12: 34×34 radius 11 `t.surf2` icon (16) | label 14/600 (flex 1) | value 14 bold.
  - `idCard` Pack ID — PK-2041
  - `bolt` Charge — 18%
  - `thermometer` Temperature — 31 °C
- Bottom: mock chip "Mock: Pack accepted, continue" → 07g. (No primary button — auto-advance.)

#### 07g Take new pack (`SwapPickupLight`) — Step 4 of 5

- Header chip "Cabinet open". Title "Take your new pack"; sub "Take **PK-103** from **C2 · Bay 7**. It’s charged and ready."
- Pack card: pack glyph with all 5 segments `t.acc`; up-arrow (`arrowUp` 20) bouncing above it (top −30, animation reversed) | "YOUR NEW PACK" | "PK-103" 800 22 | "98% charged · health 98%" fs 13/700 `t.accText`.
- Cabinet diagram: header "Cabinet C2" | "Right side, next to C1". LEDs: 1 accText, 2 accText, 3 accText, 4 warn, 5 accText, 6 mute, **7 = target** ("Bay 7" with `arrowUp`), 8 crit. Footer "Pick up here" | "+1 other cabinet at this station".
- Primary "I’ve taken the new pack" (`check`) → 07h. (No cancel.)

#### 07h Fit pack (`SwapFitLight`) — Step 5 of 5 (progress full)

- Header chip "Cabinet open". Title "Fit it in your scooter"; sub "Fit **PK-103** in **KL-07 EV 2041**, then lock the seat."
- **Photo card** (fu d3): flex 1, min-height 230, radius 24, card, photo `object-fit cover` full bleed; overlay callout (top 18, centred, 120 wide, bobbing): pill "Handle up, slide in" (padding 4 8, radius 8, `t.acc`, #0A0C0F 11/800) above `arrowDown` 18 `t.accText`.
- **Instructions** (fu d4) `<ol>` card padding 4 16, radius 22; rows padding 11 0 with dividers, gap 12: 26×26 circle `t.surf2` number 12/800 | text 14/600.
  1. Lift the seat to open the battery bay
  2. Hold the lime handle and slide the pack in until it clicks
  3. Close and lock the seat
- Primary "Pack fitted, finish" (`check`) → 07i.

#### 07i Receipt (`SwapReceiptLight`)

- **Toast** (absolute top 18, centred, 176×36, radius 999, bg `t.text`, text `t.bg` 13/700, gap 6, `check` 15 stroke #C8F560 3): "Swap complete". Animation 3.2 s: slide down + fade in (0–12%), hold to 80%, fade/slide out.
- **Hero** (fu) centred column gap 12, padding-top 16: 76×76 circle `t.acc` with check 36 (pop; shadow 0 14 30 rgba(140,190,20,0.35)); H1 "Swap complete" 800 26; "You’re good for about 79 km. Ride safe." fs 14 `t.mute`.
- **Receipt card** (fu d2, flex 1): padding 6 16, radius 22, card, rows space-around.
  - Vehicle row (padding 12 0, divider): scooter front image 48×72 contain | "SnapGo S1 · KL-07 EV 2041" 14 bold; "PK-103 fitted · 98%" fs 12 `t.mute`.
  - Key/value rows (padding 11 0, **dashed** 1 px `t.line` divider, fs 14; key `t.mute`, value 700 right-aligned):
    | Key | Value |
    |---|---|
    | Station | Kaloor Hub · C1 → C2 |
    | Date | 25 Nov 2026 · 6:12 PM |
    | Returned | PK-2041 · 18% |
    | Taken | PK-103 · 98% |
    | Plan | Monthly · included |
    | Swaps this month | 15 |
  - Total row (padding 14 0 10, solid top border `t.line`, baseline): "Total" 15 bold | "₹0.00" 800 22.
- **Impact card** link (fu d4) → Impact: padding 12 14, radius 20, bg `t.okBg`, border, gap 12: 40×40 circle `t.acc` with `leaf` 20 #0A0C0F | "You saved 1.2 kg CO₂" 15 bold; "On this swap · 42.6 kg in total" fs 12 `t.mute` | "See your impact" 13/700 `t.accText` + `chevronRight` 14.
- Buttons grid 1fr | 1.6fr: "Invoice" (secondary) | "Done" (primary, no icon) → Home.

### 3.08 Wallet (`WalletLight`)

Root: padding 54 20 0, column gap 14.

1. **Header** (fu) space-between: H1 "Wallet" 600 28 ls −0.03em | chip "No dues · swaps unlocked" (padding 7 12, radius 999, `t.chip`, `t.accText` 12/600).
2. **Balance card** (fu d1): radius 28, bg **#C8F560** (both themes), text #0A0C0F, padding 22, column gap 18, clip.
   - Decorative wave SVG (360×100 bottom-anchored, #0A0C0F at 25% opacity) morphing between two wave paths over 6 s.
   - Shine: soft white gradient band (transparent → 28% → transparent) sliding left→right 3.5 s, ease-in-out, 1.2 s pause. *(Replaces the artifact's hard-edged rotated bar.)*
   - Row: "Available balance" 13/600 opacity .75 | logo 24×24 radius 7 + "SNAPGO" italic 900 14/1 (gap 6).
   - Balance "₹1,240" + ".00" (600 46/1, ls −0.04em; ".00" 22).
   - Buttons 2 cols gap 10, height 48 radius 16 600 14: "+ Top up" (bg #0A0C0F, text #F3F5F6) | "Pay dues" (transparent, 1.5 px rgba(10,12,15,0.35) border, #0A0C0F).
3. **Plan row** (fu d2): padding 14 16, radius 22, card, gap 12: 42×42 radius 14 `t.surf2` with `calendar` 20 stroke 1.9 | "Monthly plan" 15 bold; "Renews 1 Dec · unlimited swaps" fs 12 `t.mute` | "Switch" button (height 36, padding 0 14, radius 12, border `t.line`, transparent, 13/600).
4. **Transactions header** (fu d3, margin-top 4): "Transactions" 16 bold | "See all" 13/600 `t.accText`.
5. **Transaction list** column gap 8. Row: padding 10 4, gap 12: 42×42 radius 14 icon tile (18 stroke 2) | title 14 bold + sub fs 12 `t.mute` | amount 600 15.
   - Credit style: tile bg `t.chip`, icon/amount `t.accText`. Debit style: tile bg `t.surf2`, icon/amount `t.text`.
   | Title | Sub | Amount | Icon | Style |
   |---|---|---|---|---|
   | Battery swap | Kaloor Hub · Today, 6:12 PM | Plan | `bolt` | debit |
   | Wallet top-up | UPI · Today, 9:40 AM | +₹500 | `arrowUpThin` | credit |
   | Charging session | Edappally · Yesterday | −₹64 (U+2212 minus) | `plug` | debit |
   | Refund | Cancelled swap · 21 Nov | +₹45 | `history` | credit |
6. Bottom nav (active Wallet).

### 3.09 Activity & Impact (`ImpactLight`)

Root: padding 54 20 0, column gap 14.

1. **Header** (fu): H1 "Your impact" 600 28 ls −0.03em | period segmented: padding 4, radius 14, card; buttons height 32, padding 0 12, radius 10, 12/600 — "Day" / **"Week"** (selected: bg `t.text`, text `t.bg`) / "Month" (unselected `t.mute`).
2. **CO₂ hero card** (fu d1): radius 28, bg `t.hero`, border `t.heroLine`, text `t.heroText`, padding 20, column gap 16.
   - Top row: "CO₂ saved in total" fs 13 `t.heroMute`; "42.6" + " kg" (600 40/1.1 ls −0.04em; "kg" 18 `t.heroMute`); "+8.4 kg this month" 13/600 `t.heroAcc` | `leaf` icon 44 stroke `t.heroAcc` 1.8 swaying ±6° (4 s, origin bottom).
   - Bar chart (height 110, 7 cols gap 10, bottom aligned): bar width 100%, radius 8, grows from bottom (1.1 s, delays .30 + i·.07 s); day label fs 11 `t.heroMute` below (gap 6).
     Days M T W T F S S, heights 40% 62% 35% 78% 55% **92%** 48%. Saturday bar #C8F560, others `t.barSoft`. A11y "CO2 saved per day this week, highest on Saturday".
3. **Milestone card** (fu d2): padding 14 16, radius 22, card, column gap 10: row fs 13: "Next milestone · 50 kg" (bold) | "7.4 kg to go" `t.mute`; progress bar height 8 radius 4 track `t.surf2`, fill `t.acc` 85% (grows from left 1.4 s delay .6 s); "86 swaps so far" fs 12 `t.mute`.
4. **History tabs** (fu d3): 3 cols, padding 4, radius 16, card; buttons height 38 radius 12 13/600: **"Swaps"** (selected bg `t.acc`, #0A0C0F) / "Reservations" / "Charging" (`t.mute`).
5. **Latest swap card** (fu d4): padding 14 16, radius 22, card, column gap 12:
   - Row: "Kaloor Hub" 15 bold; "Today · 6:12 PM · walk-in" fs 12 `t.mute` | "Invoice ↓" 12/600 `t.accText`.
   - Stepper: 4 nodes 10×10 circles `t.acc` connected by 2 px `t.acc` lines (all complete).
   - Labels (space-between, fs 11 `t.mute`): Auth · Unlock · Return · Pickup.
6. **Older swaps list** (fu d5): card padding 2 16; rows padding 11 0 (divider between), gap 12: 36×36 radius 12 `t.surf2` with `swap` 16 stroke `t.accText` | title 14 bold + sub fs 12 `t.mute` | "Invoice" 12/700 `t.accText`.
   - Edappally Junction — "Yesterday · 8:40 AM · reserved"
   - M.G. Road — "23 Nov · 7:15 PM · walk-in"
7. Bottom nav (active Activity). (Content will scroll under the floating nav; make the screen scrollable with bottom padding ≥ 116.)

### 3.10 Support (`SupportLight`)

Root: padding 54 20 0, column gap 14.

1. H1 "How can we help?" 600 28 ls −0.03em (fu).
2. **Contact card** (fu d1): padding 16, radius 24, card + shadow 0 10 30 rgba(10,12,15,0.05), column gap 14:
   - Row gap 12: 44×44 radius 14 `t.surf2` with `headset` 20 | "Talk to rider support" 16 bold; "Rider support, every day" fs 12 `t.mute` | call button 46×46 circle `t.acc` with `phone` 19 stroke #0A0C0F 2.2, pulsing ring (box-shadow 0→14 px rgba(200,245,96,.5), 1.8 s) — `tel:` link.
   - Divider 1 px `t.line`.
   - Row baseline space-between: "Or get a call back" 14 bold | "on +91 98470 12345" fs 12 `t.mute`.
   - **Call-back time radio group**: 4 cols gap 2, padding 3, radius 14, track `#E3E6E0` (hard-coded in light file; use `t.surf2`). Option height 44, radius 11, two-line centred (title 13, sub 10/600):
     - **ASAP / Soonest** (selected: bg `t.surf`, `t.text`, title 700, sub `t.mute`, shadow 0 1 2 rgba(10,12,15,0.08), 0 2 8 rgba(10,12,15,0.06))
     - Morning / 9–12 · Afternoon / 12–5 · Evening / 5–8 (unselected: `t.mute`, 600).
   - "Request call back" button: height 46, radius 14, bg `t.text`, text `t.surf`, 14/700.
3. "Report an issue" 16 bold (fu d3, margin-top 4).
4. **Issue grid** (fu d3): 3 cols gap 8; tile height 84, padding 10, radius 18, card, column space-between, start-aligned, text 12/600 lh 1.3, icon 20 stroke 1.9:
   | Label | Icon | Icon colour |
   |---|---|---|
   | Door did not open | `door` | `t.accText` |
   | Wrong charge level | `batteryH` | `t.accText` |
   | Station offline | `wifiOff` | `t.accText` |
   | Payment problem | `card` | `t.accText` |
   | Battery overheating | `thermometer` | `t.crit` |
   | Something else | `dots` | `t.accText` |
   - **Report sheet** (tap a tile; *added — not in the artifact*): title = category, one-line hint, then single-choice chips (selected: `t.chip` fill, 1.5 px `t.accText` border, check icon):
     - **Station**: nearby stations, pre-picked to where the rider last swapped.
     - **Cabinet** (required for "Door did not open"; "Not sure" allowed otherwise; hidden for "Station offline" / "Payment problem"), then **Bay** (optional, "Not sure").
     - **Battery**: the rider's packs with their vehicle (required for "Wrong charge level" / "Battery overheating"; "Not about a battery" otherwise).
     - Optional note (280 chars); a pin line summarising `Station · C1 · Bay 2 · PK-2041`.
     - Cancel | **Send report** (spinner → "Sent" ✓ → sheet closes). Send is disabled with a hint ("Pick the cabinet to send this report") until required fields are set.
     - The ticket card shows `Ticket #VT-… · Station · C1 · Bay 2 · PK-2041`. The report reaches the station manager as a Station Manager **Alert** (`source: rider`) — see `docs/api_contracts.md`.
5. **Open ticket card** (fu d4): padding 14 16, radius 22, card, column gap 12:
   - Row: "Door did not open" 14 bold; "Ticket #VT-48213 · Kaloor Hub" fs 12 `t.mute` | status "In progress" 12/600 `t.warn` with blinking 7 px `t.warn` dot.
   - Progress bar height 6 radius 3 track `t.surf2`, fill `t.warnFill` 55% (grows from left).
   - Stage labels fs 11 `t.mute`: Received · **In progress** (`t.text` 600) · Fixed.
6. Bottom nav (active Support).

### 3.11 Account (`AccountLight`)

Root: padding 54 20 28, column gap 10.

1. **Header** (fu, margin-bottom 4): Back (→ Home) | "Account" 600 18 | Edit profile button 44×44 radius 14 card, `pencil` 18 stroke 2.
2. **Profile card** (fu d1): radius 26, card + shadow 0 10 30 rgba(10,12,15,0.05), padding 14 18, gap 16:
   - Avatar 72×72: dashed orbit ring (r34, stroke 2 `t.accText`, dash 40 14) rotating 12 s; inner disc inset 7 #C8F560 with "AK" 700 22 #0A0C0F.
   - Column gap 4: "Arjun Kumar" 600 20; "+91 98470 12345" fs 13 `t.mute`; chip "KYC verified" (margin-top 4, padding 5 10, radius 999, `t.chip`/`t.accText` 12/600, `shieldCheck` icon 13 stroke 2.6, pop-in .6 s delay .5 s).
3. **Vehicle card** (fu d2): radius 24, card, padding 6 14 6 8, gap 10:
   - Stage 120×80: pedestal SVG 120×24 at bottom 2 (ellipse rx54 ry9 fill `t.ped` stroke `t.pedRim`; ring rx38 ry5 stroke #C8F560 50%); scooter image 76×76 at left 22 (slide-in from +30 px, bob −3 px 4 s).
   - Column gap 3: kicker "MY VEHICLE" (`t.accText`); "SnapGo S1" 600 17; "KL-07 EV 2041 · Active" fs 12 `t.mute`.
   - `chevronRight` 18 `t.mute`.
4. **Plan card** link (fu d3) → Wallet: radius 22, card, padding 12 14, gap 12: 42×42 radius 14 `t.chip` with `calendar` 20 `t.accText` | "Monthly plan" 15 bold; "Renews 1 Dec · unlimited swaps" fs 12 `t.mute` | pill "Switch" (padding 8 12, radius 12, `t.acc`, #0A0C0F 13/600).
5. **Low-battery alerts** (fu d4): radius 22, card, padding 14, column gap 12:
   - Row gap 10: 34×34 radius 11 `t.chip` with `batteryH` 17 `t.accText` | "Low-battery alerts" 14 bold; "Pick up to 4 levels" fs 12 `t.mute`.
   - Toggle chips row gap 8, each flex 1, height 40, radius 12, 600 14: **25%**, **15%**, **10%** (on: bg/border `t.acc`, text #0A0C0F, aria-pressed true) and "+" (off: transparent, border `t.line`, `t.mute`; "Add an alert level"). Max 4 levels.
6. **Settings rows** (fu d5): card radius 22, padding 4 14. Row link height 52, gap 12, divider 1 `t.line` (none on last): icon 20 stroke `t.accText` 1.9 | label 15/500 (flex 1) | optional value fs 13 `t.mute` | optional badge (min-width 22, height 22, radius 11, `t.acc`, #0A0C0F 12/700) | `chevronRight` 16 `t.mute`.
   | Label | Icon | Trailing | Dest |
   |---|---|---|---|
   | Appearance | `moon` | value "Light" (or "Dark" per current theme) | 11b sheet |
   | Notifications | `bell` | badge "3" | Support |
   | Wallet and payments | `wallet` | — | Wallet |
   | Help and support | `headset` | — | Support |
7. **Sign out** (fu d5, margin-top auto): height 52, radius 18, border `t.line`, text `t.crit` 600 15, `logout` icon 18, gap 8 → Sign in.

### 3.11b Appearance sheet (`AccountThemeLight`)

Underlying = Account screen. Overlay:
- Scrim full-screen rgba(5,6,8,0.55) + backdrop blur 2, fade .5 s delay .2 s (not tappable in mock; make it dismiss).
- Sheet: bottom 0, full width, radius 32 32 0 0, bg `t.sheet`, border-top `t.line`, padding 12 20 32, column gap 18, shadow 0 −20 60 rgba(0,0,0,0.35); slide-up .7 s delay .3 s.
  1. Handle 40×5 `t.surf2`.
  2. Header row: H2 "Appearance" 600 22; "Choose how SnapGo looks on this phone." fs 13 `t.mute` (margin-top 4) | Close 36×36 radius 12 `t.surf2`, `close` 16 → Account.
  3. **Theme options** radiogroup: 3 cols gap 10. Card: padding 10 10 12, radius 20, `t.surf`, border 1.5 (selected `t.accText`, else `t.line`), column centred gap 10.
     - Phone thumbnail 74×120, radius 16, 3 px bezel border, bg = left colour, right overlay of width `split` with right colour. Inside: block (8,12) right 8, height 34, radius 8, grey rgba(128,128,128,0.25); lime pill 30×18 radius 6 #C8F560 at (8,52); line (8,76) height 10 radius 5 grey .25; bottom bar inset 8 height 14 radius 7 grey .3.
       | Option | Left | Right | Split | Bezel |
       |---|---|---|---|---|
       | Dark | #0E1013 | #0E1013 | 0% | #2A2F37 |
       | Light | #F3F5F6 | #F3F5F6 | 0% | #C9CEC4 |
       | System | #F3F5F6 | #0E1013 | 50% | #7A828C |
     - Radio + label row gap 6: radio 18×18 circle, border 2 (selected `t.acc`, else `t.mute`), fill (selected `t.acc`) with 6×6 inner #0A0C0F dot; selected radio pulses (`pick` ring 0→12 px, 1.8 s delay 1 s). Label 14/600.
     - Selected = current theme (Light in the light file, Dark in the dark file). Tapping Dark/Light applies that theme immediately (mock navigates to the other theme's file).
  4. Note fs 12 `t.mute`, gap 6, `info` icon 14: "System follows your phone’s dark mode setting."
  5. "Done" height 54, radius 18, `t.acc`, #0A0C0F 600 16 → Account.

### 3.12 Charging session (`ChargingLight`)

Root: padding 54 20 28, column gap 14.

1. **Header** (fu): Back (→ Station) | "Charging" 700 18 | chip "Live" (padding 7 11, radius 999, `t.chip`, `t.accText` 12/700).
2. **Mode selector** (fu d1, radiogroup "Charging mode"): 2 cols, padding 4, radius 18, card. Option height 50, radius 14, two lines centred: title 14 bold, sub 11/600.
   - **Normal charging / AC · 3.3 kW** (selected: bg `t.acc`, #0A0C0F, sub opacity .7).
   - Fast charging / DC · 15 kW (unselected: transparent, title `t.text`, sub `t.mute`).
3. **Charge ring** (fu d2) height 262 centred:
   - Glow 250×250 radial `t.halo`→transparent, breathing (opacity .5↔1, scale .96↔1.04, 3 s).
   - Ring 240×240 (r100, stroke 14, rotated −90°): track `t.surf2`; progress #C8F560 round cap, dasharray 628.3, dashoffset 201 (=68%), draws in 1.8 s delay .3 s; flow overlay: white 55% stroke 3, dash 6 54, moving (−60 per 1.6 s) = energy flowing.
   - Centre disc 176×176 circle `t.surf` + border, shadow 0 20 40 rgba(0,0,0,0.12): filled `bolt` 26 `t.accText` pulsing (scale 1↔1.15, 1.4 s); "68%" 800 46/1 ("%" 22); "Charging normally" 13/600 `t.mute`.
4. **Stats** (fu d3) 3 cols gap 10; tile padding 12, radius 18, card, column gap 8: icon 18 stroke `t.accText` 2; value 700 18; label fs 11 `t.mute`.
   - `clock` "1h 40m" to full · `bolt` "+1.2 kWh" added · `road` "79 km" range at full.
5. **Charger card** (fu d4): padding 14, radius 22, card, gap 12: port photo 52×52 radius 14 cover | "Kaloor Hub · Charger 2" 15 bold; "Type 2 plug · 3.3 kW · Connected" fs 12 `t.mute` | 3 bars 5×18 radius 2 `t.accText` pulsing (opacity .35↔1, stagger .2 s).
6. **Notify toggle** (fu d5) label row gap 12, padding 0 4, 14/600: `bell` 18 `t.accText` | "Notify me when it reaches 100%" | checkbox 22×22 checked, accent #C8F560 (use a Switch/Checkbox).
7. **Stop charging** (fu d5, margin-top auto): height 56, radius 18, 1.5 px border `t.crit`, text `t.crit` 700 16, filled square stop icon 16 (rect 12×12 r2), gap 8 → Home.

(Note: Station detail lists Charger 2 as "Slow charger · Type 2 · In use" — consistent with this session being on Charger 2.)

---

## 4. Domain model (inferred)

Enumerations are taken from labels in the mockups; field names are suggestions.

**Rider**
- `id`, `firstName` "Arjun", `fullName` "Arjun Kumar", `initials` "AK", `phone` { `countryCode` "+91", `number` "98470 12345" }.
- `kycStatus`: `verified` (also needed: pending / rejected).
- `accountStatus`: `active`.
- `unreadNotifications`: 3.
- `lowBatteryAlertLevels`: [25, 15, 10] (percent, max 4).
- `appearance`: `dark | light | system`.
- `greeting` is time-based ("Good evening").

**Vehicle**
- `id`, `model` "SnapGo S1", `registration` "KL-07 EV 2041", `status`: `active` (eligibility check "Vehicle active"); live state `parked` (badge "Parked"; others likely `riding`, `charging`).
- `currentPackId` "PK-2041"; multi-vehicle support implied (switch-vehicle chevron, carousel dots).

**BatteryPack**
- `id` "PK-2041" / "PK-103".
- `socPercent` 68 (home), 18 (at return), 98 (new pack).
- `socLabel`: Good (others: Low / Critical implied by alert levels).
- `estimatedRangeKm` 54 (at 68%), 79 (at 98% / full).
- `healthPercent` 96 (PK-2041), 98 (PK-103); `healthLabel` Good.
- `temperatureC` 31; `temperatureLabel` Normal.
- `capacityKwh` 2.4.
- `chargeCycles` 214, `maxCycles` 1500.
- `lastSwap` { at "today, 6:12 PM", stationName "Kaloor Hub" }.

**Station**
- `id`, `name`, `address` ("Stadium Link Road, Kaloor"), `geo` (lat/lng), `openStatus` (`open` → "Open now"/"Open").
- `distanceKm`, `etaMin`, `batteryNeededPercent` ("~4%").
- `reachability`: `reachable | tight | outOfRange` (colours accText / warnText / critText).
- `packsReady`, `chargersFree`, `isBest` (recommended), `type`: swap station vs charge-only (Vyttila marker uses plug/amber).
- `cabinets[]`, `chargers[]`, totals by bay state (Ready 8, Charging 3, Reserved 1, Empty 2, Fault 2 → 16 bays).
- Mock stations: Kaloor Hub (1.8 km · 6 min, 6 packs, 2 chargers, best), Edappally Junction (4.2 km · 12 min, 3 packs, 0 chargers), Vyttila Mobility Hub (9.6 km · 24 min, 0 packs, 2 chargers, Tight), map-only: Palarivattom (4 packs), Kadavanthra (2), M.G. Road (5), Marine Drive (3), Ernakulam South (1).

**Cabinet**
- `id` "C1"/"C2", `stationId`, `locationHint` ("Left side, near the entrance", "Right side, next to C1"), `online` (green dot), `readyCount` 4, `bays[]` (8 per cabinet, 2×4).

**Bay**
- `number` (1–8, displayed "01"–"08" or "Bay 4"), `cabinetId`.
- `state`: `ready | charging | empty | reserved | fault` (fault = "out of service").
- `packId?`, `packSoc?`, `doorOpen`, `ledStatus` (green / amber / red / off in cabinet diagrams).

**Charger**
- `id` "Charger 1"/"Charger 2", `type` DC / AC, `connector` "CCS2" / "Type 2", `powerKw` (15 DC fast, 3.3 AC), `label` "Fast charger"/"Slow charger", `status`: `free | inUse`.

**Reservation (pack hold)**
- `id`, `stationId`, `cabinetId` C2, `bayNumber` 7, `packId` PK-103, `packSoc` 98, `packHealth` 98.
- `heldAt`, `expiresAt` (hold duration 15 min = 900 s; mock remaining 872 s), `reminderAtMinLeft` 5.
- `chargerSlot?` (none booked; policy "1 pack + 1 slot allowed").
- `status`: `active | cancelled | fulfilled | noShow` (late → released and marked no-show).
- Activity entries label a swap as `reserved` vs `walk-in`.

**SwapSession**
- `id`, `stationId`, `reservationId?`, `vehicleId`.
- `unlockMethod`: `qr | card | nfc | otp`.
- `eligibilityChecks[]`: { `type`: `accountActive | kycVerified | planActive | noUnpaidDues | vehicleActive`, `status`: `pending | checking | passed | failed`, `detail?` ("₹455 unpaid dues") }.
- `returnBay` (C1 · Bay 4), `returnedPack` { id PK-2041, soc 18, tempC 31 } with `packCheck`: `reading | accepted | rejected`.
- `pickupBay` (C2 · Bay 7), `takenPack` { id PK-103, soc 98, health 98 }.
- `step` (UI step 1–5): 1 Scan to unlock → 2 Bay opens (checks/verify) → 3 Return old battery → 4 Take charged battery → 5 Ride on (fit).
- `status`: `scanning | checking | locked | verified | cabinetOpen | returning | verifyingPack | pickingUp | fitting | completed | cancelled`.
- Activity timeline stages: Auth · Unlock · Return · Pickup.
- Result: `completedAt` "25 Nov 2026 · 6:12 PM", `amount` ₹0.00, `billing`: plan included ("Monthly · included"), `swapsThisMonth` 15, `co2SavedKg` 1.2, `estimatedRangeKm` 79, invoice available.

**Transaction**
- `id`, `type`: `batterySwap | walletTopUp | chargingSession | refund` (+ `duesPayment` implied).
- `title`, `subtitle` (place/method · time), `amount` (signed; or "Plan" when covered by plan), `direction`: credit / debit, `method` (UPI), `timestamp`.
- Mock: Battery swap · Kaloor Hub · Today 6:12 PM · Plan; Wallet top-up · UPI · Today 9:40 AM · +₹500; Charging session · Edappally · Yesterday · −₹64; Refund · Cancelled swap · 21 Nov · +₹45.

**Wallet**
- `balance` ₹1,240.00 (INR), `duesOutstanding` (0 on Wallet screen → "No dues · swaps unlocked"; ₹455 in the locked-cabinet scenario), `swapsUnlocked` bool. Actions: top up, pay dues.

**Plan / Subscription**
- `name` "Monthly plan", `period` monthly, `renewsOn` "1 Dec", `swapAllowance` unlimited, `status` active. Action: switch plan. Swaps under plan cost ₹0 ("Covered by your plan", "On plan").

**ChargingSession**
- `id`, `stationId` Kaloor Hub, `chargerId` Charger 2, `connector` Type 2, `mode`: `normal (AC 3.3 kW) | fast (DC 15 kW)`, `status`: live / connected / stopped, `socPercent` 68, `statusLabel` "Charging normally", `timeToFull` 1h 40m, `energyAddedKwh` 1.2, `rangeAtFullKm` 79, `notifyAtFull` true, cost (Wallet shows "Charging session −₹64").

**SupportTicket**
- `id` "#VT-48213", `category`: `doorDidNotOpen | wrongChargeLevel | stationOffline | paymentProblem | batteryOverheating | other`, `stationId` Kaloor Hub, `status`: `received | inProgress | fixed` (progress 55% at in-progress).
- **CallbackRequest**: `phone`, `slot`: `asap | morning (9–12) | afternoon (12–5) | evening (5–8)`.

**Impact / Activity**
- `co2SavedTotalKg` 42.6, `co2SavedThisMonthKg` 8.4, per-day series (week) relative [40, 62, 35, 78, 55, 92, 48] %, `nextMilestoneKg` 50 (7.4 kg to go, 85%), `totalSwaps` 86, `swapsPerMonth` 14 ("14/mo" on Home), period filter Day/Week/Month, history tabs Swaps / Reservations / Charging.

**Data inconsistencies in mocks (flag to product):** Home "14/mo" swaps vs receipt "Swaps this month 15" (after this swap — consistent); Wallet "No dues" vs locked screen "₹455 dues" (alternate scenario); Impact total swaps 86.

---

## 5. Shared tokens

### 5.1 Default theme

- Each DC file has prop `theme: enum ['dark','light']`. The `*Light` files default to `'light'`; the original (dark) files default to `'dark'` (`Home.dc.html` default `"dark"`). The Dark row is the canvas's primary row (y = 0), so **Dark is the product default**; the app must also support Light and **System** (follow OS dark mode) via the Appearance sheet.
- Accent `acc` `#C8F560` (lime) is identical in both themes. On light backgrounds, lime-coloured **text/icons** use `accText` `#4A6A00` for contrast; text on lime fills is always `#0A0C0F`.

### 5.2 Theme token objects

Canonical core (from `Home.dc.html`, verbatim):

```js
const T = {
  dark:{bg:'#0A0C0F',surf:'#14171C',surf2:'#1D2128',line:'rgba(255,255,255,0.08)',text:'#F3F5F6',mute:'#9AA3AD',acc:'#C8F560',accText:'#C8F560',chip:'rgba(200,245,96,0.12)',warn:'#FFB547',hero:'#16191F',stack1:'#111418',stack2:'#0E1114',bar:'rgba(20,23,28,0.88)',ped:'#1D2128',pedRim:'rgba(255,255,255,0.12)',spot:'rgba(214,222,230,0.22)',rimLight:'drop-shadow(0 0 1px rgba(255,255,255,0.55)) drop-shadow(0 0 14px rgba(255,255,255,0.18))'},
  light:{bg:'#EDEFEA',surf:'#FFFFFF',surf2:'#E3E6E0',line:'rgba(10,12,15,0.09)',text:'#0E1013',mute:'#56606B',acc:'#C8F560',accText:'#4A6A00',chip:'rgba(74,106,0,0.10)',warn:'#9A5B00',hero:'#0E1013',stack1:'#F6F7F3',stack2:'#FAFBF8',bar:'rgba(255,255,255,0.9)',ped:'#F3F5F0',pedRim:'rgba(10,12,15,0.10)',spot:'transparent',rimLight:'none'}
};
```
(`HomeLight` omits `spot`/`rimLight` — light Home has no spotlight/rim glow.)

Merged full token set (union across all files). Where files disagree the per-file value is listed.

| Token | Dark | Light | Used for / files |
|---|---|---|---|
| bg | #0A0C0F | #EDEFEA | screen background (all) |
| surf | #14171C | #FFFFFF | cards (all) |
| surf2 | #1D2128 | #E3E6E0 (Stations: **#D9DDD5**) | secondary fills, tracks, handles |
| surf2s | #1A1E24 | #FFFFFF | Battery-sheet metric tiles |
| line | rgba(255,255,255,0.08) | rgba(10,12,15,0.09) | 1 px borders/dividers |
| lineStrong | rgba(255,255,255,0.2) | rgba(10,12,15,0.25) | dashed charger-slot border (Reserve) |
| text | #F3F5F6 | #0E1013 | primary text |
| mute | #9AA3AD | #56606B | secondary text |
| acc | #C8F560 | #C8F560 | accent fills |
| accText | #C8F560 | #4A6A00 | accent text/icons/strokes |
| chip | rgba(200,245,96,0.12) | rgba(74,106,0,0.10) | accent chip backgrounds |
| warn | #FFB547 | #9A5B00 | warning text/LED |
| warnText | #FFB547 | #9A5B00 | Stations "Tight" |
| warnFill | #FFB547 | #E09A2E | Support ticket progress |
| crit | #FF7A7A (Main, Station: #FF6B6B) | #B42727 (Station: **#D04545**) | errors, destructive |
| critText | #FF6B6B | #B42727 | Stations out-of-range |
| critBg | rgba(255,107,107,0.12) | rgba(180,39,39,0.08) | Swap locked banner |
| critSoft | rgba(255,107,107,0.35) | rgba(208,69,69,0.30) | fault-bay segments |
| okBg | rgba(200,245,96,0.10) | rgba(74,106,0,0.08) | Receipt CO₂ card |
| hero | #16191F | #0E1013 (Impact: #FFFFFF) | dark hero cards |
| heroLine / heroText / heroMute / heroAcc | transparent / #F3F5F6 / #A3ABB4 / #C8F560 | rgba(10,12,15,0.09) / #0E1013 / #56606B / #4A6A00 | Impact CO₂ card |
| barSoft | rgba(200,245,96,0.28) | #E2EFBC | Impact non-highlight bars |
| stack1 / stack2 | #111418 / #0E1114 | #F6F7F3 / #FAFBF8 | Home card-deck peeks |
| bar | rgba(20,23,28,0.88) | rgba(255,255,255,0.9) (StationsMap 0.92) | floating nav / map controls (blur 18) |
| sheet | #111418 | #F7F8F5 | bottom sheets |
| ped / pedRim | #1D2128 / rgba(255,255,255,0.12) | #F3F5F0 / rgba(10,12,15,0.10) | scooter pedestal |
| spot | rgba(214,222,230,0.22) (Splash 0.16) | transparent (Splash rgba(255,255,255,0.9)) | spotlight behind scooter |
| rimLight | drop-shadow(0 0 1px rgba(255,255,255,0.55)) drop-shadow(0 0 14px rgba(255,255,255,0.18)) (Splash: 0.5 / 16px / 0.14) | none | scooter rim glow |
| ghost | rgba(255,255,255,0.06) | rgba(10,12,15,0.06) | Splash ghost wordmark |
| btn / btnText | #F3F5F6 / #0A0C0F | #0E1013 / #F3F5F6 | Splash CTA |
| logoGo | #C8F560 | #4E9A12 | "GO" of wordmark |
| glow | rgba(200,245,96,0.22) (Reserve 0.18) | rgba(110,150,0,0.25) (Reserve rgba(160,210,40,0.14)) | Sign-in battery shadow / Reserve glow |
| halo | rgba(200,245,96,0.22) | rgba(170,220,40,0.4) | Charging ring glow |
| ringTrack | #1D2128 | #E3E6E0 | Reserve ring track |
| ringCase | transparent | transparent | (unused) |
| ringShadow | drop-shadow(0 0 14px rgba(200,245,96,0.35)) drop-shadow(0 0 3px rgba(0,0,0,0.6)) | drop-shadow(0 0 12px rgba(120,170,0,0.35)) drop-shadow(0 0 4px rgba(10,12,15,0.18)) | Reserve ring |
| noteIcon | #FFB547 | #B86E00 | Reserve clock note |
| casing | #C9CED3 | #2A2F37 | battery glyph outline |
| chargeFill | rgba(200,245,96,0.35) | rgba(140,190,20,0.45) | legend "Charging" |
| resv / resvInk | #E4E8EB / #0A0C0F | #2A2F37 / #FFFFFF | reserved bay |
| emptyLine | rgba(255,255,255,0.14) | rgba(10,12,15,0.14) | empty bay casing |
| emptySlot | rgba(255,255,255,0.34) (Swap: 0.30) | rgba(10,12,15,0.30) | empty bay dashed segments |
| pill | #2A2F37 | #FFFFFF | selected cabinet tab |
| track | #1A1E24 | #E3E6E0 | Stations filter track |
| frame / tower | #16191F | #FFFFFF | swap explainer / cabinet panels |
| door | #1D2128 | #F1F3EE | cabinet doors |
| slot | rgba(255,255,255,0.14) | rgba(10,12,15,0.14) | door handle bar |
| seg | #C8F560 | #9BCB2A | explainer pack segments |
| doorC | rgba(255,255,255,0.10) | rgba(10,12,15,0.12) | explainer door overlay |
| body / bay | #1D2128 / #14171C | #EEF0EB / #FFFFFF | explainer cabinet body / cells |
| map | #101318 | #EEF0F2 | map land |
| road / roadMinor | #1C2129 / #1E232A | #F7F8F5 / #F7F8F5 | map roads |
| roadMajor / roadCase | #232830 / #1A1E24 | #FFFFFF / #DDE1E5 | map road fill / casing |
| hwy / hwyCase | #3A3524 / #2A271C | #FCEFC7 / #E2C987 | highways (defined, unused) |
| water / park / block | #0D1A24 / #12201A / #171B21 | #CFE5F2 / #D3EFD8 / #E4E7EA | map areas |
| metro / metroLabel | #7D6FC0 / #5DA6E8 | #8A79C9 / #2F7BC4 | metro |
| areaLabel / roadLabel / waterLabel / poiLabel | #8A939D / #77808A / #5D8AA3 / #6F9A5A | #5E666F / #7A828B / #4F8DB5 / #4E9A5E | map labels |
| routeCase | #2E3A12 | #4A6A00 | route casing (defined) |
| hubBg / hubText / hubMute | #16191F / #F3F5F6 / #9AA3AD | #FFFFFF / #0E1013 / #56606B | pin tooltip |
| mkBg | #22272F | #FFFFFF | map marker disc |
| pin | #1D2128 | #FFFFFF | (unused label pin) |
| chipOn / chipOnText | #F3F5F6 / #0A0C0F | #0E1013 / #FFFFFF | selected map filter chip |
| card / cardText / cardMute / cardTint / cardAcc | #16191F / #F3F5F6 / #A3ABB4 / rgba(255,255,255,0.07) / #C8F560 | #FFFFFF / #0E1013 / #56606B / #F1F3EE / #4A6A00 | full-screen map station card |

Hard-coded (theme-independent) colours: `#C8F560` lime, `#0A0C0F` ink on lime, `#F3F5F6` near-white, `#0E1013` cabinet header bar, `#A3ABB4` muted-on-dark, `#FFB547` charger-only map marker, `#FFFFFF`. Scrim `rgba(5,6,8,0.55)`. Nav shadow `0 20 40 rgba(0,0,0,0.18)`.

Recommended Flutter mapping: a `SnapGoColors` ThemeExtension with the core tokens (bg, surf, surf2, line, lineStrong, text, mute, acc, accText, chip, warn, crit, critBg, okBg, bar, sheet, casing, …) and a separate `SnapGoMapColors` extension for map tokens. Resolve file conflicts by using the majority value (surf2 #E3E6E0, crit #FF7A7A/#B42727) except: bay "fault" colour in Station detail may keep #D04545 for distinguishability.

Radii scale used: 3, 6, 7, 9, 10, 11, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30/32 (sheets), 999 (pills). Common control heights: 34, 36, 38, 40, 44 (icon buttons), 46, 48, 50, 52, 56 (primary CTA in flows), 58 (hero CTA), 68 (nav).

### 5.3 Icon dictionary

The mockups inline SVG paths (24×24 viewBox, stroke icons, round caps & joins) rather than a single dict; this is the complete deduplicated set, keyed by suggested name. Default stroke width 1.9–2.2 depending on context (noted in §3). "filled" icons use `fill` instead of stroke.

```js
const ICONS = {
  // navigation / tabs
  home:        'M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z',
  pin:         'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z',
  pinSimple:   'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21z',          // "In range" filter, distance
  activity:    'M3 12h4l3-8 4 16 3-8h4',
  wallet:      'M3 7a2 2 0 0 1 2-2h13v4M3 7v10a2 2 0 0 0 2 2h15V9H5a2 2 0 0 1-2-2zM16 14h1',
  headset:     'M4 14v-2a8 8 0 0 1 16 0v2M4 14a2 2 0 0 0 2 2h1v-5H6a2 2 0 0 0-2 2zM20 14a2 2 0 0 1-2 2h-1v-5h1a2 2 0 0 1 2 2zM18 16c0 2.5-2.5 4-6 4',
  headsetSmall:'M4 14v-2a8 8 0 0 1 16 0v2M4 14a2 2 0 0 0 2 2h1v-5H6a2 2 0 0 0-2 2zM20 14a2 2 0 0 1-2 2h-1v-5h1a2 2 0 0 1 2 2z', // Sign-in "Need help?" (no mic)
  // chevrons / arrows
  chevronLeft: 'M15 6l-6 6 6 6',
  chevronRight:'M9 6l6 6-6 6',
  chevronDown: 'M6 9l6 6 6-6',
  arrowRight:  'M5 12h14M13 6l6 6-6 6',
  arrowDown:   'M12 4v14M6 12l6 6 6-6',
  arrowUp:     'M12 20V6M6 12l6-6 6 6',
  arrowUpThin: 'M12 19V5M6 11l6-6 6 6',          // wallet top-up
  // actions
  bolt:        'M13 2L4 14h7l-1 8 9-12h-7z',      // usually filled
  plug:        'M7 3v5M17 3v5M5 8h14v3a7 7 0 0 1-14 0zM12 18v3',
  swap:        'M4 9h13l-3-3M20 15H7l3 3',
  bookmark:    'M6 3h12v18l-6-4-6 4z',            // Reserve
  scan:        'M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M4 12h16',
  map:         'M9 4L3 6v14l6-2 6 2 6-2V4l-6 2zM9 4v14M15 6v14',
  navigate:    'M3 11l18-8-8 18-2-8z',
  qr:          'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h2v2h-2zM18 14h2v2h-2zM14 18h2v2h-2zM18 18h2v2h-2z',
  keypad:      'M5 7h14v10H5zM8 12h.01M12 12h.01M16 12h.01',   // OTP / "card, NFC or OTP"
  card:        'M3 6h18v12H3zM3 10h18M7 15h3',
  nfc:         'M6 8a8 8 0 0 1 0 8M10 6a12 12 0 0 1 0 12M14 4a16 16 0 0 1 0 16',
  bell:        'M6 8a6 6 0 1 1 12 0c0 7 3 8 3 8H3s3-1 3-8M10 20a2 2 0 0 0 4 0',
  phone:       'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2',
  pencil:      'M4 20h4L19 9l-4-4L4 16zM14 6l4 4',
  logout:      'M15 4h4a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-4M10 16l-4-4 4-4M6 12h10',
  close:       'M6 6l12 12M18 6L6 18',
  check:       'M5 12l5 5L20 7',
  plus:        'M12 5v14M5 12h14',
  minus:       'M5 12h14',
  list:        'M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01',
  filter:      'M4 6h16M7 12h10M10 18h4',          // "All"
  expand:      'M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5',
  collapse:    'M9 4v5H4M15 4v5h5M9 20v-5H4M15 20v-5h5',
  searchTail:  'M20 20l-4-4',                       // + <circle cx=11 cy=11 r=7>
  crosshair:   'M12 2v3M12 19v3M2 12h3M19 12h3',     // + <circle cx=12 cy=12 r=4>
  spinnerArc:  'M12 3a9 9 0 0 1 9 9',
  dots:        'M5 12h.01M12 12h.01M19 12h.01',
  // status / data
  road:        'M4 19h4l4-14h4l4 14M12 9v2M12 15v2',  // range
  heart:       'M20.8 8.6a5 5 0 0 0-8.8-3.2 5 5 0 0 0-8.8 3.2c0 5.4 8.8 11.4 8.8 11.4s8.8-6 8.8-11.4z', // health
  thermometer: 'M12 3v11M9 18a3 3 0 1 0 6 0c0-1.3-.8-2.4-2-2.8V3',
  history:     'M4 12a8 8 0 1 0 3-6.2M4 4v4h4',      // cycles / refund
  clock:       'M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z',
  clockHands:  'M12 7v5l3 2',                        // + <circle cx=12 cy=12 r=9> (Reserve note)
  info:        'M12 11v5M12 8v.5',                   // + <circle cx=12 cy=12 r=9>
  calendarTop: 'M4 10h16M9 3v4M15 3v4',              // + <rect x=4 y=5 width=16 height=15 rx=2>
  calendarAlt: 'M4 5h16v15H4zM4 10h16M9 3v4M15 3v4', // "Plan active" check
  batteryH:    'M3 8h16v8H3zM21 11v2M7 11v2',
  leaf:        'M5 21c0-9 5-15 15-16-1 10-7 15-15 16zM5 21l8-8',
  moon:        'M12 3a9 9 0 1 0 9 9 7 7 0 0 1-9-9z',
  shieldCheck: 'M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6zM9 12l2 2 4-4',
  lock:        'M8 11V8a4 4 0 0 1 8 0v3M6 11h12v9H6z',
  unlock:      'M8 11V8a4 4 0 0 1 7.5-2M6 11h12v9H6z',
  alertMark:   'M12 5v9M12 19v.5',
  user:        'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0',
  idCard:      'M4 5h16v14H4zM8 10a2 2 0 1 0 4 0 2 2 0 0 0-4 0M7 16c1-2 5-2 6 0M15 9h3M15 13h3',
  scooterSmall:'M5 18a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM19 18a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM7 16h8l3-7h-4M14 9l-2-4h-3',
  scooter:     'M2 17a3 3 0 1 0 6 0a3 3 0 1 0-6 0M16 17a3 3 0 1 0 6 0a3 3 0 1 0-6 0M5 17l4-7h6l4 7M9 10 7 6H4',
  door:        'M5 21V4a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v17M3 21h18M15 12h.01',
  wifiOff:     'M2 8a15 15 0 0 1 20 0M5 12a10 10 0 0 1 14 0M3 3l18 18',
};
// Non-path icons: stop = <rect x=6 y=6 width=12 height=12 rx=2> filled; map metro glyph = 'M-2.6 1.5 L-2.6 -1.5 L0 0.6 L2.6 -1.5 L2.6 1.5' on r=5 circle.
```

Per-file notes: tab icons (home, pin, activity, wallet, headset) defined in JS `tabDefs` of Home/HomeBattery/Stations/Impact/Wallet/Support; quick-action icons in Home `actions`; filter icons in Stations/StationsMap; issue icons in Support `issues`; transaction icons in Wallet (`bolt`, `arrowUpThin`, `plug`, `history`); Account `rows` (moon, bell, wallet, headset); Station bay badges (`lock`, `alertMark`); Charging/StationsMap stats (`clock`, `bolt`, `road`/`plug`, `pinSimple`). `headsetSmall` only on Sign-in; `scooter`/`spinnerArc` only on Swap 07a.

### 5.4 Motion summary

| Name | Spec | Where |
|---|---|---|
| fu | fade + translateY 18→0, .9 s cubic-bezier(.16,1,.3,1); stagger .08 s | all screens entry |
| ride / bob | scooter slide-in then idle float | Splash, Home, Account |
| glowp | pedestal glow opacity .55↔1, scale 1↔1.05, 3.2 s | Splash, Home |
| ring | SoC ring draw from 0, 1.8 s | Home, Charging |
| dot | opacity 1↔.3, 1.4 s | status dots (Parked, Open now, In progress) |
| sweep | lime segment circling the "best" card border, 5.2 s lap | Home |
| pulse / drop / draw | map user pulse 2.2 s, ETA bubble drop .8 s, route draw 1.6 s | Stations, Map |
| hubcard | tooltip fade/slide .2–.25 s on hover/focus | map pins |
| zoomin / fd | map zoom 1.15→1 1.2 s; controls fade-down .8 s | Full-screen map |
| pop | scale .7/.4 → 1 overshoot | bays, checks, success icons |
| seg1–5 | charging bay segments fill sequentially, 3 s loop | Station detail |
| breathe / spin / tick | Reserve glow 3 s, dotted ring 20 s rotation, ring offset 1 s linear per tick | Reservation |
| cyc (8 s) | full swap explainer choreography | Swap 07a |
| scanline | 2.4 s up/down | Scan |
| dots | 3-dot loader 1.2 s | Checking |
| arrow | 8 px vertical bob 1.2 s | Return/Pickup/Fit |
| glow (bay) | target door pulse 1.8 s | Return/Pickup |
| toast | 3.2 s in-hold-out | Receipt |
| shine / wave | balance card shine 3.5 s, wave morph 6 s | Wallet |
| growy / grow | chart bars and progress bars grow | Impact, Support |
| leaf | ±6° sway 4 s | Impact |
| ringa / pick | pulsing ring on call button / selected theme radio | Support, Appearance |
| scrim / sheet | scrim fade .5 s, sheet slide-up .7 s | Battery sheet, Appearance sheet |
| halo / float / cell / caret | sign-in battery illustration and OTP caret | Sign in |
| zap / flow | charging bolt pulse, energy dash flow | Charging |
