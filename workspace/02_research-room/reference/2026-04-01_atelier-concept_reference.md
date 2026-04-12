# Atelier — Collection Management for Fashion Designers

## Vision
An all-in-one iPad app for independent fashion designers and fashion schools to manage collections from concept to delivery, with quality assurance built into every stage.

## Target Users (Phase 1)
- Independent/emerging designers managing solo
- Fashion students learning the production pipeline
- Small brand teams (2-5 people)

## The Problem
Designers currently juggle:
- Spreadsheets for tracking pieces, fabrics, costs
- Notes apps for QA checklists
- Photo libraries for reference/samples
- Email/text for communicating with manufacturers
- No single system ties a garment from sketch → sample → QA → production

## Core Domain Concepts

### Collection
A seasonal or thematic group of pieces (e.g., "Spring 2027", "Capsule Drop 1")
- Has a name, season, status (concept → development → production → delivered)
- Contains multiple pieces

### Piece / Garment
An individual item in a collection (e.g., "Oversized Linen Blazer")
- Name, SKU, category (top, bottom, outerwear, accessory, etc.)
- Colorways (same piece, different colors/fabrics)
- Size range
- Tech pack reference (measurements, construction details)
- Status: concept → pattern → sample → approved → production → delivered

### Fabric / Material
- Name, composition (e.g., "100% linen, 180gsm")
- Supplier
- Cost per yard/meter
- QA properties: shrinkage %, color fastness rating, weight tolerance
- Swatches (photos)

### Quality Checkpoint
QA built into the lifecycle, not bolted on after:
- **Fabric QA**: weight, shrinkage, color fastness, hand feel — checked when material arrives
- **Sample QA**: measurements vs. tech pack, stitching, fit — checked on first sample
- **Production QA**: defect rate, consistency across sizes, final inspection
- Each checkpoint: pass / fail / conditional (with notes + photos)
- History: who checked, when, what was found

### Supplier / Manufacturer
- Name, contact, location
- Materials they supply or production they handle
- Lead times
- QA track record (defect rates over time)

## Feature Phases

### Phase 1 — Foundation (MVP)
- [ ] Create/manage collections
- [ ] Add pieces to a collection with basic info
- [ ] Add fabrics/materials with properties
- [ ] Photo capture (iPad camera for swatches, samples)
- [ ] Basic QA checklist per piece (pass/fail with notes)
- [ ] Local data storage (Core Data or SwiftData)

### Phase 2 — QA Deep Dive
- [ ] QA checkpoints at each lifecycle stage (fabric → sample → production)
- [ ] Measurement tracking (expected vs. actual with tolerances)
- [ ] Defect logging with photos and categorization
- [ ] QA dashboard — which pieces passed, which need attention

### Phase 3 — Production Tracking
- [ ] Supplier/manufacturer directory
- [ ] Cost tracking per piece (fabric + labor + shipping)
- [ ] Timeline tracking (expected vs. actual delivery dates)
- [ ] Status board — where is each piece in the pipeline?

### Phase 4 — Collaboration & Export
- [ ] Share collection/piece details (PDF export of tech packs)
- [ ] Multi-user support (designer + production manager)
- [ ] Cloud sync (iCloud or Supabase)

## Tech Stack
- **Platform:** iPadOS
- **Language:** Swift
- **UI:** SwiftUI
- **Data:** SwiftData (Apple's modern persistence)
- **Architecture:** MVVM
- **Photos:** PhotosUI / iPad camera integration

## Open Questions
- What does a "tech pack" look like? (This is the spec sheet manufacturers use)
- What QA standards exist in fashion? (ISO, brand-specific?)
- What do existing tools (Techpacker, Backbone PLM) get wrong?
- Should this support Apple Pencil for annotating samples/patterns?
