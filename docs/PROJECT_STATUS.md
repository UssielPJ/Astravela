# Project status

Last updated: 2026-12-28 (America/Mexico_City)

## Current implemented capabilities

- All Phase 7 capabilities remain: Flutter Android shell, cached Open-Meteo forecast, validated local astronomy/events, 518-star planetarium, explicit foreground location, physical compass/tracking and offline local reminders.
- Mapas is now a functional MapLibre 0.5.0 geographic explorer. Pan, pinch/controls zoom, north-up orientation, scale, point selection, locality search, saved markers, visible attribution and selected-point recentering work on Android.
- The base map is a bundled Natural Earth 1:110m regional public-domain extract. No OSM/public tile server or paid map provider is contacted, and the base works offline.
- The scientific layer is EOG Annual VIIRS Nighttime Lights V2.2 `average_masked`, year 2024, CC BY 4.0. It contains 300 numeric 1° area-weighted cells covering Mexico plus a one-cell contextual margin, derived from the 15″ EPSG:4326 source. Values remain nW/cm²/sr.
- The light layer has on/off, opacity, date, source/effective resolution, five relative-radiance colors, explicit out-of-coverage state and a legend stating that the categories are not Bortle. It does not interpolate missing coverage or invent sky brightness/SQM values.
- Map selection is virtual and does not overwrite the principal observer. Weather and astronomy run only after explicit actions. A virtual Cielo link carries location/timezone context, labels planning mode and hides physical sensor orientation.
- Saved places persist locally with stable coordinate IDs, name/note, optional elevation/timezone, delete/edit-through-resave, conditions lookup, up-to-three selection and variable-by-variable comparison. Only a place with confirmed IANA timezone can be explicitly promoted to principal observer.
- Potential-zone exploration lists lower-radiance cells with approximate great-circle distance only. It makes no road, access, ownership, protected-area, parking or safety recommendation.
- Open-Meteo caches are now per place. Weather freshness, clouds, wind, temperature/humidity and unavailable values remain separate from historical radiance and calculated twilight/lunar/planetary context. AstroScore remains DEMO.

## Geospatial source and reproducibility

- `tool/import_phase8_map_assets.dart` downloads the official Natural Earth GeoJSON and makes 300 paced/retried EOG-derived polygon aggregate requests through the independent data-geo COG/API distribution. Runtime makes none of those requests.
- `eog_vnl_2024_mexico_1deg.json`: 48,677 bytes, SHA-256 `7A07DC4E98B58C6F3F4558397A1A253E560BABDA21B5DDF20D960C8AF0049CB0`.
- `natural_earth_countries_110m_region.geojson`: 90,416 bytes, SHA-256 `9EBA8EE53FE14CD2074F9B3FEAE3C30D42E99A7F59116585BF459D280D89A4D6`.
- Natural Earth upstream snapshot SHA-256: `6866C877D39CBA9C357620878839B336D569F8C662D3CFAB4CB1DBE2D39C977F`.
- ADR 0011 records MapLibre/MapLibre GL/flutter_map evaluation, OSM tile-policy boundary, source/licence choice, aggregation semantics and future PMTiles/COG path.

## Reproducible validation evidence

