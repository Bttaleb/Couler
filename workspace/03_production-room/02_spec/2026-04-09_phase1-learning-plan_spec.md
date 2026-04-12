# Phase 1 Learning Build Plan
**Date:** 2026-04-09
**Stage:** Spec
**Status:** Active

---

## Dependency Chain

```
Stage 3  →  Build the LEGO bricks (shared UI components)
Stage 5  →  Build the stage (navigation shell)
Stage 6  →  Put the first real content on stage (collections list)
Stage 7  →  Navigate into that content (collection detail + garments)
Stage 8  →  Add supporting content (fabrics + linking)
Stage 9  →  Build the most complex screen using everything above
```

> The navigation structure loads first visually — but shared components must exist before the shell can use them. Build the bricks before the house.

---

## Stage 3 — Shared UI Components

**Why first?** Every screen in Stages 5–9 reaches for these. Build once, reuse everywhere.

### Learning Milestones

| Milestone | Core Concept | What to build |
|---|---|---|
| 3a | `ViewBuilder` + composition | `AppButton` — a wrapper around `Button` with consistent styling |
| 3b | Conditional rendering | `EmptyStateView` — shows when a list has no data |
| 3c | `@Binding` for two-way data flow | `SearchBarView` — parent owns the text, view just displays it |
| 3d | `PhotosPicker` + permissions | `ImagePickerView` — lets users pick a photo from their library |

### Key Question Before Writing `SearchBarView`
Who should own the search text — the search bar or the list? Your answer tells you whether you need `@State` or `@Binding`.

### Common Mistakes
- Making components too specific to one screen
- Putting filtering logic inside the search bar (it should only report what the user typed)
- Skipping `EmptyStateView` — every list needs it from day one

### Verification Checkpoint
> If I use `AppButton` in 10 different views and want to change the corner radius, how many files do I touch? If more than 1, the component design is wrong.

---

## Stage 5 — Navigation Shell

**Why before Collections?** `CollectionListView` needs somewhere to render. On iPad, that's a `NavigationSplitView`. You can't test a screen until the shell exists.

### Learning Milestones

| Milestone | Core Concept | What to build |
|---|---|---|
| 5a | `NavigationSplitView` anatomy | Sidebar + content placeholder |
| 5b | `enum` for navigation state | `AppTab` enum: `.collections`, `.fabrics`, `.fittingRoom` |
| 5c | `@State` navigation binding | Sidebar selection drives the content column |
| 5d | Environment injection | Pass `AuthManager` down so any screen can access current user |

### Key Question Before Coding
Draw the three-column layout on paper first: sidebar / content / detail. Which column holds the section list? Which holds garment details?

### Common Mistakes
- Hardcoding `"Collections"` strings instead of using an enum
- Putting navigation logic inside individual views
- Forgetting that iPad `NavigationSplitView` behaves differently than iPhone — test on iPad simulator

### Verification Checkpoint
> Tap each sidebar item. Does the content area change? Can you navigate forward and back without crashing?

---

## Stage 6 — Collections Home

**Why now?** You have components (Stage 3) and a shell (Stage 5). Now fill the shell with real data for the first time.

### Learning Milestones

| Milestone | Core Concept | What to build |
|---|---|---|
| 6a | `LazyVGrid` + `GridItem` | 2-column grid of placeholder cards |
| 6b | `@Observable` data flow | Wire `CollectionsViewModel` — call `loadCollections()` on appear |
| 6c | `task {}` modifier | Async data loading when the view appears |
| 6d | `.sheet()` presentation | "New Collection" modal form |
| 6e | `.onDelete` + `swipeActions` | Swipe a card to delete |

### The Data Flow Chain
```
View appears
    → calls ViewModel.loadCollections()
    → ViewModel fetches from DatabaseService
    → DatabaseService returns [Collection]
    → ViewModel updates @Observable property
    → View automatically re-renders
```
> The view never touches the database. The ViewModel never touches the UI.

### Key Question
`onAppear` runs synchronous code. `task {}` runs async code. Your `loadCollections()` is `async`. Which do you use, and why can't you use the other?

### Common Mistakes
- Calling `loadCollections()` inside `init()` — use `task {}` instead
- Storing data in the View with `@State var collections` — it belongs in the ViewModel
- Not showing `EmptyStateView` when the array is empty

### Verification Checkpoint
> Create a collection. Kill and relaunch the app. Is the collection still there? If yes, the data layer is working end-to-end.

---

## Stage 7 — Collection Flow Hub

**Why now?** You need a list (Stage 6) before you can navigate to a detail. Garments and fabrics need a collection to live inside.

### Learning Milestones

