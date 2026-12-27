# ADR 0010: Offline-first notifications with an optional remote path

Status: accepted on 2026-12-27.

## Context

Astravela must remind a user about validated astronomical events without requiring an account, Firebase, connectivity or background location. Android 13+ requires runtime notification permission, and exact alarms add policy and permission cost that the current product does not justify. A future remote path is useful for authoritative revisions and event classes that cannot be calculated locally, but no Firebase project, billing approval or production credentials are authorized.

## Decision

- Local reminders are the production path for supported calculated lunar phases and seasons. They use deterministic IDs, UTC instants, captured IANA presentation zones, bounded reconciliation and Android inexact alarms.
- Permission is requested only after an explicit reminder/test action. First launch, opening the alert centre and browsing events do not request it.
- The app stores schedule, read and origin states separately. A schedule accepted by Android is not claimed as delivered.
- Exact-alarm permissions are not declared. Battery saver, Doze and OEM policy can delay delivery and the UI says so.
- Deep links are parsed through a route allowlist; arbitrary payload routes are rejected.
- Firebase Core/Messaging code is compiled but never initialized or registered at startup. Remote opt-in remains unavailable unless an authorized configuration already exists.
- The backend job processor is a tested, dependency-injected design with idempotency keys and leases. Only the health function is exported for deployment; no scheduler or sender is deployed.
- Firestore rules separate public read-only datasets, owner-only preferences/registrations and server-only notification jobs. Emulator tests, authentication and App Check remain gates for any production use.

## Consequences

The app remains useful offline and no device token or identifier is created merely by launching it. Local delivery cannot guarantee exact timing. Remote delivery, token lifecycle, authentication, App Check, scheduled ingestion and production cost/quotas require a separately authorized Firebase rollout and physical-device evidence.
