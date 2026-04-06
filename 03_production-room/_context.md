# Production Room — Context
> The build pipeline: brief → spec → build → output.

## What Lives Here
- **01_brief/** — what to build (feature requests, bug reports, scope definitions)
- **02_spec/** — how to build it (implementation plans, technical specs, checklists)
- **03_build/** — in-progress work notes, session context, pairing notes
- **04_output/** — shipped features linked to git commits

## Active Spec
`02_spec/2026-04-06_phase1-mvp_spec.md` — Phase 1 MVP build plan

## Rules
- Never skip stages. No output without a spec. No spec without a brief.
- Never write directly to `04_output/` — only move there after shipping.
- Spec must be checked before any Swift code is written.
- Output entries should reference the git commit SHA that delivered the feature.
- When starting a pairing session, drop a note in `03_build/` with date + what you're working on.

## Phase Tracker
| Phase | Status |
|-------|--------|
| Phase 1 — Local MVP | 🔨 In progress |
| Phase 2 — QA Deep Dive | Not started |
| Phase 3 — Production Tracking | Not started |
| Phase 4 — Collaboration & Export | Not started |