- Baseline `HEAD` and `origin/main` matched `b41998d589f3f870f9c7bf33c8f2259ff216c6a2`; the pre-change Flutter suite passed 75 tests. Backend lint/build/5 tests and Firestore-emulator 4 tests also passed before implementation.
- Final `dart format --output=none --set-exit-if-changed lib test` passed with 79 files unchanged; `flutter analyze` reported no issue; the complete suite passed 86 tests.
- New deterministic coverage checks exact EOG metadata/value, units/version, cell coverage/unknown, WGS84↔Web Mercator round trip, relative categories, great-circle distance, malformed data, saved-place persistence/corruption, layer state, no network on selection, explicit conditions, astronomy integration, comparison and timezone-gated principal selection.
- Backend lint/build passed and all 5 Node tests passed. Firestore Emulator tests passed all 4 authorization/precision/server-only cases with JDK 25. Nothing was deployed.
- The final `flutter build apk --debug` passed in 261.3 seconds after the attribution-copy correction. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 260,057,272 bytes, SHA-256 `01522B38560EEBF3E50B01AE3E6BA09A03F270BEA48C3C4E12CA91951E55AC4E`.
- The APK is 44,364,813 bytes (20.6%) larger than the Phase 7 debug APK because it includes MapLibre native libraries for three Android ABIs. Package inspection: `com.astravela.astravela`, min API 24, target API 36; no background-location or exact-alarm permission is present.
- On the 1080×2400 `Medium_Phone` AVD, map semantics became available 2,471 ms after navigation in a debug/UIAutomator measurement. This includes automation overhead and is not a production startup benchmark. A settled debug snapshot reported total PSS ~456 MB/RSS ~564 MB for the whole app. `gfxinfo` saw only 7 transition frames with 6 janky, so no FPS/jank performance claim is made.
- Manual AVD checks covered map render/pan/zoom, light layer/legend/switch/opacity, numeric query, explicit cached weather, calculated astronomy, two saved places, comparison, virtual Cielo, offline force-stop/relaunch, red mode and reduced motion. App-process logcat contained no fatal, Flutter, overflow or disposed-controller marker.
- Evidence: `phase8-map.png`, `phase8-layer-off.png`, `phase8-conditions.png`, `phase8-saved-compare.png`, `phase8-virtual-sky.png`, `phase8-offline.png` and `phase8-red-mode.png` under `apps/mobile/artifacts/screenshots/`.

## Scientific, licensing and privacy boundaries

- Satellite upward radiance is not ground-observed zenith sky brightness. The 1° layer is much coarser than the 15″ source and each value is a cell aggregate, not a point measurement. Zero can reflect EOG masking/detection behavior; it is not proof of no artificial light.
- NASA Black Marble and the 2016 World Atlas were evaluated but are not bundled: Black Marble requires authenticated processing; the Atlas file is request-access, 2.9 GB and CC BY-NC 4.0. No placeholder suggests either layer exists.
- The map itself sends no coordinates and requests no permission. Explicit Open-Meteo search/forecast sends the query or selected coordinate under the existing non-commercial/no-SLA provider boundary. Saved names/coordinates remain local and are not synchronized to Firebase.
- Natural Earth has no streets, terrain, parcels, routing, land access or safety information. Potential cells require independent real-world verification.

## Known limitations and next gates

- Coverage is regional Mexico plus margin and only 1° analysis resolution. There is no worldwide, street-level, terrain, cloud-raster, atmospheric-transparency, modeled sky-brightness, dark-sky park, eclipse, aurora or offline-download-region layer.
- Elevation is shown only when an existing selected locality supplies it; arbitrary map taps do not yet call the optional Open-Meteo elevation endpoint. Saved-place form supports name/note editing through resave, not a dedicated full editor screen.
- The comparison provides current forecast variables and current astronomy after explicit lookup; it does not yet calculate a date picker or target-specific multi-night opportunity matrix for every place. It deliberately does not rank places with a composite scientific score.
- The debug AVD memory/transition measurements are not representative. Profile/release testing on a low/mid-range physical phone, sustained pan/zoom timing, battery, 2× text, full TalkBack and tablet QA remain release gates.
- Product name, Android namespace and code licence remain provisional. EOG/data-geo/Open-Meteo terms and any future production basemap must be rechecked before commercial release.

## Delivery state

- Remote: `https://github.com/UssielPJ/Astravela.git`.
- Phase 8 passed its implementation, science/provenance, test, build, AVD, offline, privacy, secret and artifact gates. The functional delivery was published as `2bed207d44d44100f02206cc33ae1be6939d73bf`; local `HEAD` and `origin/main` matched immediately after push.
