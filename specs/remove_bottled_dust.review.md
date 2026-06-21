# Requirements Review: Remove Bottled Dust from ore_dust

## RESOLVED — All issues addressed.

Two issues were found in the initial review and have been corrected:

**Issue 1: R7 vs R8 conflict (resolved)**
- R8 was changed from "unconditionally" to "conditionally, gated by the setting"
- AC-R8 now has two sub-criteria: one for the default `true` case (recipes present) and one for the explicit `false` case (recipes absent), confirming the toggle is meaningful

**Issue 2: Active furnace slot edge case (resolved)**
- R5 was expanded from "player inventories or chests" to "any inventory (player inventories, chests, furnace slots, or any other node inventory)"
- AC-R5 updated to match

---

## Final Assessment

**PASS** — The spec is complete, consistent, testable, and implementation-agnostic. Ready for downstream implementation planning.
