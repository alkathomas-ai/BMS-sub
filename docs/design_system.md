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

The font is Urbanist, bundled in `bms_theme` as static weights 400 to 800,
plus Bold and ExtraBold italic for the brand mark. The variable font was cut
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
| `BmsButton` | primary (lime), secondary, danger, dangerSoft, ghost, inverse; loading and leading-icon support. |
| `BmsNavBar` | Floating pill: 16 px side inset, 24 px from the bottom, 68 tall, radius 26, blurred `bar`. The active tab is a lime pill with its label. Pages reserve `BmsNavBar.reservedHeight` (108). |
| `BmsCard`, `BmsHeroCard`, `BmsKpiTile`, `BmsRing`, `BmsProgressBar` | Cards and metrics. |
| `BmsStatusChip`, `BmsFilterChip`, `BmsSegmented` | Status and filter controls. |
| `BmsBatteryCell` | Cabinet bay cell: casing, SoC segments, fault and empty states. |
| `BmsListRow`, `BmsKeyValue`, `BmsTimeline`, `BmsSwitchRow`, `BmsCheckRow` | Rows. |
| `BmsTextField`, `BmsOtpField` | Inputs (the OTP field takes a length: 4 or 6). |
| `BmsPage`, `BmsPageHeader`, `BmsGreetingHeader`, `BmsSectionLabel` | Page scaffolding. |
| `BmsEmptyState`, `BmsErrorState`, `BmsSkeleton`, `BmsLoadingList`, `BmsBanner(.offline)` | Required UI states. |
| `showBmsSheet`, `showBmsConfirm`, `showBmsToast` | Bottom sheets, confirmations and toasts. |

### Rules

* Use tokens. A hex colour in app code is a bug, except for app-level token extensions.
* Use components before writing new ones. If two apps need the same composite, move it to `bms_widgets`.
* Every data screen covers loading, empty, error-with-retry and (where the design shows it) offline.
* Copy comes from the artifacts verbatim, including the middle-dot separators (`Station1 · C1 · Bay 4`).
