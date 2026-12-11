# Maps (Google Maps via `bms_maps`)

Google Maps support is split in two:

* **`packages/bms_maps`** holds the plumbing every app can share: a map
  widget, marker and route types, a controller wrapper, marker-icon
  rendering and the build-time key check.
* **Each app** owns everything you can see on its map: the screen layout,
  controls, pin artwork, colours, map style, its own data models and
  business rules.

Only the **Rider** app uses maps today, so it is the only app that depends
on `bms_maps`. Station Manager and Service do not depend on it.

The API key is **never committed**. Without a key, the Rider app keeps its
stylised Kochi map (`KochiMap`), exactly as before. With a key, it shows a
real Google map with the same stations.

---

## 1. What is in `bms_maps`

```
packages/bms_maps/
├── pubspec.yaml               # the only place google_maps_flutter is declared
├── lib/bms_maps.dart          # public API (also re-exports LatLng, LatLngBounds,
│                              # BitmapDescriptor, CameraPosition, MapType)
└── lib/src/
    ├── bms_map.dart           # BmsMap widget
    ├── bms_map_controller.dart# BmsMapController
    ├── map_types.dart         # BmsMapMarker, BmsMapPolyline, boundsOf()
    ├── marker_icons.dart      # BmsMarkerIcons (draw your own pins)
    └── maps_config.dart       # BmsMapsConfig (was a key supplied?)
```

| API | Purpose |
|---|---|
| `BmsMap` | A `GoogleMap` with no chrome of its own. The platform zoom buttons, toolbar, compass and my-location button are off, so each app overlays its own controls. Takes `initialTarget`, `initialZoom`, `markers`, `polylines`, `style` (Google style JSON), `padding`, `onMapCreated`, `onTap`, `onCameraMove` (camera centre, for centre-pin pickers), `onCameraIdle`, `captureGestures`, `interactive`, `minZoom` / `maxZoom`, `showMyLocation`, `liteMode`. |
| `BmsMapMarker` | A pin as data: `id`, `position`, `icon`, `anchor`, `title` / `snippet` (info window), `zIndex`, `onTap`. `toMarker()` converts it for Google. |
| `BmsMapPolyline` | A line: `id`, `points`, `color`, `width`, `dashed`, `onTap`. |
| `boundsOf(points)` | The smallest `LatLngBounds` containing every point. |
| `BmsMapController` | `moveTo`, `zoomTo`, `zoomBy`, `fitPoints`, `showInfo` / `hideInfo`, `zoomLevel`, plus `raw` for anything not wrapped. `zoomForScale(base, scale)` turns a relative zoom (1×, 2×) into a Google zoom level. |
| `BmsMarkerIcons.fromPainter` | Renders app-drawn `Canvas` artwork into a marker bitmap at the device pixel ratio. |
| `BmsDirections` | Opens turn-by-turn directions in Google Maps through a universal maps URL (`/maps/dir/?api=1`), two-wheeler by default. It opens the Google Maps app when installed and the browser otherwise, so it also works on phones without Google Play services. Needs no API key. `uri()` builds the URL; `open()` launches it and returns `false` instead of throwing. |
| `BmsMap.debugMapBuilder` | Tests only. Replaces the native map view, which can't run in widget tests, with a placeholder. Reset it to `null` afterwards. |
| `BmsMapsConfig.sharedKeyPresent` | Compile-time `true` when `GOOGLE_MAPS_API_KEY` was passed as a dart-define. |

**Rules for the package.** It must not import `bms_theme`, `bms_widgets`
or any app. It must not contain colours, pin designs, map styles or domain
models (stations, packs, work orders). If something is only useful to one
app, keep it in that app.

### Gestures inside scroll views

`captureGestures` sets how the map shares gestures with a scroll view
around it:

* `false` (default): an enclosing `ListView` keeps vertical drags, and taps
  still reach the markers. The Rider *Stations* tab uses this because its
  map sits at the top of the station list.
* `true`: the map claims every pan and pinch. Use it for full-screen maps.

---

## 2. What stays in the Rider app

