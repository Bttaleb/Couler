# Atelier — Phase 1 Build Plan (Supabase)

> **App:** Fashion collection management for iPadOS
> **Stack:** SwiftUI · Supabase (Auth + Postgres + Storage) · MVVM · `@Observable`
> **Scope:** Online MVP — auth, collections, looks, garments, fabrics, photos, QA, fit notes
> **Supersedes:** `2026-04-06_phase1-mvp_spec.md` (SwiftData version)

---

## How to Use This

- `[ ]` = not started
- `[~]` = in progress
- `[x]` = done

---

## Dependency Map

```
Stage 1: Codable Models (match Postgres schema)
       │
       ▼
Stage 2: Services (Auth → Database → Storage)
       │
       ▼
Stage 3: App Entry Point (auth gate + environment)
       │
       ▼
Stage 4: Shared UI Components
       │
       ▼
Stage 5: ViewModels (async Supabase calls)
       │
       ▼
Stage 6: Navigation Shell
       │
       ├── Stage 7: Auth Flow (Login / Register)
       ├── Stage 8: Collections Home
       │         └── Stage 9: Collection Flow (Looks → Garments → Fabrics → QA)
       ├── Stage 10: Fabrics Module
       └── Stage 11: Fitting Room
```

---

## Stage 1 — Codable Model Layer
> Plain structs. No SwiftData. Must match Postgres column names exactly (snake_case via CodingKeys).

| Done | File | Postgres Table | Key Fields |
|------|------|---------------|------------|
| `[ ]` | `Models/Profile.swift` | `profiles` | id (UUID = auth.uid), fullName, role (designer/admin), avatarUrl? |
| `[ ]` | `Models/Team.swift` | `teams` | id, name, createdBy → Profile |
| `[ ]` | `Models/TeamMember.swift` | `team_members` | teamId, userId, role (owner/member), joinedAt |
| `[ ]` | `Models/Collection.swift` | `collections` | id, teamId?, ownerId, name, season?, narrative?, status (draft/concept/development/production/delivered), createdAt, updatedAt |
| `[ ]` | `Models/Look.swift` | `looks` | id, collectionId, name, sortOrder, stage (sketch/pattern/sample/approved/production/delivered), designerNotes?, createdAt, updatedAt |
| `[ ]` | `Models/Garment.swift` | `garments` | id, lookId, type (top/bottom/dress/accessory), name?, sortOrder, createdAt |
| `[ ]` | `Models/Fabric.swift` | `fabrics` | id, collectionId, name, material, weight? (light/medium/heavy), imageUrl?, notes?, createdAt |
| `[ ]` | `Models/FabricLink.swift` | `fabric_links` | id, garmentId, fabricId, createdAt |
| `[ ]` | `Models/FitNote.swift` | `fit_notes` | id, lookId, area, note, status (pending/resolved), createdBy?, createdAt, updatedAt |
| `[ ]` | `Models/Approval.swift` | `approvals` | id, lookId, status (pending/approved/rejected), reviewerId?, comment?, createdAt, updatedAt |
| `[ ]` | `Models/SignOff.swift` | `sign_offs` | id, collectionId, userId, status (pending/signed), signedAt? |
| `[ ]` | `Models/Media.swift` | `media` | id, collectionId, lookId?, type (photo/sketch/moodboard), url, caption?, sortOrder, uploadedBy?, createdAt |

**Pattern for all models:**
```swift
struct Collection: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    // ... fields ...
    
    enum CodingKeys: String, CodingKey {
        case id
        case teamId = "team_id"
        case ownerId = "owner_id"
        // snake_case mapping
    }
}
```

---

## Stage 2 — Service Layer

### 2A — SupabaseClient (already exists, minor update)

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Services/SupabaseClient.swift` | Keep singleton. Verify URL + anon key match project `aydsuhaohmwiexjkkozm` |

### 2B — AuthService

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Services/AuthService.swift` | `@Observable` class. Wraps `supabase.auth`. Methods: `signUp(email:password:name:)`, `signIn(email:password:)`, `signOut()`, `restoreSession()`. Published state: `currentUser: User?`, `currentProfile: Profile?`, `isAuthenticated: Bool`. On sign-up, also insert into `profiles` table. Listens to `onAuthStateChange` |

