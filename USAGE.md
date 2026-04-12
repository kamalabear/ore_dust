# Ore Dust — User's Guide

## What it does

Ore Dust provides a collection of mineral dusts — finely ground versions of ores and gems — that can be reassembled into their original ingots or gems through crafting. Each dust is marked with the `mineral_dust` group, making them recognizable to other mods.

Dusts are commonly dropped as bonus loot from crucible-type smelters (like the Lava Crucible), and they can also be obtained by crafting.

---

## Available dusts

### Core dusts (always available)

| Dust | Crafted from | Stack size |
|------|--------------|-----------|
| Diamond Dust | 1× Diamond (gem) | 64 |
| Gold Dust | 1× Gold Ingot | 64 |
| Copper Dust | 1× Copper Ingot | 64 |
| Iron Dust | 1× Iron Ingot | 64 |
| Coal Dust | 1× Coal Lump | 64 |
| Obsidian Dust | 1× Obsidian | 64 |
| Silver Dust | 1× Silver Ingot (moreores) | 64 |
| Indium Dust | 1× Indium Ingot (moreores) | 64 |

### Optional dusts (with moreores)

When the `moreores` mod is installed:

| Dust | Crafted from | Stack size |
|------|--------------|-----------|
| Tin Dust | 1× Tin Ingot | 64 |
| Mithril Dust | 1× Mithril Ingot | 64 |

---

## Crafting dusts

Each dust is registered as a shapeless craft recipe:

**9× [Dust] → 1× [Ingot/Gem]**

Examples:
- 9× Diamond Dust → 1× Diamond
- 9× Gold Dust → 1× Gold Ingot
- 9× Coal Dust → 1× Coal Lump
- 9× Tin Dust → 1× Tin Ingot (only with moreores)

Use your recipe book (if enabled) to see all available conversions.

---

## Using dusts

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

No in-game settings are exposed by ore_dust. Dust items are registered at mod load time based on installed dependencies.
