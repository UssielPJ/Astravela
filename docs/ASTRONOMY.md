# Astronomy and validation

## Coordinate contract

Never mix equatorial RA/Dec with topocentric azimuth/elevation. Azimuth is degrees clockwise from true north in `[0, 360)`; elevation is degrees relative to the local horizon. Document epoch/frame, atmospheric refraction choice, geodetic observer, UTC instant and units. Device rotation and magnetic heading are separate inputs; true north needs declination correction and sensor-quality handling.

## Strategy

1. Evaluate a maintained Dart/native astronomy engine for offline Sun, Moon and planet calculations.
2. Generate independent reference fixtures through the official JPL Horizons API for representative dates, timezones, latitudes and edge cases.
3. Define tolerances per body/calculation; never call illustrative painter output a sky map.
4. Use SGP4 only with a validated implementation and fresh OMM/GP elements; pass visibility also depends on illumination and observer geometry.

## AstroScore

The current number is a deterministic DEMO fixture. A future `astro-score-v0` must publish factors, weights, missing-data treatment, locality, validity window and categories. It is an orientation index (0–100), never probability or official measurement.

## Required edge cases

UTC/local date boundaries, DST changes, polar day/night, objects below horizon, azimuth wrap-around shortest path, degrees/radians, missing forecast factors, stale orbital elements and unavailable atmospheric refraction.

