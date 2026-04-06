# Admin Room — Context
> Architecture decisions, meeting notes, retrospectives.

## What Lives Here
- **decisions/** — Architecture Decision Records (ADRs)
- **meetings/** — session notes, pairing call notes
- **retrospectives/** — end-of-phase or end-of-sprint retros

## ADR Format
```
# ADR: [Title]
Date: YYYY-MM-DD
Status: Accepted | Superseded | Deprecated

## Context
What situation forced this decision?

## Decision
What we decided.

## Consequences
What does this make easier? What does it make harder?
```

## Rules
- Log every significant architectural decision as an ADR before implementing it.
- Check this folder before making any architectural choices — it may already be decided.
- Superseded ADRs keep their file but update Status to "Superseded by [filename]".
