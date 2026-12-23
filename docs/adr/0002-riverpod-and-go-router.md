# ADR 0002 — Riverpod and go_router

Status: accepted. Riverpod 3.5.0 owns testable state/dependency injection; go_router 18.2.1 owns declarative routes and deep-link-ready paths. Screens never instantiate network providers. Avoid adding a second state/navigation pattern unless a documented migration replaces the first.

