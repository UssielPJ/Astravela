# Astronomy and validation

## Phase 11 event-search boundary

`PlanetaryEventSearch` uses a separate geocentric contract with six-hour
brackets, one-second numerical refinement and a bounded 2025–2027 scope.
Longitude conjunction/opposition roots are distinct from apparent minimum
separation and elongation extrema. Frozen JPL Horizons gates are 0.12° angular,
30 minutes for longitude roots and 60 minutes for extrema. These are planning
gates, not eclipse contacts or telescope pointing. NASA's 2026–2027 eclipse
list remains global catalogue data; local contacts and visibility are unknown.

## Runtime contract

`AstronomyEngine` is independent of Flutter, HTTP, Firebase and widgets. Inputs are a UTC instant, WGS84 geodetic latitude/longitude, optional ellipsoidal observer elevation, IANA timezone for civil-day boundaries, and a body identifier. The local implementation is `meeus-vsop87b-local-2`, built on `astronomia` 1.1.1 (MIT). It performs no runtime network request.

Supported bodies are the Sun, Moon, Mercury, Venus, Mars, Jupiter, Saturn, Uranus and Neptune. Supported outputs are topocentric apparent right ascension/declination of date, airless topocentric azimuth clockwise from true north, geometric elevation, observer distance in AU, geometric above/below-horizon state, rise/set/transit, maximum elevation, lunar disk illumination and solar twilight.

Coordinates are apparent equator/equinox of date, not ICRF/J2000 astrometric coordinates. VSOP87B supplies planetary heliocentric positions; Meeus transformations add light-time, aberration, FK5 and nutation through the package. UTC is converted to Julian UT; an explicitly approximate Delta-T polynomial converts dynamics to ephemeris time. Topocentric parallax uses the WGS84 observer and Earth ellipsoid. Standard Saemundsson refraction (1010 mb, 10 °C) is optional and labelled; validation and UI position values use `AIRLESS` geometry.

## Events and official conventions

Daily searches operate over the selected locality's IANA civil day, including 23/25-hour DST days. Five-minute bracketing plus binary crossing refinement and a local maximum search produce events; a missing crossing is represented as `alwaysAbove` or `alwaysBelow`, never `00:00`.

Following the US Naval Observatory definitions reviewed 2026-12-23:

- Sunrise/sunset use solar-center geometric elevation `-0.8333°` (50 arcminutes), combining conventional mean refraction and solar semidiameter.
- Civil, nautical and astronomical twilight use geometric solar-center elevations `-6°`, `-12°` and `-18°` respectively.
- Planet rise/set uses `-0.5667°`, the conventional mean refraction threshold; lunar rise/set uses the Meeus low-accuracy center threshold `+0.125°` and is labelled calculated rather than an observed horizon prediction.
- Astronomical-darkness intervals are the portions of the local civil day with solar center below `-18°`. Polar day/night and no-darkness days remain explicit states.

Actual horizon obstruction, pressure, temperature, terrain and anomalous refraction are unknown, so displayed event times are planning values rather than guaranteed observations.

## JPL Horizons validation matrix

Official JPL Horizons API v1.3/DE441 responses were retrieved on 2026-12-23 and frozen in automated tests. Requests use `CENTER=coord@399`, `COORD_TYPE=GEODETIC`, exact WGS84 longitude/latitude/elevation, `QUANTITIES=2,4,20`, `ANG_FORMAT=DEG`, `APPARENT=AIRLESS` and extra precision. The 45-case matrix covers all nine bodies at five representative sites/instants:

| Site | Latitude | Instant | Seasonal/edge coverage |
|---|---:|---|---|
| Montemorelos, Mexico | +25.1892° | 2025-01-15 06:00 UTC | northern winter, high Moon/near-zenith geometry |
| Quito, Ecuador | -0.1807° | 2025-03-20 12:00 UTC | equatorial/equinox, horizon-near planets |
| Sydney, Australia | -33.8688° | 2025-06-21 06:00 UTC | southern hemisphere/June solstice |
| New York, USA | +40.7128° | 2025-09-22 22:00 UTC | mid-north/equinox and RA wrap near 0° |
| Tromsø, Norway | +69.6492° | 2025-12-21 12:00 UTC | Arctic-circle/December solstice/polar night |

Angular errors use great-circle separation, so `359° → 0°` is correct and azimuth instability near zenith does not dominate. Gates are `<0.12°` for equatorial and horizontal spherical separation, `<0.10°` elevation and `<0.2%` observer distance. These are tighter than the Phase 2 provisional `0.35°` gate and are intended for observational planning, not occultation/eclipses or telescope pointing.

