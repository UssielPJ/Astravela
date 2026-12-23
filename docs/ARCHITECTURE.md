# Architecture

## Current shape

```mermaid
flowchart TD
  UI[Flutter screens and design system] --> C[Riverpod controllers]
  C --> R[ObservatoryRepository interface]
  R --> F[Deterministic fake repository]
  UI --> G[go_router]
  F --> D[Immutable domain models + provenance]
  X[Future real adapters] -. replace .-> F
  X -. cached normalized data .-> D
```

The mobile app is feature-first. Domain models have no Flutter, Firebase or transport dependency. Screens observe controllers, which consume repository interfaces. The Phase 1 fake is the only active implementation and makes no network call.

## Future information flow

```mermaid
sequenceDiagram
  participant S as Scheduled ingestion
  participant P as Scientific/weather provider
  participant N as Normalizer + validation
  participant C as Cache/public dataset
  participant A as Mobile app
  S->>P: Bounded request with backoff
  P-->>N: Source payload + timestamps
  N->>C: Typed data + provenance + TTL
  A->>C: Cached query, never per-frame
  C-->>A: Normalized response / stale status
```

UTC is stored; IANA timezone is presentation context. Provider DTOs terminate at adapters. High-frequency orientation and rendering stay on-device. Firebase, if approved, separates public normalized data from private preferences.

## Error model

The implemented controller exposes loading, ready, empty, offline and recoverable error states. Future adapters must map timeout, rate limit, invalid payload, stale cache and authorization failures to typed failures instead of exceptions leaking into UI.

See ADRs for platform, state/router, cloud and scientific strategy.

