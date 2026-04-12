# Atelier — Phase 1 Build Plan

> **App:** Fashion collection management for iPadOS
> **Stack:** SwiftUI · SwiftData · MVVM · `@Observable`
> **Scope:** Local-only MVP — collections, garments, fabrics, photos, QA checklists

---

## How to Use This

- `[ ]` = not started
- `[~]` = in progress
- `[x]` = done
- Add your initials next to items you own (e.g. `[~] BT`)

---

## Dependency Map

```
Models (fix/create)
       │
       ▼
AtelierApp.swift (register all models)
       │
       ▼
Shared UI Components
       │
       ▼
ViewModels (Collections, Fabrics, Fitting)
       │
       ▼
ContentView (NavigationSplitView shell)
       │
       ├── Stage 6: Collections Home
       │         └── Stage 7: CollectionFlowView (hub)
       ├── Stage 8: Fabrics Module
       └── Stage 9: Fitting Room
```

---

## Stage 1 — Model Layer
> **Must complete first. Everything depends on this compiling clean.**

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Models/QACheckItem.swift` | **New file.** `@Model`: id, prompt, status (pending/pass/fail), notes?, photoData: [Data], createdAt, garment? back-ref |
| `[ ]` | `Models/Fabric.swift` | **Expand.** Add: supplier?, costPerMeter?, photoData: [Data], garments: [Garment]. Remove `imageUrl` (Phase 1 is local — store photo data inline, not as a URL) |
| `[ ]` | `Models/Garment.swift` | **Expand.** Add: name, sku?, GarmentStatus enum (concept/pattern/sample/approved/production/delivered — CaseIterable), sizeRange?, colorway?, photoData: [Data], qaItems: [QACheckItem] (cascade), fabrics: [Fabric]. Replace `notes: String?` with `fitNotes: [FitNote]` (cascade) |
| `[x]` | `Models/FitNote.swift` | **Implemented.** Universal note model — all content fields optional (body?, photoData?, status defaults to .open). Used everywhere a user adds a note. `garment: Garment?` back-ref |
| `[ ]` | `Models/Look.swift` | Add `@Relationship` on garments, add `collection: Collection?` inverse, add `sortOrder: Int` |
| `[ ]` | `Models/Collection.swift` | Add `var looks: [Look]` (cascade), `var collectionDescription: String?` |

---

## Stage 2 — App Entry Point

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Atelier/AtelierApp.swift` | Expand `.modelContainer(for:)` to register all 6 models explicitly: `[Collection.self, Garment.self, Fabric.self, Look.self, QACheckItem.self, FitNote.self]` |

---

## Stage 3 — Shared UI Components
> No ViewModel dependencies — build once, use everywhere.

| Done | File | What It Does |
|------|------|--------------|
| `[ ]` | `Views/Shared/StatusBadge.swift` | Pill badge `(label: String, color: Color)` + static factories for Collection.Status and Garment.GarmentStatus |
| `[ ]` | `Views/Shared/EmptyStateView.swift` | systemImage + title + message + optional CTA button |
| `[ ]` | `Views/Shared/AppButton.swift` | Variants: `.primary` (filled), `.secondary` (outlined), `.destructive` |
| `[ ]` | `Views/Shared/ImagePickerView.swift` | Wraps PhotosPicker (library) + UIImagePickerController (camera). confirmationDialog to choose. Output: `[Data]` at JPEG 0.7 quality |
| `[ ]` | `Views/Shared/SearchBarView.swift` | TextField + magnifying glass. Binds to `@Binding<String>` |

> **⚠️ Add to Info.plist (Xcode target settings, not in code):**
> - `NSCameraUsageDescription` → "Atelier uses the camera to capture fabric swatches and garment samples."
> - `NSPhotoLibraryUsageDescription` → "Atelier accesses your photo library to import images."

---

## Stage 4 — ViewModels
> All `@Observable`. Receive `ModelContext` at init. Reads via `@Query` in views — VMs own mutations + UI state only.

| Done | File | Key API |
|------|------|---------|
| `[ ]` | `ViewModels/CollectionsViewModel.swift` | `createCollection`, `updateCollection`, `deleteCollection`. State: `isShowingCreateSheet`, `searchText` |
| `[ ]` | `ViewModels/FabricsViewModel.swift` | `addFabric`, `updateFabric`, `deleteFabric`, `linkFabric(_:to:)`, `unlinkFabric(_:from:)`. Scoped to a `Collection` |
| `[ ]` | `ViewModels/FittingViewModel.swift` | `addFitNote`, `deleteFitNote`, `setQAStatus`, `addQAItem`, `deleteQAItem`, `qaProgress(for:) -> (passed: Int, total: Int)` |
| `[ ]` | Other VMs (Design, Story, Approval, Auth) | **Stub only** — empty `@Observable class {}`. Deferred to Phase 2+ |

---

