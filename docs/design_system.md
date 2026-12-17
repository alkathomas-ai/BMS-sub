# Design system

The source of truth is the three design artifacts (copies are in
`design/artifacts/`, with extracted specs in `docs/design-specs/`). Flutter
reproduces them; it does not reinterpret them. All three apps share one theme
package (`bms_theme`) and one component kit (`bms_widgets`).

## Tokens: `BmsTokens` (ThemeExtension)

The tokens mirror the artifacts' `T.dark` / `T.light` objects one to one.
Access them with `context.bms`.

| Token | Dark | Light | Use |
|---|---|---|---|
| bg | `#0A0C0F` | `#EDEFEA` | screen background |
| surf / surf2 | `#14171C` / `#1D2128` | `#FFFFFF` / `#E3E6E0` | cards / nested surfaces |
| line / line2 | white 8 % / 18 % | ink 9 % / 22 % | hairlines / stronger borders |
| text / mute | `#F3F5F6` / `#9AA3AD` | `#0E1013` / `#56606B` | primary / secondary text |
| acc | `#C8F560` | `#C8F560` | lime accent fills (primary button, active nav pill) |
| onAcc | `#0A0C0F` | `#0A0C0F` | text on accent |
| accText | `#C8F560` | `#4A6A00` | accent-coloured text |
| warn / warnBg | `#FFB547` / 12 % | `#9A5B00` / 10 % | warnings |
| bad / badBg | `#FF7A6B` / 12 % | `#B3261E` / 9 % | errors, critical |
| info / infoBg | `#8DBBFF` / 12 % | `#1F5FB8` / 9 % | informational |
| hero, hText, hMute, hSub, hTint, hRing, hAcc, hBar, hSel… | dark hero card | white hero card | hero / KPI cards |
| casing, seg, emptySlot, doorC | | | battery cells and cabinet drawings |
| bar | `rgba(20,23,28,.9)` | white 92 % | blurred floating nav pill |
| scrim, map, road, glow | | | sheets and maps |

`tokens.tone(BmsTone.ok | warn | bad | info | mute)` returns the `(bg, fg)`
pair the artifacts use for status chips. Work-order and issue statuses map to
tones in `WorkOrderWorkflow.tone`.

### Rider overrides

The Rider artifact differs slightly. The rider app applies these differences
with `BmsTokens.copyWith`, plus an app-level `RiderTokens` extension for its
extra map and sheet tokens:

* The light theme keeps a **dark hero** (`#0E1013`).
* The "bad" colour is `crit`: `#FF7A7A` dark and `#B42727` light.

## Typography: `BmsType`

The font is Urbanist, bundled in `bms_theme` as static weights 400 to 900,
plus Bold and ExtraBold italic for the brand mark. The rider app sets its
inline text one weight step heavier than the shared scale (and button labels
to 800 via `textTheme.labelLarge`); Black (900) is used only by the rider app. The variable font was cut
into static instances with fontTools.

| Style | Size / weight |
|---|---|
| display | 30 / 700 |
| title | 24 / 700 |
| headline | 18 / 700 |
| subtitle | 16 / 700 |
| body | 15 / 600 |
| bodySm | 14 / 500 |
| meta | 13 / 500 |
| caption | 12 / 600 |
| overline | 11 / 700, tracked |
| button | 15 / 700 |
| metric | tabular figures for KPIs |

## Spacing, radius, size, motion

* **Space.** 4, 6, 8, 10, 12, 14, 16, 20, 24. Page padding is 20; the screen inset is `20, 12, 20, 24`.
* **Radius.**
  * xs 6, s 10, m 12, l 16, xl 18, xxl 22
  * hero 28, pill 999
* **Size.**
  * buttons 56 (small 44); inputs 56
  * icon tile 40; minimum touch target 44
* **Motion.** Curve `cubic-bezier(0.16, 1, 0.3, 1)`; durations 200, 450 and 900 ms.

## Components: `bms_widgets`

| Component | Notes |
|---|---|
| `BmsIcons` / `BmsIcon` | 52 stroke icons (24 × 24, 1.8 stroke) extracted from the artifacts by `tool/extract_icons.py`. `BmsIcon` also accepts raw SVG path data, which the rider app uses for its inline icons. |
| `BmsPressable`, `BmsTap` | The one way to make something pressable (`style: BmsPressStyle.filter` for filters); see *Interaction states* below. |
| `BmsButton` | primary (lime, glowing), secondary (outlined, flat), danger, dangerSoft, ghost, inverse; `loading` and `success` states, leading icon. |
| `BmsActionButton` | Runs an async action: spinner while it runs, a check and success label, then `onSuccess` (close a sheet, navigate). |
| `BmsNavBar` | Floating pill: 16 px side inset, 24 px from the bottom, 68 tall, radius 26, blurred `bar`. The active tab is a lime pill with its label. Pages reserve `BmsNavBar.reservedHeight` (108). |
| `BmsCard`, `BmsHeroCard`, `BmsKpiTile`, `BmsRing`, `BmsProgressBar` | Cards and metrics. |
| `BmsStatusChip`, `BmsFilterChip`, `BmsSegmented` | Status and filter controls. |
| `BmsBatteryCell` | Cabinet bay cell: casing, SoC segments, fault and empty states. |
| `BmsListRow`, `BmsKeyValue`, `BmsTimeline`, `BmsSwitchRow`, `BmsCheckRow` | Rows. |
| `BmsTextField`, `BmsOtpField` | Inputs (the OTP field takes a length: 4 or 6). |
| `BmsPage`, `BmsPageHeader`, `BmsGreetingHeader`, `BmsSectionLabel` | Page scaffolding. |
| `BmsEmptyState`, `BmsErrorState`, `BmsSkeleton`, `BmsLoadingList`, `BmsBanner(.offline)` | Required UI states. |
| `showBmsSheet`, `showBmsConfirm`, `showBmsToast` | Bottom sheets, confirmations and toasts. |

