# Architecture Review: Remove Bottled Dust from ore_dust

## PASS

Architecture is complete, all RIDs are covered, all CIDs are consistent, all DIDs are respected.

---

## RID Coverage (Requirements → Architecture)

| RID | Covered By | Notes |
|-----|-----------|-------|
| R1 | C1 | Registration no longer registers bottled dust nodes |
| R2 | C1 | Registration no longer registers bottled dust crafting recipes |
| R3 | C1 | Registration no longer registers bottled dust furnace recipes |
| R4 | C1 | Bottled dust textures no longer referenced |
| R5 | C2 | Inventory scanning and conversion |
| R6 | C2 | Placed node scanning and conversion |
| R7 | C3 | Toggle kept, default changed to `true` |
| R8 | C1, C3 | Direct recipes gated by C3's setting value; C1 registers them conditionally |
| R9 | C4 | USAGE.md updated |
| R10 | C4 | DEVELOPMENT.md updated |
| R11 | C4 | README.md updated |

**All 11 RIDs are fully covered.** No orphan RIDs. No unmapped CIDs.

---

## CID Structure

| CID | Responsibility | RIDs Served |
|-----|---------------|-------------|
| C1 | Registration System | R1, R2, R3, R4, R8 |
| C2 | Data Migration | R5, R6 |
| C3 | Configuration System | R7, R8 |
| C4 | Documentation | R9, R10, R11 |

**No overlapping responsibilities.** Each CID has a clear, singular purpose. No god components. Boundaries are explicit.

---

## DID Enforcement

| DID | Constraint | Respected By |
|-----|-----------|-------------|
| D1 | Silent Migration | C2 runs automatically on first load with no player interaction required |
| D2 | No Data Loss | C2 converts every bottled dust to 8 regular dusts |
| D3 | Config Backward Compatibility | C3 respects explicit user config; only default changes |
| D4 | Documentation Consistency | C4 removes all bottled dust references from docs |

**All DIDs are respected.** No violations.

---

## System Boundaries

Clear separation of internal components (C1–C4) from external systems (Luanti engine, Lava Crucible, moreores). The only external dependency is the engine API for registration, inventory scanning, and settings access.

---

## Data & Control Flow

- Upgrade flow correctly identifies C2 as the trigger point with C1/C3 handling runtime behavior.
- Runtime flow correctly chains C3 → C1 (config drives registration).
- Control flow clearly separates first-load (with migration) from subsequent loads (migration dormant).
- No missing interaction paths.

---

## Failure Mode Coverage

| Failure | Coverage | Adequate? |
|---------|----------|-----------|
| Orphan unknown items during migration | Warned and discarded | Yes |
| Migration misses some inventories | Partial data loss risk noted | Yes (risk accepted) |
| Config setting missing/broken | Falls back to default `true` | Yes |
| Engine API changes | Mod fails to load | Yes |

Failure modes cover the key risks. No gaps identified.

---

## Risk Assessment

| Risk Tag | Finding | Affected |
|----------|---------|----------|
| COMP | Lava Crucible pool shrinkage is accepted and documented | Integration Points table |
| COMP | moreores bottled dusts removed cleanly | Integration Points table |
| PERF | No performance concern — one-time scan on upgrade only | C2 |
| BAL | Removal simplifies progression (no bottle/fuel cost) — intentional | Tradeoffs |
| MP | Migration is deterministic and server-side; no multiplayer risk | D1 |
| AMB | None | — |

No blocking, major, or unexpected risks.

---

## Summary

**PASS** — Ready for implementation planning.

- Full RID coverage
- Clean CID separation
- All DIDs respected
- Acceptable risk profile
