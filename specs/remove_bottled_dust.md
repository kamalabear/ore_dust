# Requirements Specification: Remove Bottled Dust from ore_dust

## Problem Statement

Bottled dust was introduced as the primary dust-to-ore conversion path, requiring players to combine 8 dusts with a glass bottle and then smelt the result. In actual gameplay this has proven cumbersome and unrewarding — the additional crafting step and glass bottle consumption adds friction without meaningful gameplay benefit. The feature should be removed, restoring a simpler progression path while keeping backward compatibility for existing worlds.

---

## User Stories

- **As a** player  
  **I want** to convert dusts directly into ingots without an intermediate bottling step  
  **So that** dust-to-ore conversion is simple and immediate.

- **As a** server admin  
  **I want** worlds with existing bottled dust items to migrate cleanly  
  **So that** players do not lose their inventory or placed nodes on upgrade.

- **As a** mod developer  
  **I want** the mod documentation to accurately reflect the current features  
  **So that** users and integrators understand the available conversion paths.

---

## Functional Requirements

**R1** — Bottled dust nodes (`ore_dust:bottled_*_dust`) must no longer be registered on mod load.

**R2** — Bottled dust crafting recipes (8 dusts + glass bottle → bottled dust) must no longer be registered on mod load.

**R3** — Bottled dust furnace recipes (bottled dust → ore bar) must no longer be registered on mod load.

**R4** — Bottled dust textures (`textures/dust_bottle_*.png`) must no longer be referenced.

**R5** — Existing bottled dust items in any inventory (player inventories, chests, furnace slots, or any other node inventory) must be converted to 8 regular dust items of the matching type on first load after the update.

**R6** — Existing bottled dust nodes placed in the world must be converted to 8 regular dust items of the matching type on first load after the update.

**R7** — The `ore_dust.enable_direct_dust_crafting` setting must be kept but its default changed to `true`, so that direct 9-dust → ingot crafting is enabled by default.

**R8** — The direct 9-dust → ingot crafting recipes must be registered conditionally, gated by the `ore_dust.enable_direct_dust_crafting` setting (which now defaults to `true`, so they are enabled out of the box).

**R9** — `USAGE.md` must be updated to remove the "Bottled Dust" section and reflect direct crafting as the primary path.

**R10** — `DEVELOPMENT.md` must be updated to remove the "Bottled Dust Registration" section and update the "Direct Dust-to-Ingot Crafting" section to reflect it as the default rather than legacy/optional behavior.

**R11** — `README.md` must be updated to remove references to bottled dust as the primary conversion path.

---

## Non-Functional Requirements

- **World persistence:** The migration of existing bottled dust items/nodes must happen silently on first load. No player interaction should be required.
- **Backward compatibility:** Servers upgrading from a version with bottled dust must not crash or lose data. Any bottled dust items not explicitly migrated should produce a warning in the log, not an error.
- **Documentation accuracy:** All user-facing documentation must be consistent after the removal — no orphan mentions of bottled dust.

---

## Acceptance Criteria

**AC-R1:** When the mod loads, no `ore_dust:bottled_*_dust` node is registered in `minetest.registered_items`.

**AC-R2:** No crafting recipe with output matching `ore_dust:bottled_*_dust` exists.

**AC-R3:** No furnace recipe with input matching `ore_dust:bottled_*_dust` exists.

**AC-R4:** No texture file `dust_bottle_*.png` is referenced by any registered item.

**AC-R5:**  
  Given a save with bottled dust items in any inventory (player inventory, chest, furnace slot, or other node inventory)  
  When the updated mod loads  
  Then each bottled dust item is replaced by 8 regular dust items of the same ore type.

**AC-R6:**  
  Given a save with bottled dust nodes placed in the world  
  When the updated mod loads  
  Then each bottled dust node is replaced by 8 regular dust item drops of the same ore type.

**AC-R7:**  
  Given a fresh install with no `minetest.conf` override  
  When the mod loads  
  Then `ore_dust.enable_direct_dust_crafting` evaluates to `true`.

**AC-R8:**  
  Given the mod is loaded with `ore_dust.enable_direct_dust_crafting` set to `true` (the default)  
  When a player places 9 of the same dust type on a crafting grid  
  Then the output is the corresponding ingot/gem.

**AC-R8b:**  
  Given the mod is loaded with `ore_dust.enable_direct_dust_crafting` set to `false` in `minetest.conf`  
  When a player places 9 of the same dust type on a crafting grid  
  Then no crafting output is produced.

**AC-R9:** USAGE.md contains no mention of "Bottled Dust" and describes direct 9-dust → ingot crafting as the primary conversion path.

**AC-R10:** DEVELOPMENT.md contains no "Bottled Dust Registration" section and describes direct crafting as the default path.

**AC-R11:** README.md contains no references to bottled dust as a conversion path.

---

## Open Questions

None — all design decisions have been resolved.

---

## Mod Compatibility & Balance Constraints

- **Cross-mod loot pools:** Crucible-type smelters (e.g., Lava Crucible) that scan for the `mineral_dust` group will see a smaller loot pool. This is acceptable — bottled dust nodes shared the `mineral_dust` group, so their removal is consistent with removing the feature.
- **moreores compatibility:** The removal affects optional bottled dusts (silver, tin, mithril) the same way as core dusts. The `moreores` conditional block in `dusts.lua` no longer needs bottled dust registrations.
- **Config setting:** The `ore_dust.enable_direct_dust_crafting` setting now defaults to `true`. Servers that explicitly set it to `false` will retain the disabled state. This preserves existing server configurations while making the default behavior match the removed-feature expectations.
- **Migration safety:** The item/node migration path (bottled dust → 8 regular dusts) is irreversible after upgrade. Admins should back up worlds before applying the update.
