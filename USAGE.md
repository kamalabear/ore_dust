# Ore Dust — User's Guide

## What it does

Ore Dust provides a collection of mineral dusts — finely ground versions of ores and gems. The primary way to convert dusts back to ingots is through **direct crafting**: combine 9 dusts of the same type in a 3×3 grid to produce the corresponding ingot or gem.

Each dust is a placeable node marked with the `mineral_dust` group, making it recognizable to other mods. Dusts are commonly dropped as bonus loot from crucible-type smelters (like the Lava Crucible), and they can also be obtained by crafting.

---

## Available dusts

### Core dusts (always available)

| Dust | Crafted from | Placeable |
|------|--------------|-----------|
| Diamond Dust | 1× Diamond (gem) | Yes |
| Gold Dust | 1× Gold Ingot | Yes |
| Copper Dust | 1× Copper Ingot | Yes |
| Iron Dust | 1× Iron Ingot | Yes |
| Coal Dust | 1× Coal Lump | Yes |
| Obsidian Dust | 1× Obsidian | Yes |

### Optional dusts (with moreores)

When the `moreores` mod is installed:

| Dust | Crafted from | Placeable |
|------|--------------|-----------|
| Silver Dust | 1× Silver Ingot | Yes |
| Tin Dust | 1× Tin Ingot | Yes |
| Mithril Dust | 1× Mithril Ingot | Yes |

## Direct Crafting

Combine 9 dusts of the same type in a 3×3 crafting grid to produce the corresponding ingot or gem. This is the primary dust-to-ore conversion method.

**9× [Dust] → 1× [Ingot/Gem]**

Examples:
- 9× Diamond Dust → 1× Diamond
- 9× Gold Dust → 1× Gold Ingot
- 9× Coal Dust → 1× Coal Lump

---

## Using Dusts

### As placeable decoration

Dusts can be placed on the ground as small piles for builds and scene dressing.

### In crucible smelters

The Lava Crucible (and compatible smelters) drop weighted dust bonuses when processing stone and compressed stone:

- **1 regular stone** → 1 dust (on bonus roll)
- **1 compressed block** → 1 higher-tier dust (on bonus roll)

All dust bonuses draw from the pool of registered dusts (ore_dust items). The pool grows if `technic` is installed.

### As currency or commerce

Dusts can serve as smaller-denomination units of ore wealth, useful for:
- Dividing precious materials among players
- Small-scale trading (i.e., "trade 3 diamond dust" instead of "trade 1 diamond + 6 gold")
- Crafting hybrid recipes that need fractional ore amounts

### Cross-mod crafting

Any mod can include dusts in its recipes. Since all dusts share the `mineral_dust` group, mods can craft with the group instead of specific dust names if desired.

---

## Configuration

### Direct Crafting (Default, Enabled)

By default, direct 9-dust → ingot crafting is enabled. This is the intended dust-to-ore conversion path.

### Disable Direct Crafting

**Setting:** `ore_dust.enable_direct_dust_crafting`
- **Type:** Boolean (checkbox in settings)
- **Default:** Enabled (checked)

When disabled, the 9-dust → ingot crafting recipes are removed. Available in Minetest Settings under "Ore Dust" category as "Enable Direct Dust Crafting".