| File | Contents |
|---|---|
| `lib/core/config/maps_config.dart` | `riderGoogleMapsEnabled` (did this build get a key?) and `riderDemoLocation` (fixed demo rider position until device location is added) |
| `lib/features/stations/presentation/widgets/stations_map.dart` | `StationsMap`: picks the Google map or `KochiMap`. Also holds Rider's pin artwork (best station, swap, charge-only, rider dot), the dashed lime line to the recommended station, and the light / dark map styles. |
| `lib/features/stations/presentation/widgets/kochi_map.dart`, `kochi_map_data.dart` | The stylised map, **unchanged**. It is still used when there is no key, and in tests. |
| `lib/features/stations/domain/station_models.dart` | `RiderStation` gains optional `lat` / `lng` (WGS84) and `hasLocation`. `mapX` / `mapY` stay for the stylised map. |
| `lib/core/mock/rider_mock_store.dart` | Real Kochi coordinates for the 8 mock stations |
| `pages/stations_page.dart`, `pages/stations_map_page.dart` | Use `StationsMap` instead of `KochiMap`. Search, filter chips, zoom stack, cards and navigation are unchanged. |

### Navigate buttons

Every *Navigate* button (Home station card, full-screen map station card,
reservation hold) calls `navigateToStation`
(`features/stations/presentation/widgets/navigate_to_station.dart`), which
opens `BmsDirections` to the station's `lat` / `lng`, or to its name and
address when it has no coordinates. If nothing can open the link, the rider
sees "Couldn’t open Google Maps". On Android 11+ the manifest's `<queries>`
declares `VIEW https` so the launcher can resolve the maps app.

### Behaviour on the Google map

* **Same stations, same filters.** The full-screen map shows
  `state.visible`; the tab shows all stations.
* **Pin taps work as before.** On the tab, a tap opens the station detail.
  On the full-screen map, a tap selects the station and shows its card.
* **Selected station.** It shows Google's info window (name, packs or
  chargers, distance) in place of the stylised tooltip.
* **Zoom stack.** `+` / `−` map the existing relative zoom (0.75×–2×) to
  Google zoom levels around a base of 13. The centre button moves back to
  the rider's position.
* **Dashed line to the recommended station.** It is a straight dashed line,
  not a road route. Turn-by-turn routes would need the Directions API.
* **Theme.** Light and dark map styles follow the app theme. Pin artwork is
  re-rendered when the theme or pixel density changes.
* **Overlays.** `mapPadding` keeps the Google logo and camera centre clear
  of the search header and the selected-station card. The Maps terms of
  service require the logo to stay visible.

---

## 3. How the API key flows (no key in git)

```
config/env/dev.local.json   (git-ignored: config/env/*.local.json)
  { ..., "GOOGLE_MAPS_API_KEY": "<your key>" }
        │  flutter run/build --dart-define-from-file=…/dev.local.json
        ▼
Flutter tool ──► Dart: String.fromEnvironment(...)  ──► riderGoogleMapsEnabled (bool only)
            └──► Gradle property "dart-defines" (base64 KEY=VALUE list)
                    │  apps/rider_app/android/app/build.gradle.kts decodes it
                    ▼
                manifestPlaceholders["googleMapsApiKey"]
                    ▼
AndroidManifest.xml  <meta-data android:name="com.google.android.geo.API_KEY"
                                android:value="${googleMapsApiKey}"/>
```

* **Lookup order.** Gradle and Dart both check `RIDER_GOOGLE_MAPS_API_KEY`
  first (Rider only), then the shared `GOOGLE_MAPS_API_KEY`. Because both
  read the same dart-defines, the app opens a Google map **only** when the
  manifest really has a key. Without a key, the Maps SDK would crash on
  start-up.
* **Per-app keys.** Each app can use its own restricted key
  (`RIDER_…`, later `STATION_…`, `SERVICE_…`). One shared key also works.
* **Without a key** (plain `dev.json`, staging / prod as committed, tests),
  the placeholder is empty and Rider shows `KochiMap`.
* **Only a boolean reaches Dart.** Dart compares the key with `''` in a
  `const`, so only the result ends up in the Dart code. An Android Maps key
  is always readable inside the APK's manifest; it is protected by
  restricting it in Google Cloud (see section 5), not by hiding it.

---

## 4. Local development: providing your key

1. Create `config/env/dev.local.json` by copying `dev.json`, then add the
   key. This file is git-ignored; never put the key in `dev.json`,
   `staging.json` or `prod.json`.

   ```json
   {
     "BMS_ENV": "dev",
     "BMS_API_BASE_URL": "http://10.0.2.2:8080/api/v1",
     "BMS_REALTIME_URL": "ws://10.0.2.2:8080/ws",
     "BMS_USE_MOCKS": true,
     "BMS_LOG_LEVEL": "debug",
     "GOOGLE_MAPS_API_KEY": "<your key>"
   }
   ```

   To give Rider its own key, add `"RIDER_GOOGLE_MAPS_API_KEY": "<key>"`.
   It takes precedence over the shared key.

