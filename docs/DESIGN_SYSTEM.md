# Design system

`IDENTIDAD_VISUAL.md` is the source of truth. This document records its code mapping.

## Tokens

| Semantic token | Hex | Flutter role |
|---|---:|---|
| Space | `#050812` | scaffold background |
| Night | `#0B1221` | deep surface |
| Instrument | `#142137` | cards/instruments |
| Technical | `#263950` | borders/grid |
| Primary text | `#F1F5FF` | high emphasis |
| Secondary text | `#9FADC5` | context/labels |
| Navigation | `#69D9FF` | actions/orientation |
| Favorable | `#78E2CE` | positive conditions |
| Deep space | `#AA96FF` | category |
| Celestial | `#F4CB86` | objects |
| Warning | `#FF827F` | adverse/error |

Spacing uses a 4 dp base with 20 dp page margins; controls target at least 48 dp. Cards use 18–24 dp radii and technical borders. Current fonts use the platform sans family to keep builds reproducible/offline; Space Grotesk, Manrope and IBM Plex Mono remain candidates pending bundled-font license verification.

## Components implemented

Procedural astronomical hero (editorial), segmented AstroScore gauge, metric pills, hourly visibility chart, celestial object card, demo banner, bottom navigation, preview/error/empty/loading/offline presentations and profile display controls.

## Motion and accessibility

Reduced motion is an app setting and also respects `MediaQuery.disableAnimations`. Color is never the only DEMO/status indicator. Charts expose semantic hour/value labels. Text must wrap at larger scale; verify on compact Android sizes before release.

## Red mode

Red mode keeps structure stable, replaces blue/green surfaces with deep red, and avoids white panels. It is a preference, not proof of a device's suitability for dark adaptation.

