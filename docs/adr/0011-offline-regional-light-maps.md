# ADR 0011: Offline regional light maps with MapLibre

## Status

Accepted for Phase 8 on 2026-12-27.

## Context

Astravela needs an interactive Android map, numeric scientific light data and an offline baseline without making a public tile server application infrastructure. The first delivery must not embed a multi-gigabyte global raster or equate upward satellite radiance with ground-observed sky brightness.

The evaluated Flutter renderers were `maplibre` 0.5.0, `maplibre_gl` 0.28.2 and `flutter_map` 8.4.0. The current `maplibre` package is maintained under the MapLibre organization, uses a Rust/GPU renderer through a Flutter texture, supports declarative vector and raster layers, GeoJSON, PMTiles/MBTiles, offline regions, scale and attribution, and is BSD-3-Clause. `maplibre_gl` uses the older platform-view/native-SDK architecture. `flutter_map` is a capable pure-Flutter renderer, but would require more custom work for the future raster/vector/offline layer plan.

The OpenStreetMap Foundation public tile service is best-effort and forbids bulk or offline prefetch. No commercial or self-hosted street basemap is authorized. Natural Earth publishes its vector data in the public domain. EOG Annual VIIRS Nighttime Lights V2.2 is CC BY 4.0 and supplies annual `average_masked` radiance in nW/cm²/sr on an EPSG:4326 15-arc-second grid.

## Decision

- Use only `maplibre` 0.5.0 as the map renderer.
- Use a checked-in, low-resolution Natural Earth 1:110m regional country base. It is contextual, not navigation, access, ownership or road data.
- Do not contact any map or tile provider at runtime for the Phase 8 base map.
- Use EOG VNL V2.2 `average_masked`, year 2024. A reproducible Dart importer queries area-weighted means for 300 one-degree cells covering Mexico and a one-cell margin through the independent data-geo cloud-optimized distribution. It retains numeric radiance and lit-share values; no color screenshot or inverse artistic transform is used.
- Describe the checked-in layer as a 1° analysis grid derived from an underlying 15″ product. A cell value is not a point measurement. Zero means that EOG's mask leaves no detected radiance in the cell aggregate; it is not proof of no artificial light.
- Show relative radiance categories only. Do not derive Bortle, SQM, mag/arcsec² or ground sky brightness.
- Keep map exploration virtual. Weather and astronomy are requested explicitly. Replacing the principal observer requires an explicit saved-place action and a confirmed IANA timezone.
- Keep AstroScore DEMO; radiance remains an independent historical factor.

## Data and integrity

- Natural Earth source: `ne_110m_admin_0_countries.geojson`, public domain, upstream SHA-256 `6866C877D39CBA9C357620878839B336D569F8C662D3CFAB4CB1DBE2D39C977F`.
- Derived asset hashes are recorded in `docs/DATA_SOURCES.md`.
- Importer: `tool/import_phase8_map_assets.dart`. It uses WGS84 polygon cell-centre semantics, handles API rate limits and retries, and produces deterministic JSON once the upstream annual product is fixed.

## Consequences

The map works offline after installation and leaks no coordinates to a map provider. APK size increases because MapLibre includes native rendering libraries. The base has no roads, terrain, parcels or routing. The radiance layer is intentionally coarse and regional; worldwide coverage, authorized street tiles, COG/PMTiles windowing and removable offline regions remain future work. EOG and the independent distribution must be rechecked when the dataset is refreshed or commercial release policy is decided.