2. Run or build with that file:

   ```
   cd apps/rider_app
   flutter run --flavor dev --dart-define-from-file=../../config/env/dev.local.json
   flutter build apk --debug --flavor dev --dart-define-from-file=../../config/env/dev.local.json
   ```

   The `melos run build:*` scripts use the committed `dev.json`, so they
   build **without** Google Maps.

3. Check that it worked. The *Stations* tab should show Google tiles with
   lime and amber Rider pins. If you still see the stylised map, the build
   didn't receive a key; check the file name and the
   `--dart-define-from-file` path. A grey map with pins means the key was
   rejected; see Troubleshooting.

4. **CI / release.** Don't write the key into a committed file. Either
   generate a `*.local.json` from a secret during the job, or pass
   `--dart-define=GOOGLE_MAPS_API_KEY=$MAPS_KEY` alongside
   `--dart-define-from-file=…/prod.json`.

---

## 5. Google Cloud setup (once per key)

1. In Google Cloud Console, pick a project and enable **Maps SDK for Android**.
2. Under **APIs & Services → Credentials**, create an API key.
3. Restrict the key:
   * **Application restrictions → Android apps.** Add one entry for each
     package name and signing certificate SHA-1 that will use it.

     | App | Package names |
     |---|---|
     | Rider | `com.ice.bms.rider.dev`, `com.ice.bms.rider.stg`, `com.ice.bms.rider` |
     | Station Manager (later) | `com.ice.bms.station.dev`, `.stg`, `com.ice.bms.station` |
     | Service (later) | `com.ice.bms.service.dev`, `.stg`, `com.ice.bms.service` |

     Get the debug SHA-1 with
     `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`.
     For release, use the keystore from `android/key.properties`, or
     `cd apps/rider_app/android && ./gradlew :app:signingReport`. If the app
     is distributed through Play App Signing, use the SHA-1 from the Play
     Console.
   * **API restrictions:** allow only *Maps SDK for Android*.
4. Billing must be enabled on the project for map tiles to load.

---

## 6. Android setup per app

### Rider (done)

* `apps/rider_app/pubspec.yaml`: `bms_maps: any`.
* `apps/rider_app/android/app/build.gradle.kts`:
  * decodes the `dart-defines` Gradle property;
  * resolves `RIDER_GOOGLE_MAPS_API_KEY`, then `GOOGLE_MAPS_API_KEY`;
  * sets `manifestPlaceholders["googleMapsApiKey"]` in `defaultConfig`, so
    every flavor gets it.
* `apps/rider_app/android/app/src/main/AndroidManifest.xml`:
  `<meta-data android:name="com.google.android.geo.API_KEY" android:value="${googleMapsApiKey}"/>`
  inside `<application>`.
* `INTERNET` permission: already present.
* Location permission: **not** added. The map uses a fixed demo rider
  position. When real location is added, declare
  `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`, request them at
  runtime (for example with a permission plugin in the app), then pass
  `showMyLocation: true`.
* `minSdk`: `google_maps_flutter_android` needs API 24, which matches
  `flutter.minSdkVersion` on Flutter 3.38.

### Station Manager / Service (when a map is needed)

1. Add `bms_maps: any` to the app's `pubspec.yaml`, then run
   `flutter pub get` at the repo root.
2. Copy the `dartDefines` / `googleMapsApiKey` block from Rider's
   `build.gradle.kts`. Change the first name to `STATION_GOOGLE_MAPS_API_KEY`
   or `SERVICE_GOOGLE_MAPS_API_KEY`, and add the `manifestPlaceholders`
   line to `defaultConfig`.
3. Add the same `com.google.android.geo.API_KEY` `<meta-data>` to the app's
   `AndroidManifest.xml`.
4. Add the matching Dart check to the app:
   ```dart
   const stationGoogleMapsEnabled =
       String.fromEnvironment('STATION_GOOGLE_MAPS_API_KEY') != '' || BmsMapsConfig.sharedKeyPresent;
   ```
   Only build a `BmsMap` when it is `true`, and show a fallback otherwise.