### 2C — DatabaseService

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Services/DatabaseService.swift` | Generic CRUD via PostgREST. Methods per entity. All async throws. Examples: |

```swift
// Collections
func fetchCollections() async throws -> [Collection]
func createCollection(_ c: Collection) async throws -> Collection
func updateCollection(_ c: Collection) async throws
func deleteCollection(id: UUID) async throws

// Looks
func fetchLooks(forCollection id: UUID) async throws -> [Look]
func createLook(_ l: Look) async throws -> Look
// ... same pattern for garments, fabrics, fit_notes, approvals, etc.

// Fabric Links (many-to-many)
func linkFabric(garmentId: UUID, fabricId: UUID) async throws
func unlinkFabric(garmentId: UUID, fabricId: UUID) async throws
func fetchFabricsForGarment(id: UUID) async throws -> [Fabric]
```

### 2D — StorageService

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Services/StorageService.swift` | Upload/download/delete from Storage buckets. Methods: `uploadPhoto(bucket:path:data:)` → returns public/signed URL. `deletePhoto(bucket:path:)`. `getSignedUrl(bucket:path:)` for private buckets. Bucket routing: fabric swatches → `fabric-swatches`, fitting photos → `fitting-photos`, sketches → `sketches`, mood boards → `mood-boards` |

---

## Stage 3 — App Entry Point

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Atelier/AtelierApp.swift` | Remove `.modelContainer(for:)`. Create `AuthService()` as `@State`. Inject as `.environment(authService)`. Root view: `if authService.isAuthenticated { ContentView() } else { LoginView() }` |

---

## Stage 4 — Shared UI Components
> Same as original spec — no Supabase dependency.

| Done | File | What It Does |
|------|------|--------------|
| `[ ]` | `Views/Shared/StatusBadge.swift` | Pill badge + factories for Collection.Status, Look.Stage |
| `[ ]` | `Views/Shared/EmptyStateView.swift` | systemImage + title + message + optional CTA |
| `[ ]` | `Views/Shared/AppButton.swift` | `.primary`, `.secondary`, `.destructive` variants |
| `[ ]` | `Views/Shared/ImagePickerView.swift` | PhotosPicker + camera. Output: `Data` at JPEG 0.7. Calls `StorageService.uploadPhoto` |
| `[ ]` | `Views/Shared/SearchBarView.swift` | TextField + magnifying glass. `@Binding<String>` |
| `[ ]` | `Views/Shared/AsyncImageView.swift` | **New.** Loads image from Supabase Storage URL. Placeholder + error state. Caches in memory |
| `[ ]` | `Views/Shared/LoadingOverlay.swift` | **New.** Full-screen spinner for network operations |
| `[ ]` | `Views/Shared/ErrorBanner.swift` | **New.** Dismissable error banner for failed network calls |

---

## Stage 5 — ViewModels
> All `@Observable`. Receive services at init. All data loading is async. Handle loading/error states.

| Done | File | Key API |
|------|------|---------|
| `[ ]` | `ViewModels/CollectionsViewModel.swift` | `loadCollections()`, `createCollection(name:season:)`, `updateCollection(_:)`, `deleteCollection(_:)`. State: `collections: [Collection]`, `isLoading`, `error` |
| `[ ]` | `ViewModels/LooksViewModel.swift` | **New.** `loadLooks(for:)`, `createLook(name:collectionId:)`, `updateLook(_:)`, `deleteLook(_:)`, `reorderLooks(_:)` |
| `[ ]` | `ViewModels/GarmentsViewModel.swift` | **New.** `loadGarments(for:)`, `createGarment(type:lookId:)`, `updateGarment(_:)`, `deleteGarment(_:)` |
| `[ ]` | `ViewModels/FabricsViewModel.swift` | `loadFabrics(forCollection:)`, `createFabric(_:)`, `updateFabric(_:)`, `deleteFabric(_:)`, `linkFabric(to:)`, `unlinkFabric(from:)` |
| `[ ]` | `ViewModels/FittingViewModel.swift` | `loadFitNotes(for:)`, `createFitNote(_:)`, `updateFitNote(_:)`, `deleteFitNote(_:)` |
| `[ ]` | `ViewModels/ApprovalViewModel.swift` | `loadApprovals(for:)`, `submitApproval(_:)`, `updateApproval(_:)` |
| `[ ]` | `ViewModels/MediaViewModel.swift` | **New.** `loadMedia(forCollection:)`, `uploadMedia(data:bucket:collection:look:)`, `deleteMedia(_:)` |

---

## Stage 6 — Navigation Shell

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Atelier/ContentView.swift` | `NavigationSplitView`. Sidebar: Collections / Fabrics / Fitting Room. Injects ViewModels. Calls `loadCollections()` on appear |