Measured matrix results:

| Metric | Mean | Maximum |
|---|---:|---:|
| Equatorial spherical separation | 0.00070° | 0.00812° |
| Horizontal spherical separation | 0.00088° | 0.00825° |
| Elevation absolute error | not separately aggregated | 0.00752° |
| Observer-distance relative error | not separately aggregated | 0.00931% |

Five lunar illuminated-fraction fixtures span 1.09%–98.16% illumination. The accepted maximum discrepancy is 0.8 percentage points because the runtime value is Meeus geocentric disk illumination while the Horizons reference is topocentric. Phase angle (Sun–Moon–observer, 0° full) is distinct from phase-cycle elongation (0° new, 180° full) and waxing/waning state.

For Montemorelos on 2025-01-15, one-minute Horizons AIRLESS elevations independently yielded sunrise, sunset, all three twilight pairs, solar transit, moonrise, moonset and lunar transit fixtures. Automated gates require event times within 90 seconds and maximum elevation within `0.03°`. The USNO one-day result endpoint returned HTTP 500 during this run; no USNO numerical values were invented. Its official definitions remain the convention source.

## Observation windows and AstroScore

`ObservationWindowCalculator` separately emits geometric windows (target elevation plus astronomical darkness) and weather-estimated windows (geometry plus available cloud/precipitation and lunar-separation constraints). Missing weather never becomes favorable. It consumes only supplied forecast samples, so it cannot extend Open-Meteo beyond 48 hours. Above-horizon geometry alone is never called visibility.

`astro-score-v0.1-experimental` remains an orientation index, not probability. Provisional weights remain clouds 45%, darkness 20%, lunar interference 15%, target geometry 10% and other validated weather 10%. Unknown factors are excluded and coverage remains separate; 70% is only an availability gate. The UI keeps AstroScore DEMO because object-specific evidence, method calibration and light-pollution data are still insufficient.

## Performance and limitations

Hourly astronomy is calculated once in the controller for at most the 48 forecast hours, not during widget rebuild. The first eight remain the compact home chart; observation windows may use the full loaded horizon. Positions are memoized by engine version, locality, elevation, UTC instant and body with a bounded 512-entry in-memory cache. No isolate was added because the batch did not stall the tested AVD; profiling on lower-end physical Android hardware remains pending.

The library has a small maintainer/adoption base and its bundled validation is not a JPL accuracy claim. Delta-T is approximate; Earth orientation/polar motion is not ingested; terrain and live atmosphere are absent. Rise/set at high latitude is especially sensitive to refraction. Major lunar phases, eclipse circumstances, occultations, satellite propagation and a scientific planetarium remain unimplemented or experimental.
# Phase 4 event-time validation

Principal lunar phases use the Meeus Chapter 49 phase solver and convert JDE/TT to UTC with the engine's approximate Delta-T model. Frozen USNO API v4.0.1 references for all 49 phases in 2027 show a maximum sampled error of 34.1 seconds. This supports minute-level calendar display only; it does not support eclipse contacts or occultations.

Equinoxes and solstices are generated locally and checked against the four 2027 USNO seasonal instants with a two-minute gate. Frozen USNO one-day references add Sydney, Quito and Tromsø cases for southern seasons, date-boundary behavior and polar absence. Solar-event tolerance is three minutes and lunar-event tolerance six minutes because horizon/refraction conventions differ.

# Phase 5 stellar coordinates and sky projection

The bundled BSC5P subset stores J2000 catalog right ascension/declination, Johnson V magnitude and nullable proper motion, parallax, spectral type and B−V. `bsc5p-pm-precession-iau1976-v1` first applies catalog proper motion and then the Meeus/IAU 1976 precession rotation to the mean equator and equinox of the requested date. Mean sidereal time converts those coordinates to airless true-north azimuth/elevation. The accepted runtime range is 1900–2100.

This is a mean-place planning model, not an apparent stellar place: annual aberration, nutation, radial velocity, perspective acceleration and observer parallax are not applied. Nullable parallax is used only to show an indicative distance when positive. The published Meeus Theta Persei example independently gates proper-motion and precession output to `0.001°`; north-wrap, near-zenith and projection inverse tests cover camera singularities. This validation is narrower than the existing JPL matrix for solar-system bodies.

The renderer uses a tangent-plane perspective camera over east/north/up unit vectors. It rejects objects behind the camera and outside the field of view; inverse projection is tested across azimuth `359°→0°`. The geometric horizon is elevation `0°`, horizontal and equatorial grids are computed off-paint, and the ecliptic uses the IAU 1976 mean obliquity polynomial for the selected date. No terrain, extinction or refraction is implied.