5. Build the screen in the app, with its own controls, pins (drawn with
   `BmsMarkerIcons.fromPainter`) and style JSON. The station model already
   has `lat` / `lng` in `bms_models`.
6. Add the app's package names to the key restrictions (section 5).

### iOS / web

The apps are Android-only, so nothing is set up for these. iOS would need
`GMSServices.provideAPIKey` in `AppDelegate`; web would need the Maps
JavaScript API script tag.

---

## 7. Integration steps, in the order they were done

1. **Surveyed the existing map.**
   * `KochiMap` is a `CustomPaint` port of the design artifact's SVG, in a
     390 × 476 design space. It has the user dot, an animated route to the
     best station, an ETA bubble, pins, a tooltip and relative zoom.
   * Stations carried only `mapX` / `mapY` (design-space positions) and no
     coordinates.
   * Only Rider has a map. Station Manager and Service have none.
2. **Created `packages/bms_maps`.** It contains `pubspec.yaml` (Flutter +
   `google_maps_flutter ^2.18.1`, `resolution: workspace`), `.gitignore`,
   the five source files above, and `test/bms_maps_test.dart`.
3. **Moved the dependency.**
   * Removed `dependencies: google_maps_flutter` from the root
     `pubspec.yaml`. A workspace root should not carry app dependencies.
   * Added `packages/bms_maps` to `workspace:`.
   * Added `bms_maps: any` to **Rider only**.
   * Ran `flutter pub get` at the root.
4. **Added coordinates to the Rider domain.**
   * Added optional `lat` / `lng` to `RiderStation` (parsed from JSON, so
     the backend can send them) and `hasLocation`.
   * Gave the 8 mock stations real Kochi positions.
   * Kept `mapX` / `mapY`, because the stylised map still needs them.
5. **Added Rider's map switch.**
   * `riderGoogleMapsEnabled` and `riderDemoLocation` go in
     `core/config/maps_config.dart`.
   * The `StationsMap` widget renders `KochiMap` with identical arguments
     when there is no key, or a `BmsMap` with Rider's pins, line and styles
     when there is one.
6. **Updated the two station pages.**
   * Swapped `KochiMap` for `StationsMap`.
   * The tab map leaves vertical drags to the list. The full-screen map
     captures gestures, gets `mapPadding`, and has a `centerRequest`
     counter so the centre button re-centres the Google camera.
7. **Configured Android for Rider.** Gradle decodes the dart-defines into
   a manifest placeholder, and the manifest declares
   `com.google.android.geo.API_KEY`.
8. **Tests.**
   * `bms_maps`: marker and polyline conversion, `boundsOf`,
     `zoomForScale`, `BmsMap` conversion, no key in tests, and pin
     rendering size.
   * Rider `test/widget/stations_map_test.dart` checks:
     * the stylised map is the default without a key, and its pin taps
       still work;
     * mock stations have real coordinates;
     * `lat` / `lng` are optional in JSON;
     * with a key, `StationsMap` builds `BmsMap` with gesture capture, the
       dashed line and every station plus the rider as markers. This uses
       `BmsMap.debugMapBuilder`, because the native view can't run in
       widget tests.
9. **Verified.**
   * `flutter analyze --fatal-infos` and the test suites pass.
   * The Rider dev APK was built twice:
     * with `dev.local.json`, the merged manifest contains the 39-character
       key;
     * with `dev.json`, the value is empty.
10. **Docs.** Wrote this file and linked it from the README, the setup
    guide, the project structure and the architecture "Environments and
    security" section.

---

## 8. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| Stylised map, even though you have a key | The build didn't get the dart-define. Use `--dart-define-from-file=../../config/env/dev.local.json` and check that the key name is spelled exactly `GOOGLE_MAPS_API_KEY` or `RIDER_GOOGLE_MAPS_API_KEY`. |
| Grey map, pins visible, `Authorization failure` in `adb logcat` | The key isn't allowed for this package name + SHA-1 (for example the `.dev` id is missing from the restriction), *Maps SDK for Android* isn't enabled, or billing is off. |
| Changed key not picked up | Run `flutter clean` in the app, or change any dart-define, then rebuild. Gradle caches the merged manifest. |
| Crash `API key not found` | The manifest is empty but a `GoogleMap` was created. Only build `BmsMap` behind the app's `…GoogleMapsEnabled` const. |
| Map won't pan inside a list | That is intended on the Stations tab. Use the full-screen map, or pass `captureGestures: true`. |
