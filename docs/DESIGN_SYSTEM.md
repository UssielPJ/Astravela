# Design system V2.2

`IDENTIDAD_VISUAL_V2.md` is the sole active visual source of truth. The owner-provided HTML and screenshots in `docs/design/references/` are composition references; their sample data is not product data.

## Foundations

| Semantic token | Value | Flutter mapping |
|---|---:|---|
| Obsidian | `#07080C` | scaffold/background |
| Band A | `#0B0D13` | primary instrument band |
| Band B | `#0E1118` | secondary band/input |
| Stellar brass | `#D4B475` | selection and priority |
| Ivory | `#F2EFE9` | primary text |
| Muted | `#9A968E` | supporting text |
| Outline | `#25231F` | structural border |
| Divider | `rgba(212,180,117,.14)` | fine grid/divider |
| Information | `#7AA2C7` | neutral status |
| Warning | `#C98A5B` | warning/error |

The code mapping is centralized in `AstravelaTokens`, a `ThemeExtension`. Red mode replaces the color set while preserving hierarchy and semantics. It remains a display preference, not a dark-adaptation guarantee.

Local bundled typography is Instrument Serif for editorial headings, Inter for interface copy and JetBrains Mono for telemetry/tabular values. Each family is distributed under SIL Open Font License 1.1; the exact font and licence files are stored together under `apps/mobile/assets/fonts/`. Runtime font downloads are forbidden.

Spacing uses a 4 dp base, 16 dp page margins and 32 dp section rhythm. Bands are edge-to-edge; cards, sheets, dialogs, chips, inputs and buttons use zero radius and no elevation. Separators, alignment and tonal bands replace shadows and decorative gradients. Interactive targets are at least 48 dp.

## Components and navigation

Shared components are `InstrumentHeader`, `EditorialBand`, `InstrumentMetric`, `InstrumentSectionHeader` and `AvailabilityBand`. Main navigation is:

| Label | Route | Responsibility |
|---|---|---|
| Inicio | `/inicio` | active station, conditions and observation context |
| Mapa | `/cielo` | offline celestial dome and object inspector |
| Luz | `/mapas` | VIIRS radiance and saved places |
| NASA | `/nasa` | explicit APOD, estimated ISS and NEO scientific-provider surface |
| Agenda | `/eventos` | verified astronomical calendar and reminders |

Profile/settings and alerts remain visible from Inicio; forecast, compass, event detail, location, notification and other prior routes remain compatible. NASA loads providers only on an explicit action in Phase 10. Luz never converts radiance to sky brightness or a categorical observing class.

## Responsive and accessible behavior

Reference composition is approximately 390 × 884 dp, not a fixed canvas. Content wraps or becomes scrollable at compact widths and 1.3×/2× text. Instrument matrices collapse to one column when needed. Color never carries status alone; selection uses labels, rules and semantics. Reduced motion continues to honor the application preference and `MediaQuery.disableAnimations`.

Automated gates cover exact tokens, type families, rectangular geometry, red mode, 48 dp controls, five destinations, NASA unavailable states and 2× text. Manual release QA still includes TalkBack traversal, compact/tablet/landscape inspection, contrast and physical-device checks.
