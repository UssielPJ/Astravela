# Phase 9 — V2.2 presentation redesign

## Outcome and acceptance criteria

Replace the full Flutter presentation layer with the V2.2 contemporary field-observatory system while preserving every Phase 8 route, controller, scientific contract, permission boundary, cache and offline behavior. Deliver the five primary destinations `Inicio · Mapa · Luz · NASA · Agenda`, honest unavailable NASA states, V2.2 secondary screens, deterministic UI/navigation/accessibility tests, final APK/AVD evidence, documentation and an audited GitHub publication. Do not start Phase 10.

## Observed baseline

- Repository `main`, local `HEAD` and `origin/main` matched `5e503152006663c955c1339e66e2e4dd0bd8ac3e` before implementation. Phase 8 functional delivery is `2bed207d44d44100f02206cc33ae1be6939d73bf`.
- Owner-provided changes are present and must be preserved: modified `IDENTIDAD_VISUAL.md`, untracked `IDENTIDAD_VISUAL_V2.md` V2.2 and `PROMPT_FASE_9_CODEX.md`.
- The owner added five HTML references and four individual screenshots under `docs/design/references/`; each was reviewed and retained as an approved composition reference. Inicio has HTML but no individual screenshot.
- Baseline mobile gates: format 79 files unchanged, `flutter analyze` clean and 86 tests passed.
- Baseline backend: lint/build passed and 5 Node tests passed. Firestore Emulator with JDK 25 passed 4 rule tests. Nothing was deployed.
- Existing shell destinations are Inicio/Eventos/Cielo/Mapas/Perfil. Secondary routes are event detail, alerts, forecast and compass. All remain supported through new destinations or compatibility routes.

## Decisions and rationale

- `IDENTIDAD_VISUAL_V2.md` V2.2 is the sole active visual source. Mark older mappings obsolete without deleting history.
- Centralize exact palette, typography, spacing, borders, motion and red-mode semantics in ThemeData/ThemeExtension and reusable rectangular components; remove V1 rounded-card/glow defaults.
- Bundle Instrument Serif, Inter and JetBrains Mono from their authoritative open-source distributions with local licence files and no runtime font request.
- Keep existing route paths as compatibility aliases where practical. Primary navigation maps Inicio→`/inicio`, Mapa→`/cielo`, Luz→`/mapas`, NASA→new `/nasa`, Agenda→`/eventos`; Perfil and Alertas become visible secondary actions.
- NASA is presentation-only in Phase 9: no network adapter, key, fixture masquerading as live data or provider initialization.
- Do not change astronomy, VIIRS categories, notifications, GPS, orientation, weather or map domain logic to satisfy visual captures.

## Milestones

- [x] Read instructions/V2.2/project documentation, audit references and establish synchronized baseline.
- [x] Add licensed local fonts, V2.2 tokens/theme and reusable instrument components with tests.
- [x] Migrate shell/navigation and five principal views, including honest NASA unavailable states and compatibility/deep-link coverage.
- [x] Migrate every secondary screen/state/dialog/sheet through the common V2.2 theme without functional loss.
- [x] Add theme, navigation, NASA, reminder, accessibility and responsive widget coverage while preserving radiance/domain gates.
- [x] Update active documentation and source-of-truth mapping; run final Flutter/backend/rules/build/audit gates.
- [x] Install and inspect the final APK on the available AVD, validate red/reduced-motion states, capture `phase9-*` evidence and prepare the audited publication. Broader device dimensions remain an explicit release limitation.

## Risks and boundaries

- The 390×884 references are compositional, not fixed-height targets. Large text and compact layouts take precedence over pixel imitation.
- MapLibre and the planetarium must retain controller instances and repaint isolation; theme changes must not trigger network/scientific recomputation.
- NASA/ISS/NEO, Bortle/SQM and real AstroScore remain unavailable/DEMO exactly as documented.
- Physical-phone sensor, notification timing, TalkBack traversal and performance claims require hardware evidence; emulator results cannot substitute.

## Validation commands and current results

- `dart format --output=none --set-exit-if-changed lib test`: final passed, 82 unchanged.
- `flutter analyze`: final passed, no issues.
- `flutter test`: final passed, 90 tests.
- Backend `npm run lint`, `npm run build`, `npm test`: final passed, 5 tests.
- Firestore emulator test command from `docs/TESTING.md`: final passed, 4 tests with JDK 25; nothing deployed.
- Final debug APK: 260,052,950 bytes, SHA-256 `6D3A619652D15D3CAD197CE245D23833BE187C282078014DE7D79583C758EC69`.
- Final 1080×2400 AVD inspection covered all five destinations, populated Mapa, settings, red mode and reduced motion. Process logcat had no fatal, Flutter, overflow or disposed-controller marker.
- Evidence: `phase9-home.png`, `phase9-map-selected.png`, `phase9-light.png`, `phase9-nasa.png`, `phase9-agenda.png`, `phase9-settings.png` and `phase9-red-mode.png`.

## Next safe actions

Audit the complete staged diff, credential/artifact boundaries and remote before publishing the Phase 9 delivery. Do not begin Phase 10.
