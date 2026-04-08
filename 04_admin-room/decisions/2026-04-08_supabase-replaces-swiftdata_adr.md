# ADR: Supabase Replaces SwiftData for Phase 1
**Date:** 2026-04-08
**Status:** Accepted (supersedes 2026-04-06_swiftdata-local-first_adr.md)

---

## Context

The original Phase 1 plan used SwiftData for local-only persistence, deferring Supabase to Phase 4. After reviewing priorities, we're pulling Supabase forward to Phase 1 because:

- User accounts and ownership are needed from day one to establish data boundaries
- Photo storage as inline `Data` blobs doesn't scale — Supabase Storage with signed URLs is cleaner
- The Supabase Postgres schema is already built (12 tables, full RLS, 4 storage buckets)
- Building on Supabase now avoids a painful SwiftData → Supabase migration later
- Online-only is acceptable for Phase 1; offline caching can be layered in later

---

## Decision

Phase 1 uses **Supabase** for all persistence, auth, and media storage. SwiftData is removed entirely.

### What Supabase handles:

| Layer | Supabase Feature | Details |
|-------|-----------------|---------|
| **Auth** | Supabase Auth | Email/password sign-up, session management, `auth.uid()` for RLS |
| **Database** | PostgREST | All CRUD via `supabase-swift` client — profiles, collections, looks, garments, fabrics, fit_notes, approvals, media |
| **Storage** | Storage Buckets | `mood-boards` (public), `fabric-swatches` (public), `fitting-photos` (private), `sketches` (private) |
| **Security** | Row Level Security | All tables have RLS policies scoped to `auth.uid()` + team membership |

### What changes on the Swift side:

| Before (SwiftData) | After (Supabase) |
|---|---|
| `@Model` classes | `Codable` structs |
| `ModelContext` for CRUD | Async `SupabaseClient` calls |
| `@Query` in views | `@Published` / `@Observable` state loaded from network |
| `photoData: [Data]` inline blobs | `media` table rows → Storage bucket URLs |
| No auth | Auth gate at app launch, `profiles` table |
| `modelContainer(for:)` in App | `SupabaseClient` singleton, `AuthService` environment object |

---

## Existing Postgres Schema (already deployed)

```
profiles         → id (= auth.uid()), full_name, role, avatar_url
teams            → id, name, created_by → profiles
team_members     → team_id → teams, user_id → profiles, role
collections      → id, team_id → teams, owner_id → profiles, name, season, narrative, status
looks            → id, collection_id → collections, name, sort_order, stage, designer_notes
garments         → id, look_id → looks, type, name, sort_order
fabrics          → id, collection_id → collections, name, material, weight, image_url, notes
fabric_links     → garment_id → garments, fabric_id → fabrics (many-to-many join)
fit_notes        → id, look_id → looks, area, note, status, created_by → profiles
approvals        → id, look_id → looks, status, reviewer_id → profiles, comment
sign_offs        → id, collection_id → collections, user_id → profiles, status, signed_at
media            → id, collection_id → collections, look_id → looks, type, url, caption, sort_order, uploaded_by → profiles
```

### Storage Buckets
- `mood-boards` (public) — inspiration images
- `fabric-swatches` (public) — fabric photos
- `fitting-photos` (private) — fitting session photos
- `sketches` (private) — design sketches

---

## Consequences

**Gains:**
- Multi-user ready from day one (teams, ownership, RLS)
- Photos stored in proper object storage, not SQLite blobs
- No future migration pain — schema is the production schema
- `supabase-swift` v2.5.1 already added as SPM dependency

**Trade-offs:**
- App requires network connection (no offline mode in Phase 1)
- Slightly more complex ViewModels (async/await, error handling)
- Auth flow must be built before any data features work

**Deferred:**
- Offline caching (SwiftData as local cache syncing with Supabase) → Phase 2+
- Realtime subscriptions for live collaboration → Phase 2+
- Edge Functions for server-side logic → Phase 3+
