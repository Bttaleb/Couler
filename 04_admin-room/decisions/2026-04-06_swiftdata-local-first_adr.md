# ADR: SwiftData Local-First for Phase 1
**Date:** 2026-04-06
**Status:** Accepted

---

## Context

The app has Supabase wired up in `Services/SupabaseClient.swift`. The question is whether Phase 1 should use local SwiftData storage only, or begin integrating Supabase from the start.

Supabase adds:
- Network dependency (app breaks offline)
- Auth complexity before core features are proven
- Backend schema management overhead
- Harder to iterate on data models quickly

Phase 1 target users (independent designers, students) are primarily solo — multi-user and cloud sync are not MVP requirements.

---

## Decision

Phase 1 uses **SwiftData only** for all persistence. Supabase is wired but untouched. No network calls, no auth, no cloud sync in Phase 1.

SwiftData `modelContainer` is the single source of truth. All data lives on device.

---

## Consequences

**Easier:**
- Fast iteration on data models (schema changes are local-only)
- No network layer to build or test
- App works fully offline — no error handling for connectivity
- ViewModels stay simple: `ModelContext` in, no async network calls

**Harder:**
- Migrating to Supabase in Phase 4 requires building a sync layer
- Any schema changes between Phase 1 and Phase 4 need a SwiftData migration
- No multi-device support until Phase 4

**Deferred to Phase 4:**
- `Services/SupabaseClient.swift` — keep file, do not expand
- Auth views (`Views/Auth/`) — scaffold exists, leave empty
- Cloud sync, multi-user, PDF export
