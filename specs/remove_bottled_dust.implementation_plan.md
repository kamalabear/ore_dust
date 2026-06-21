# Implementation Plan: Remove Bottled Dust from ore_dust

## Goal

Remove the bottled dust feature from ore_dust, migrate existing bottled dust items to regular dusts, and restore direct 9-dust → ingot crafting as the default conversion path.

---

## Scope

**Included:**
- Removal of bottled dust node, crafting recipe, and furnace recipe registrations
- Removal of bottled dust texture references
- One-time migration of existing bottled dust items and placed nodes to 8 regular dusts
- Changing the `ore_dust.enable_direct_dust_crafting` default to `true`
- Updating USAGE.md, DEVELOPMENT.md, README.md

**Excluded:**
- Any changes to dust node registration (placeable dust piles remain unchanged)
- Any changes to moreores integration beyond removing bottled dust registrations
- Any changes to lava_crucible or other external mods

---

## Execution Plan

### Step 1: Change configuration default
- **Description:** Change the default value of `ore_dust.enable_direct_dust_crafting` from `false` to `true` in both `dusts.lua` (where the setting is read) and `settingtypes.txt` (where the default is declared for the settings menu).
- **Purpose:** Direct 9-dust → ingot crafting becomes the default conversion path after bottled dust is removed.
- **Implements RIDs:** R7
- **Affects CIDs:** C3
- **Respects DIDs:** D3 (existing explicit config values are not touched, only the fallback default changes)
- **Risks:** None

### Step 2: Remove bottled dust registration code
- **Description:** Remove the `register_bottled_dust()` helper function and all calls to it from `dusts.lua`. Remove bottled dust node registrations (`ore_dust:bottled_*_dust`), bottled dust crafting recipes (8 dusts + bottle → bottled dust), and bottled dust furnace recipes (bottled dust → ore bar). Remove any texture file references (`dust_bottle_*.png`).
- **Purpose:** Eliminate all bottled dust gameplay elements from the mod.
- **Implements RIDs:** R1, R2, R3, R4
- **Affects CIDs:** C1
- **Respects DIDs:** None directly
- **Risks:** None

### Step 3: Implement one-time data migration
- **Description:** Add logic in `init.lua` (or a new `migration.lua` loaded from `init.lua`) that runs on first mod load after upgrade. The logic scans all player inventories, all node inventories (chests, furnaces, etc.), and all loaded/known placed nodes for bottled dust items. Each bottled dust item is replaced with 8 regular dust items of the matching type (e.g., `ore_dust:bottled_gold_dust` → 8× `ore_dust:gold_dust`). For placed bottled dust nodes, the node is removed and 8 regular dust items are dropped into the world. Migration activity is logged.
- **Purpose:** Preserve player value by converting existing bottled dust into equivalent regular dusts, avoiding data loss during upgrade.
- **Implements RIDs:** R5, R6
- **Affects CIDs:** C2
- **Respects DIDs:** D1 (runs automatically, no player interaction), D2 (every bottled dust is converted, nothing discarded)
- **Risks:** Minor risk of partial coverage if a mod adds a custom container type not recognized by the scan. This is accepted — orphan items become unknown nodes and are logged as warnings per the architecture failure modes.

### Step 4: Update USAGE.md
- **Description:** Remove the entire "Bottled Dust" section (crafting instructions, smelting instructions, bottle-type notes). Update the introductory paragraph to describe direct 9-dust → ingot crafting as the primary conversion path. Update the "Direct Crafting (Legacy)" section to be simply "Direct Crafting" and describe it as the default path.
- **Purpose:** User documentation must accurately reflect the removal and the new default.
- **Implements RIDs:** R9
- **Affects CIDs:** C4
- **Respects DIDs:** D4 (no orphan bottled dust references remain)
- **Risks:** None

### Step 5: Update DEVELOPMENT.md
- **Description:** Remove the "Bottled Dust Registration" section entirely. Update the "Direct Dust-to-Ingot Crafting (Legacy)" section to remove the "(Legacy)" designation, note that it is the default path, and remove references to bottled dust as the primary system. Update the "Crafting recipes" section to remove the bottled dust recipe table.
- **Purpose:** Developer documentation must accurately reflect the post-removal architecture.
- **Implements RIDs:** R10
- **Affects CIDs:** C4
- **Respects DIDs:** D4 (no orphan bottled dust references remain)
- **Risks:** None

### Step 6: Update README.md
- **Description:** Remove all references to bottled dust as a conversion path in the feature overview. Update any mentions of the "three primary purposes" or similar that reference bottled dust.
- **Purpose:** Top-level mod description must be consistent with the updated feature set.
- **Implements RIDs:** R11
- **Affects CIDs:** C4
- **Respects DIDs:** D4 (no orphan bottled dust references remain)
- **Risks:** None