### Interaction states

Every tappable element in every app (buttons, links, rows, cards that open a
screen, chips, tabs, icon buttons, radio options) goes through
`BmsPressable`, or `BmsTap` / `BmsButton`, which use it. Don't use a bare
`GestureDetector` or `InkWell`. New tappables get the same feedback for free.

* **Press** (starts on finger down, like CSS `:active`. Inside a scrollable,
  a touch waits 50 ms or for release, and moving past the touch slop cancels
  it, so scrolling a list never triggers it. Only the innermost pressable
  under the finger reacts): scale 0.965, move down 1 px, darken 7% (black overlay),
  over 100 ms `cubic-bezier(0.2, 0, 0.4, 1)`. `BmsIcon`s inside scale to 0.88.
* **Release:** scale springs back over 340 ms with `cubic-bezier(0.34, 1.56,
  0.64, 1)` (a slight overshoot, < 1%). Movement and the tint ease out over
  300 ms with `cubic-bezier(0.22, 1, 0.36, 1)`. Icons spring back over 300 ms.
  A quick tap still plays the whole press.
* **Press is always seen:** the tap fires once the spring-back has brought
  the button back to full size (`BmsPressable.tapAfterRelease`, 140 ms into
  the release; ~240 ms after touch for a quick tap). Otherwise a button that
  opens a new page (Navigate, Reserve) is covered before its press shows.
  Repeat taps meanwhile are ignored. Filters still fire immediately.
* **Cards that open a screen:** the card itself is the pressable (e.g. the
  Home scooter card), not an invisible layer on top. Scale 0.98
  (`pressedScale: 0.98`) and a 2 px hover lift. Wide list rows use 0.98 too.
* **Hover** (web and desktop only, devices with a real pointer): lift 1 px,
  brighten ~4%, icons grow to 1.08x, all over 300 ms. It's off on phones
  (including the emulator's mouse), so nothing gets stuck in a hover state.
* **Focus:** a 2 px `#C8F560` outline, 3 px outside the shape. Shown for
  keyboard and accessibility focus only, never on tap. Enter and Space
  activate it, with a short press pulse.
* **Disabled:** no animation. `BmsButton` and `BmsIconButton` show a
  not-allowed cursor on web and desktop.
* **Reduce motion** (system setting; on Android also when animations are
  turned off in developer options): no scaling or movement. The tint alone
  carries the feedback, doubled to ~14% so it stays visible.
* **Performance:** only transform, offset and an overlay colour animate.
  Layout around the control never moves.
* **Primary vs secondary:** primary actions keep a static soft lime glow
  (`glow: true`; `BmsButton` primary sets it itself) and give a light haptic
  tap on press on phones. Secondary buttons stay outlined and flat.
* **Filters keep their own press** (`style: BmsPressStyle.filter`): filter
  chips, segmented filters, pill rows and filter tabs (`BmsFilterChip`,
  `BmsSegmented`, `RiderSegmented`, `SmSegmented`, `SmPillRow`,
  `SvcSegmented`, map filter chips, activity period, work-order tabs). They
  use scale 0.96, a 10% tint, a 70 ms press, a quick spring back, icons that
  dip 1.5 px, and no hover lift.
* **Selected is not pressed:** selectable options show *selected* with their
  own fill, border or check, and never glow. Selection changes are instant
  (plain `Container`, not `AnimatedContainer`). A fading deselect passed
  through a grey that looked like a press on the option you just left.
* **Independent state:** each pressable owns its own press, hover and focus
  state. In groups, give each option a key (`ValueKey(value)`).
* **Async actions:** use `BmsActionButton` (or `BmsButton`'s `loading` /
  `success` / `error`):
  * Taps are ignored while it runs, and a spinner shows.
  * On success, a check pops in with a short label ("Added", "Sent") and is
    held 650 ms. Only then does the sheet close or the screen change.
  * On failure (returns false or throws), the button turns the `bad` tone
    with an alert mark, shakes once, and resets after 1.4 s.
* **Double taps:** `BmsButton` drops a second tap within 400 ms.

### Rules

* Use tokens. A hex colour in app code is a bug, except for app-level token extensions.
* Use components before writing new ones. If two apps need the same composite, move it to `bms_widgets`.
* Every data screen covers loading, empty, error-with-retry and (where the design shows it) offline.
* Copy comes from the artifacts verbatim, including the middle-dot separators (`Station1 · C1 · Bay 4`).
