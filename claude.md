# claude.md — Atelier Workspace Router
> Read this file at the start of every session. It is the floor plan of this workspace.

---

## Project Overview
**Project Name:** Atelier (repo: Couler)
**Owner:** Bassel Taleb
**Last Updated:** 2026-04-06
**Purpose:** iPadOS app for independent fashion designers to manage collections from concept to delivery, with QA built into every stage.

**Stack:** Swift · SwiftUI · SwiftData · MVVM · `@Observable` · iPadOS

---

## Workspace Floor Plan

```
/Couler/
├── claude.md                          ← YOU ARE HERE (read every session)
│
├── 01_writing-room/                   ← App Store copy, onboarding text, in-app strings, release notes
│   ├── _context.md
│   ├── briefs/
│   ├── drafts/
│   └── final/
│
├── 02_research-room/                  ← Domain knowledge, SwiftUI/SwiftData docs, UX decisions, competitors
│   ├── _context.md
│   ├── raw/
│   ├── synthesis/
│   └── reference/
│       └── 2026-04-01_atelier-concept_reference.md   ← product vision & domain model
│
├── 03_production-room/                ← The build pipeline
│   ├── _context.md
│   ├── 01_brief/                      ← What to build (feature requests, bug reports)
│   ├── 02_spec/                       ← How to build it
│   │   └── 2026-04-06_phase1-mvp_spec.md             ← Phase 1 build plan (active)
│   ├── 03_build/                      ← In-progress work notes, pairing context
│   └── 04_output/                     ← Shipped features (link to git commit)
│
├── 04_admin-room/                     ← Architecture decisions, meetings, retrospectives
│   ├── _context.md
│   ├── decisions/
│   │   └── 2026-04-06_swiftdata-local-first_adr.md   ← Phase 1 persistence decision
│   ├── meetings/
│   └── retrospectives/
│
└── 05_inbox/                          ← Unsorted inputs; triage here first
    └── _context.md
```

---

## Routing Table

| I need to… | Go to room | Read first |
|---|---|---|
| Write App Store copy, onboarding, strings | `01_writing-room/` | `_context.md` + relevant brief |
| Research a domain concept or API | `02_research-room/` | `_context.md` + reference files |
| Build a feature or fix a bug | `03_production-room/` | `_context.md` + spec in `02_spec/` |
| Log an architecture decision | `04_admin-room/decisions/` | `_context.md` |
| Process a new idea or feedback | `05_inbox/` | `_context.md` |
| Start a fresh session | This file | Then route to the relevant room |

---

## Active Work

| Item | Room | Stage | Status | Last Updated |
|---|---|---|---|---|
| Phase 1 MVP — Models | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — Shared UI | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — ViewModels | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — ContentView shell | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — Collections Home | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — Collection Flow | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — Fabrics Module | Production | Build | Not started | 2026-04-06 |
| Phase 1 MVP — Fitting Room | Production | Build | Not started | 2026-04-06 |

---

## Skills & Integrations

| Skill | Triggered by | Where used |
|---|---|---|
| `pdf` | "export to PDF" | Production Room → Output |
| `docx` | "create a Word doc" | Writing Room → Final |
| `pptx` | "create a deck / slides" | Writing Room → Final |
| `learn` | "teach me / explain" | Research Room |
| `schedule` | "remind me / run this daily" | Admin Room |

---

## Notes for Claude
- Read `_context.md` in the room you're entering before doing any work in that room.
- Read `03_production-room/02_spec/2026-04-06_phase1-mvp_spec.md` before writing any Swift code.
- Check `04_admin-room/decisions/` before making any architectural choices — the decision may already be recorded.
- Never write directly to `03_production-room/04_output/` — always pass through brief → spec → build first.
- Drop anything without a clear home into `05_inbox/` and flag it for triage.
- Follow the naming convention: `YYYY-MM-DD_topic-slug_type.md`. Hyphens within slugs, underscores between segments.