---

## System Impact Overview

| CID | Component | Impact |
|-----|-----------|--------|
| C1 | Registration System | Removes ~30 lines of bottled dust registration code; direct crafting registration remains but gated by new default |
| C2 | Data Migration | New transient component added (~20-40 lines, inactive after first load) |
| C3 | Configuration System | One value default changed (`false` → `true`); no structural changes |
| C4 | Documentation | Three files updated; no structural or behavioral changes |

**Unchanged systems:**
- Core dust node registration (placeable dust piles)
- moreores conditional detection
- Cross-mod `mineral_dust` group scanning (pool shrinks but mechanism unchanged)
- All dust textures except `dust_bottle_*.png`

---

## Traceability Map

```text
R1  → Step 2
R2  → Step 2
R3  → Step 2
R4  → Step 2
R5  → Step 3
R6  → Step 3
R7  → Step 1
R8  → Step 1 (default change enables the gated recipes)
R9  → Step 4
R10 → Step 5
R11 → Step 6
```

```text
Step 1 → R7, R8
Step 2 → R1, R2, R3, R4
Step 3 → R5, R6
Step 4 → R9
Step 5 → R10
Step 6 → R11
```

---

## Validation Plan

| Validation Step | Verifies | Method |
|----------------|----------|--------|
| Load mod, verify `ore_dust:bottled_*_dust` is not registered | AC-R1 (R1) | Check `minetest.registered_items` |
| Verify no crafting recipe outputs `ore_dust:bottled_*_dust` | AC-R2 (R2) | Check `minetest.get_craft_recipe` for each bottled dust |
| Verify no furnace recipe inputs `ore_dust:bottled_*_dust` | AC-R3 (R3) | Check furnace recipe registry |
| Verify no `dust_bottle_*.png` referenced by any item | AC-R4 (R4) | Inspect texture path references in registration code |
| Place bottled dust in player inventory, load mod, verify 8 regular dusts appear | AC-R5 (R5) | Test world with known-state save |
| Place bottled dust node in world, load mod, verify 8 regular dust items drop | AC-R6 (R6) | Test world with known-state save |
| Fresh install (no config override), load mod, verify `enable_direct_dust_crafting` reads `true` | AC-R7 (R7) | Read setting value at load |
| Set `enable_direct_dust_crafting = false`, load mod, verify 9-dust craft produces no output | AC-R8b (R8) | Test crafting grid |
| Set `enable_direct_dust_crafting = true` (default), verify 9-dust → ingot craft works | AC-R8 (R8) | Test crafting grid |
| Read USAGE.md — verify no "Bottled Dust" mention, direct crafting described as primary | AC-R9 (R9) | File review |
| Read DEVELOPMENT.md — verify no "Bottled Dust Registration" section | AC-R10 (R10) | File review |
| Read README.md — verify no bottled dust references | AC-R11 (R11) | File review |

---

## Risks & Constraints

| Risk | Type | Affects | Description |
|------|------|---------|-------------|
| Custom container types missed by migration scan | COMP | R5, R6, C2 | If a mod adds a custom container type not recognized by the inventory scan, bottled dust in those containers may become orphan items. Mitigation: log warnings for any orphan items encountered. |
| Lava Crucible pool shrinkage | COMP | C1 | Removed bottled dust nodes were in the `mineral_dust` group. Crucible loot pools shrink. Accepted per requirements. |
| Texture files may remain on disk | COMP | R4, C1 | `dust_bottle_*.png` files in the textures directory are no longer referenced but may persist. This is harmless — orphan files do not cause errors. Consider deleting them as a cleanup step. |
| no performance risk | PERF | — | Migration is one-time; no ongoing cost. |
| No balance risk | BAL | — | Removal simplifies progression intentionally. |
| No multiplayer risk | MP | — | Migration is deterministic and server-authoritative. |

---

## Dependencies

| Dependency | Type | Affects |
|-----------|------|---------|
| Step 1 must precede or be concurrent with Step 2 | Execution ordering | C3 → C1 (config value must be correct before registration logic runs) |
| Step 3 depends on Step 2 (cannot migrate what is still registered) | Execution ordering | C1 → C2 |
| Steps 4–6 are independent of Steps 1–3 | Conceptual | C4 only |
| D1 (Silent Migration) constrains Step 3 implementation | DID | C2 |
| D2 (No Data Loss) constrains Step 3 implementation | DID | C2 |
| D3 (Config Backward Compatibility) constrains Step 1 implementation | DID | C3 |
| D4 (Documentation Consistency) constrains Steps 4–6 implementation | DID | C4 |

---

## Follow-up Questions

None — all design decisions are resolved in the requirements and architecture.