| Milestone | Core Concept | What to build |
|---|---|---|
| 7a | Navigation to detail | Tapping a `CollectionCard` pushes to `CollectionFlowView` |
| 7b | Passing data between views | `CollectionFlowView` receives a `Collection` |
| 7c | `TabView` inside a detail | Three tabs: Pieces, Fabrics, QA |
| 7d | Custom `ProgressStepperView` | Visual indicator of collection stage (Draft → Delivered) |
| 7e | Inline garment form | Expandable form to add a garment to the collection |

### Key Question
You have two options for passing data to `CollectionFlowView`:
- Pass the whole `Collection` struct
- Pass just the `collection.id` and fetch inside the view

What are the tradeoffs? Which is better for a view that might edit the collection?

### Common Mistakes
- Nesting `NavigationStack` inside `NavigationSplitView` incorrectly (causes double nav bars)
- Creating a new `CollectionsViewModel` inside the detail view instead of passing state down
- Building the tab UI before navigation works — get navigation right first

### Verification Checkpoint
> From Collections Home, tap a card. Does it navigate to the detail? Can you see the correct collection name? Can you tab between Pieces / Fabrics / QA without crashing?

---

## Stage 8 — Fabrics Module

**Why now?** Garments exist (Stage 7). You can now link fabrics to them. The linking UI needs both a fabric list and a garment to link to.

### Learning Milestones

| Milestone | Core Concept | What to build |
|---|---|---|
| 8a | `FabricsViewModel` (currently empty stub) | CRUD for fabrics, following same pattern as `GarmentsViewModel` |
| 8b | `FabricsLibView` | Grid of fabric cards, reusing `LazyVGrid` from Stage 6 |
| 8c | `FabricDetailSheet` | Bottom sheet with fabric details, edit form, weight picker |
| 8d | `FabricsLinkingView` | UI to link/unlink a fabric to a garment |

### Key Question
When a user taps "Link Fabric" on a garment, what should they see? A list of all fabrics? Only unlinked ones? How do you show which are already linked?

### Common Mistakes
- `FabricsViewModel` is an empty 8-line stub — build from scratch following `GarmentsViewModel`'s pattern
- Linking fabric IDs to garment IDs directly in the view instead of through the ViewModel
- Not refreshing the UI after a link/unlink

### Verification Checkpoint
> Add a fabric. Link it to two different garments. Open each garment — do both show the fabric? Unlink from one. Does it disappear from that garment but stay on the other?

---

## Stage 9 — Fitting Room

**Why last?** Depends on everything: garments (Stage 7), fabrics (Stage 8), photos (Stage 3's `ImagePickerView`). The most complex layout in Phase 1.

### Learning Milestones

| Milestone | Core Concept | What to build |
|---|---|---|
| 9a | `FittingViewModel` (stub + typo to fix first) | Load garments for a look, load fit notes per garment |
| 9b | iPad split layout | Two-column layout within the fitting room |
| 9c | `PhotoCarouselView` | Horizontal scrolling photo reel (`ScrollView(.horizontal)`) |
| 9d | Full-screen photo viewer | Tap a photo → full-screen overlay with pinch-to-zoom |
| 9e | `FitNoteCardView` + `GarmentNoteSheet` | Add/edit/resolve fit notes per garment |
| 9f | `FitStatusBadgeView` | Reuses `StatusBadge` from Stage 3 |

### Fix Before Writing Any Code
Rename `FittingVIewModel.swift` → `FittingViewModel.swift` (capital `I` in `VIewModel` is a typo).

### Key Question
Sketch the fitting room layout on paper: garment list + photo carousel + fit notes, all visible simultaneously on iPad. Which direction does each element scroll? Where does "Add Fit Note" live?

### Common Mistakes
- Building the photo carousel before the split layout — place components after knowing where they go
- Loading all fit notes for all garments at once — load per selected garment
- Not handling empty states ("No photos yet", "No fit notes yet")

### Verification Checkpoint
> Select a garment. Add two photos. Add a fit note marked "pending". Resolve it. Does the status badge update? Switch garments — does the carousel update?

---

## At a Glance

| Stage | What you're building | Key SwiftUI concept |
|---|---|---|
| 3 | Shared UI components | `@Binding`, `ViewBuilder`, `PhotosPicker` |
| 5 | Navigation shell | `NavigationSplitView`, `enum` state, environment |
| 6 | Collections home | `LazyVGrid`, `task {}`, `.sheet()`, `.onDelete` |
| 7 | Collection detail + garments | Navigation, `TabView`, data passing |
| 8 | Fabrics library + linking | Many-to-many UI, ViewModel from scratch |
| 9 | Fitting room | Complex layout, photo carousel, async per-selection loading |