---

## Stage 7 — Auth Flow

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Auth/LoginView.swift` | Email + password fields. "Sign In" button → `authService.signIn()`. Link to RegisterView. Error display |
| `[ ]` | `Views/Auth/RegisterView.swift` | Email + password + full name. "Create Account" → `authService.signUp()` → auto-creates profile row |

---

## Stage 8 — Collections Home

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Home/CollectionListView.swift` | `LazyVGrid` 2-col. SearchBar. "+" toolbar → create sheet. Pull-to-refresh. Loading/error states |
| `[ ]` | `Views/Home/CollectionCard.swift` | Name, season, StatusBadge, look count, relative date |

---

## Stage 9 — Collection Flow

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Collection/CollectionFlowView.swift` | Segmented Picker: Looks / Fabrics / QA. Progress stepper for collection status |
| `[ ]` | `Views/Collection/LookDetailView.swift` | **New.** Shows garments in a look, fabric links, fit notes. Tap garment → edit sheet |
| `[ ]` | `Views/Collection/GarmentEditSheet.swift` | **New.** type, name, sort_order. Link/unlink fabrics. View photos from `media` table |

---

## Stage 10 — Fabrics Module

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Fabrics/FabricsLibView.swift` | Scoped to collection. `LazyVGrid` 3-col. Search. "+" → FabricDetailSheet |
| `[ ]` | `Views/Fabrics/FabricsCardView.swift` | `AsyncImageView` for swatch (from `image_url`), name, material, weight chip |
| `[ ]` | `Views/Fabrics/FabricDetailSheet.swift` | Create/edit. Upload swatch photo → `fabric-swatches` bucket → save URL to `image_url` |
| `[ ]` | `Views/Fabrics/FabricsLinkingView.swift` | Checkmark toggle. Calls `linkFabric`/`unlinkFabric` via `fabric_links` table |

---

## Stage 11 — Fitting Room

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Fitting/FittingRoomView.swift` | Split: left = look list + stage badge, right = fit notes + photos from `media` |
| `[ ]` | `Views/Fitting/FitNoteCardView.swift` | area, note, status badge, relative date. Swipe-to-delete |
| `[ ]` | `Views/Fitting/GarmentNoteSheet.swift` | TextEditor, area picker, status picker, photo upload → `fitting-photos` bucket |
| `[ ]` | `Views/Fitting/PhotoCarouselView.swift` | Horizontal scroll of `AsyncImageView`. "+" → upload → `media` table insert |

---

## Architecture Cheatsheet

```
✅ Codable structs              NOT @Model — no SwiftData
✅ CodingKeys snake_case        match Postgres column names exactly
✅ @Observable ViewModels        async/await for all data ops
✅ AuthService as environment    gated at app root
✅ StorageService for photos     URLs in DB, bytes in Storage buckets
✅ RLS does the heavy lifting    no client-side auth checks needed for data access
✅ NavigationSplitView           iPad HIG pattern (unchanged)
✅ Error + Loading states        every VM has isLoading: Bool, error: String?
```

---

## Done When…

```
[ ] Sign up → profile created in Supabase → lands on Collections Home
[ ] Sign in → session restored on cold launch
[ ] Create a collection → appears in CollectionListView (fetched from Postgres)
[ ] Add looks to a collection → visible in Collection Flow
[ ] Add garments to a look → visible in Look detail
[ ] Add a fabric with swatch photo → photo in `fabric-swatches` bucket, URL in DB
[ ] Link a fabric to a garment → `fabric_links` row created
[ ] Add a FitNote → visible in Fitting Room
[ ] Upload a fitting photo → stored in `fitting-photos` bucket, `media` row created
[ ] Delete a collection → cascades server-side (ON DELETE CASCADE)
[ ] RLS: user A cannot see user B's collections
[ ] Sign out → returns to login screen
```