Star radius is a visual hierarchy from Johnson V, not angular diameter. B−V supplies an approximate, non-photometric color cue. Astravela's Osa Mayor, Orión and Cruz del Sur lines are original educational asterisms and are not official IAU figures or boundaries.

# Phase 6 physical orientation conventions

Astronomical azimuth remains clockwise from true north. Android rotation matrices use east, magnetic north and up as the world basis. The observation axis is the rear camera (`−Z` in device coordinates), not the top edge of the screen; therefore the sight vector is `(-R[2], -R[5], -R[8])` for Android's row-major 3×3 matrix. Elevation is `atan2(up, horizontal length)`. Portrait/landscape rotation does not alter that sight axis, but it does remap the physical screen-top vector. Its signed angle around the sight line supplies camera roll, so lateral device rotation rotates the chart without being mistaken for astronomical yaw.

Android `GeomagneticField` supplies declination for observer latitude, longitude, elevation and date. Its positive value means magnetic north lies east of true north, so Astravela applies `true azimuth = magnetic azimuth + declination` exactly once. If declination cannot be obtained, the UI labels the result magnetic and does not claim true north. The model bundled by an Android device can age or vary by OS release; this layer is recreational guidance, not a telescope-pointing solution.

Unit-vector spherical interpolation avoids arithmetic averaging at `359°→0°`. Android sensor accuracy is mapped to available/limited/possible-interference states without inventing angular uncertainty; samples older than two seconds are stale. Alignment uses great-circle separation with a 5° display threshold only when Android reports available quality. Near elevation 80° the UI stops giving left/right as a stable instruction. A conservative 15° solar exclusion suppresses guidance to the Sun and nearby targets; it is an interface safety guard, not an eye-safety certification.

# Phase 8 geographic planning boundary

A map-selected locality with confirmed IANA timezone can explicitly request sunrise/sunset, twilight/darkness intervals, lunar rise/set and illumination, current planetary geometry and a virtual Cielo scene. These retain the existing Meeus/VSOP87 limitations. A coordinate without confirmed timezone does not receive civil-day astronomy. The virtual observer never changes the physical compass location; Cielo hides sensor orientation for virtual map planning.

EOG VNL radiance is annual upward-looking satellite emission, not atmospheric sky brightness at the observer. It is not converted to Bortle, SQM or mag/arcsec² and does not enter the DEMO AstroScore. Weather forecast, lunar geometry and historical radiance are displayed independently.
# Phase 10 ISS and close-approach methodology

ISS estimates use CelesTrak OMM mean elements and `satellite_observer 1.0.1` SGP4 with WGS-72 gravity, TEME state vectors, UTC evaluation, and WGS-84 geodetic subpoints/observer geometry. Displayed speed is the inertial velocity-vector magnitude, converted to km/h. Elements older than three days (or over five minutes in the future) are unavailable. The pass search spans up to 48 hours, clipped to the element-age validity boundary. The 0-degree geometric horizon is airless and excludes terrain. Civil darkness plus sunlit-spacecraft geometry defines potential visibility; clouds, extinction and brightness remain unknown. No ISS reminders are generated.

Independent fixture: CelesTrak ISS epoch `2026-12-27T15:16:57.428256Z`, evaluated at `2026-12-28T12:00:00Z`, compared with Skyfield 1.54 / python-sgp4 2.25. TEME km = (-5034.786702, -3019.248117, 3406.465059); km/s = (0.527954, -6.099590, -4.617373). WGS-84 subpoint = (30.281536 degrees latitude, -66.022589 degrees longitude, 414.67856 km altitude). Gates are 30 m per TEME position component, 0.03 m/s per velocity component, 0.02 degrees geodetic and 100 m altitude. These compare implementations and do not establish actual spacecraft accuracy.

At the public Montemorelos fixture site (25.1892 N, 99.8281 W, 432 m), Skyfield's first geometric pass rises at 13:27:14.970Z, peaks at 13:32:00.994Z (14.9872 degrees), sets at 13:36:45.110Z on 2026-12-28. Gates are eight seconds and 0.3 degrees. The Sun is above the horizon at culmination, so this pass is not labelled potentially visible. Coverage is one orbital/site fixture; polar sites, grazing passes, maneuvers and extended epoch ranges require broader release validation.

JPL CAD dates stay in TDB. Distances retain nominal and 3-sigma bounds; missing diameters remain unknown. Proximity does not establish apparent visibility, hazardous-object classification or impact probability.