## Stage 5 — Navigation Shell

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Atelier/ContentView.swift` | Replace "Hello World" with `NavigationSplitView`. Sidebar: Collections / Fabrics / Fitting Room. Content: section list. Detail: `CollectionFlowView` or `EmptyStateView` |

```
┌──────────┬────────────────────┬──────────────────────────────┐
│ SIDEBAR  │    CONTENT         │         DETAIL               │
│          │                    │                              │
│ ● Colls  │  CollectionList    │   CollectionFlowView         │
│   Fabrics│  (or FabricsLib)   │   (Pieces | Fabrics | QA)   │
│   Fitting│  (or FittingRoom)  │                              │
└──────────┴────────────────────┴──────────────────────────────┘
```

---

## Stage 6 — Collections Home

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Home/CollectionListView.swift` | `@Query(sort: \Collection.createdAt, order: .reverse)`. `LazyVGrid` 2-col. SearchBarView. "+" toolbar → create sheet. Swipe-to-delete |
| `[ ]` | `Views/Home/CollectionCard.swift` | Name, season, StatusBadge, garment count, fabric count, relative date. Rounded rect + status-colored top accent |

> Create-collection sheet fields: **Name** (required), **Season** (required), **Status** Picker (defaults to `.concept`)

---

## Stage 7 — Collection Flow (Hub for One Collection)

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Collection/ProgressStepperView.swift` | Horizontal pipeline: `concept → development → production → delivered`. Tap a stage to update `collection.status` |
| `[ ]` | `Views/Collection/CollectionFlowView.swift` | Segmented Picker at top. Three tabs: Pieces / Fabrics / QA |

```
CollectionFlowView
├── ProgressStepperView
└── Segmented Picker
    ├── [Pieces]  → garment list → garment detail sheet
    │               fields: name, SKU, category, status, colorway, size range,
    │               notes, photos, linked fabrics, inline QA checklist
    ├── [Fabrics] → FabricsLibView (scoped to this collection)
    └── [QA]      → per-garment row: name + progress bar (passed / total)
```

> Garment detail: implement inline in CollectionFlowView or as new `Views/Design/GarmentDetailView.swift`

---

## Stage 8 — Fabrics Module

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Fabrics/FabricsLibView.swift` | `collection: Collection?` param. Nil = global view. `LazyVGrid` 3-col. SearchBar. "+" → `FabricDetailSheet` |
| `[ ]` | `Views/Fabrics/FabricsCardView.swift` | Swatch thumbnail (first of photoData), name, material, weight chip, supplier |
| `[ ]` | `Views/Fabrics/FabricDetailSheet.swift` | Create/edit sheet. Fields: name, material, weight Picker, supplier, cost, notes, photos via `ImagePickerView` |
| `[ ]` | `Views/Fabrics/FabricsLinkingView.swift` | Collection fabrics list with checkmark toggle. Calls `linkFabric`/`unlinkFabric` |

---

## Stage 9 — Fitting Room

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Views/Fitting/PhotoCarouselView.swift` | Horizontal ScrollView of `[Data]` thumbnails. Tap = full-screen viewer. "+" → `ImagePickerView`. `@Binding<[Data]>` output |
| `[ ]` | `Views/Fitting/FitStatusBadgeView.swift` | open = orange, resolved = green. Can delegate to `StatusBadge` factory |
| `[ ]` | `Views/Fitting/FitNoteCardView.swift` | body, relative date, photo thumbnail, status badge. Swipe-to-delete, tap-to-edit |
| `[ ]` | `Views/Fitting/GarmentNoteSheet.swift` | TextEditor (body), optional photo, status Picker (open/resolved) |
| `[ ]` | `Views/Fitting/FittingRoomView.swift` | iPad split: left = garment list + status badge, right = fit notes + PhotoCarouselView |

---

## Stage 10 — Preview Helper

| Done | File | Notes |
|------|------|-------|
| `[ ]` | `Utilities/PreviewContainer.swift` | **New file.** In-memory `ModelContainer` + seeded sample data. All `#Preview` blocks use `.modelContainer(previewContainer)` |

---

## Deferred — Phase 2+

| File(s) | Reason |
|---------|--------|
| `Views/Auth/LoginView.swift`, `RegisterView.swift` | Phase 4 — Supabase auth |
| `Views/Story/*` | Phase 2+ |
| `Views/Approval/*` | Phase 2+ |
| `Views/Design/DrawingCanvasView.swift` | Phase 2+ — PencilKit |
| `Services/SupabaseClient.swift` | Keep, don't expand yet |

---

## Architecture Cheatsheet

```
✅ @Query in Views           reads belong in the view layer (lifecycle-driven)
✅ Mutations in ViewModels   context.insert / context.delete live in @Observable VMs
✅ @Observable               NOT ObservableObject (iOS 26.2 deployment target)
✅ NavigationSplitView       NOT TabView (iPad HIG pattern)
✅ persistentModelID         use in #Predicate to filter by parent relationship
✅ photoData: [Data]         inline JPEG 0.7 quality (~200-400 KB), no file paths in Phase 1
✅ Cascade deletes           Collection → Garment → QACheckItem
                             Garment ↛ Fabric (nullify — fabrics are shared)
```

---

## Done When…

```
[ ] Project builds with zero errors after Stage 1 + 2
[ ] Create a collection → appears in CollectionListView
[ ] Add garments to a collection → visible in Pieces tab
[ ] Add a fabric → visible in Fabrics tab, can be linked to a garment
[ ] Add QA items to a garment → QA tab shows correct progress bar
[ ] Add a FitNote with photo → visible in Fitting Room
[ ] Delete a collection → cascades to garments + QA items
[ ] Cold launch → all data persists (SwiftData round-trip)
[ ] Camera + photo library picker work on device (not Simulator only)
```
