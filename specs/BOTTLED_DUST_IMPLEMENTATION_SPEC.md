# Implementation Spec: Bottled Dust Crafting & Smelting

**Feature:** Bottled dust crafting and furnace smelting  
**Status:** Ready for implementation  
**Created:** 7 June 2026  

---

## Goal & Scope

Add bottled dust items and recipes to ore_dust as the primary dust-to-ore conversion path:
- **Crafting:** 8 dusts (same type) + 1 glass bottle → 1 bottled dust item
- **Furnace smelting:** 1 bottled dust → 1 ore bar (matching type)
- **Coverage:** All 9 existing dust types (6 core + 3 optional moreores)
- **Default behavior:** Direct 9-dust → ingot crafting is **disabled by default**; bottled dust becomes the intended progression
- **Config toggle:** Setting `enable_direct_dust_crafting = false` (default) requires bottled dust; set to `true` to restore old direct crafting

This feature establishes bottled dust as the intentional and primary dust-to-ore conversion system, with optional backward-compatibility support via config.

---

## Constraints & Assumptions

1. **Standard furnace limitation:** Minetest's default furnace supports single-output cooking recipes. Empty glass bottles cannot be returned as a second furnace output. Decision: furnace recipe outputs ore bar only; empty bottle is consumed. *(This can be enhanced later if a multi-output furnace becomes available.)*
2. **No new dependencies:** Feature uses only `default` mod (glass bottle, ingots) and optional `moreores`.
3. **Design change:** Direct 9-dust → ingot crafting is disabled by default. This is a breaking change by design, intended to make bottled dust the primary path. Config toggle `enable_direct_dust_crafting` allows servers/worlds to restore old behavior if needed.
4. **Version bump:** Since ore_dust is not yet in the Luanti catalog, this is a non-breaking design change for current users. Version should be bumped to reflect the new feature (e.g., 1.0.0 if not previously versioned).
5. **Texture creation:** 9 new textures required (one per bottled dust type).

---

## Files to Modify / Create

| File | Action | Purpose |
|------|--------|---------|
| [dusts.lua](dusts.lua) | Modify | Add `register_bottled_dust()` helper; register bottled dusts & recipes; conditionally register direct 9-dust recipes based on config |
| [settingtypes.txt](settingtypes.txt) | Create | Add `enable_direct_dust_crafting` config toggle |
| [mod.conf](mod.conf) | Modify | Add version (e.g., `1.0.0`) |
| `textures/dust_bottle_diamond.png` | Create | Bottled diamond dust texture |
| `textures/dust_bottle_gold.png` | Create | Bottled gold dust texture |
| `textures/dust_bottle_copper.png` | Create | Bottled copper dust texture |
| `textures/dust_bottle_iron.png` | Create | Bottled iron dust texture |
| `textures/dust_bottle_coal.png` | Create | Bottled coal dust texture |
| `textures/dust_bottle_obsidian.png` | Create | Bottled obsidian dust texture |
| `textures/dust_bottle_silver.png` | Create | Bottled silver dust texture (moreores) |
| `textures/dust_bottle_tin.png` | Create | Bottled tin dust texture (moreores) |
| `textures/dust_bottle_mithril.png` | Create | Bottled mithril dust texture (moreores) |
| [USAGE.md](USAGE.md) | Modify | Add "Bottled Dust" section as primary path; note direct crafting as legacy/optional feature |
| [DEVELOPMENT.md](DEVELOPMENT.md) | Modify | Add "Bottled Dust Registration" section; document config toggle behavior |
| [README.md](README.md) | Modify | Update feature overview to reflect bottled dust as primary path |

---

## Implementation Steps

### Phase 1: Code Implementation (dusts.lua)

**Step 1.1:** Add `register_bottled_dust()` helper function

After the existing `register_placeable_dust()` function (around line 24), insert:

```lua
local function register_bottled_dust(name, description, dust_name, output_item)
    -- Register bottled dust node
    minetest.register_node("ore_dust:bottled_"..name.."_dust", {
        description = description.." Dust Bottle",
        drawtype = "plantlike",
        visual_scale = 0.6,
        tiles = {"dust_bottle_"..name..".png"},
        inventory_image = "dust_bottle_"..name..".png",
        wield_image = "dust_bottle_"..name..".png",
        paramtype = "light",
        sunlight_propagates = true,
        walkable = false,
        buildable_to = true,
        floodable = true,
        groups = {
            mineral_dust = 1,
            attached_node = 1,
            snappy = 3,
            oddly_breakable_by_hand = 3,
            floodable = 1,
        },
    })
    
    -- Crafting recipe: 8 dusts + glass bottle → bottled dust
    minetest.register_craft({
        output = "ore_dust:bottled_"..name.."_dust",
        recipe = {
            {"", "ore_dust:"..dust_name.."_dust", ""},
            {"ore_dust:"..dust_name.."_dust", "default:glass_bottle", "ore_dust:"..dust_name.."_dust"},
            {"ore_dust:"..dust_name.."_dust", "ore_dust:"..dust_name.."_dust", "ore_dust:"..dust_name.."_dust"},
        },
    })
    
    -- Furnace recipe: bottled dust → ore bar
    minetest.register_craft({
        type = "cooking",
        output = output_item,
        recipe = "ore_dust:bottled_"..name.."_dust",
        cooktime = 10,
    })
end
```

**Step 1.2:** Register bottled dusts for core types

After the existing 9-dust → ingot recipes (around line 80), add:

```lua
-- Register bottled dusts (core types)
register_bottled_dust("diamond", "Diamond", "diamond", "default:diamond")
register_bottled_dust("gold", "Gold", "gold", "default:gold_ingot")
register_bottled_dust("copper", "Copper", "copper", "default:copper_ingot")
register_bottled_dust("iron", "Iron", "iron", "default:steel_ingot")
register_bottled_dust("coal", "Coal", "coal", "default:coal_lump")
register_bottled_dust("obsidian", "Obsidian", "obsidian", "default:obsidian")
```

**Step 1.3:** Register bottled dusts for optional moreores types

Inside the existing `if minetest.get_modpath("moreores")` block (after line 105), add:

```lua
    -- Register bottled dusts (moreores types)
    register_bottled_dust("silver", "Silver", "silver", "moreores:silver_ingot")
    register_bottled_dust("tin", "Tin", "tin", "moreores:tin_ingot")
    register_bottled_dust("mithril", "Mithril", "mithril", "moreores:mithril_ingot")
```

**Step 1.4:** Conditionally register direct dust-to-ingot recipes

After the bottled dust registrations, wrap all existing 9-dust → ingot recipes with a config check. Replace the current recipe registrations with:

```lua
-- Register direct dust-to-ingot recipes (disabled by default, can be enabled via config)
local enable_direct = minetest.settings:get_bool("ore_dust.enable_direct_dust_crafting", false)

if enable_direct then
    -- Original 9-dust → ingot recipes
    minetest.register_craft({
        output = "default:diamond",
        recipe = {
            {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
            {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
            {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
        },
    })
    
    -- ... (repeat for gold, copper, iron, coal, obsidian and optional moreores)
end
```

This ensures the old recipes are only available when the config is explicitly enabled.

**Step 1.5:** Update mod.conf

Add version to [mod.conf](mod.conf):

```
version = 1.0.0
```

**Step 1.6:** Create settingtypes.txt

Create a new file [settingtypes.txt](settingtypes.txt) with:

```
# Ore Dust configuration

ore_dust.enable_direct_dust_crafting (Enable Direct Dust Crafting) bool false
```

This exposes the setting in Minetest's settings menu, allowing servers/worlds to toggle between bottled-only (default) and mixed crafting paths.

### Phase 2: Texture Creation

**Step 2.1:** Create 9 texture files

Create PNG images (16×16 or matching existing dust textures) in `textures/`:
- `dust_bottle_diamond.png` — glass bottle with blue diamond dust
- `dust_bottle_gold.png` — glass bottle with gold dust
- `dust_bottle_copper.png` — glass bottle with copper dust
- `dust_bottle_iron.png` — glass bottle with iron dust
- `dust_bottle_coal.png` — glass bottle with coal dust
- `dust_bottle_obsidian.png` — glass bottle with obsidian (dark purple) dust
- `dust_bottle_silver.png` — glass bottle with silver dust
- `dust_bottle_tin.png` — glass bottle with tin dust
- `dust_bottle_mithril.png` — glass bottle with mithril dust

Recommendation: Base on existing glass bottle texture with colored dust overlay or fill, matching the aesthetic of existing dust textures.

### Phase 3: Documentation Updates

**Step 3.1:** Update [USAGE.md](USAGE.md)

Add a new section after "Crafting dusts" section:

```markdown
## Bottled Dust

Dusts can be packaged into glass bottles for compact storage and furnace smelting.

### Crafting Bottled Dust

**8× [Dust] + Glass Bottle → Bottled [Dust]**

Example crafting grid:
```
      [dust] [dust] [dust]
      [dust] [bottle] [dust]
      [dust] [dust] [dust]
```

Available for all dust types:
- 8× Diamond Dust + Glass Bottle → Bottled Diamond Dust
- 8× Gold Dust + Glass Bottle → Bottled Gold Dust
- 8× Copper Dust + Glass Bottle → Bottled Copper Dust
- 8× Iron Dust + Glass Bottle → Bottled Iron Dust
- 8× Coal Dust + Glass Bottle → Bottled Coal Dust
- 8× Obsidian Dust + Glass Bottle → Bottled Obsidian Dust
- 8× Silver Dust + Glass Bottle → Bottled Silver Dust *(moreores only)*
- 8× Tin Dust + Glass Bottle → Bottled Tin Dust *(moreores only)*
- 8× Mithril Dust + Glass Bottle → Bottled Mithril Dust *(moreores only)*

### Smelting Bottled Dust

Bottled dust can be smelted in a furnace to produce ore bars:

**Bottled [Dust] + Fuel → [Ore Bar]**

Examples:
- Bottled Gold Dust + Coal → Gold Ingot
- Bottled Iron Dust + Coal → Steel Ingot
- Bottled Diamond Dust + Coal → Diamond

Use bottled dust as an alternative smelting input when you have excess dusts but need ores/ingots without crafting.
```

**Step 3.2:** Update [DEVELOPMENT.md](DEVELOPMENT.md)

Add a new section after "Dust list and textures":

```markdown
## Bottled Dust Registration

Bottled dusts are registered via the `register_bottled_dust()` helper:

```lua
register_bottled_dust(name, description, dust_name, output_item)
```

**Parameters:**
- `name` — Short identifier (e.g., `"gold"`)
- `description` — Display name (e.g., `"Gold"`)
- `dust_name` — Dust item base name without "ore_dust:" prefix (e.g., `"gold"`)
- `output_item` — Furnace output item (e.g., `"default:gold_ingot"`)

**What it does:**
1. Registers a bottled dust node (placeable, `mineral_dust` group)
2. Registers crafting recipe: 8 dusts + glass bottle → bottled dust
3. Registers furnace recipe: bottled dust → ore bar

**Example:**

```lua
register_bottled_dust("gold", "Gold", "gold", "default:gold_ingot")
```

Creates:
- Node: `ore_dust:bottled_gold_dust` with texture `dust_bottle_gold.png`
- Craft: 8× gold dust + 1× glass bottle → 1× bottled gold dust
- Cook: 1× bottled gold dust → 1× gold ingot (10-second furnace cook time)

**Note:** The furnace recipe outputs the ore bar only. The glass bottle is consumed. This is a limitation of Minetest's standard furnace API (single-output cooking recipes). Future versions may support multi-output smelting if a custom furnace becomes available.
```

**Step 3.3:** Update [README.md](README.md)

Update the "Dusts serve three primary purposes" section to emphasize bottled dust as the primary conversion path:

```markdown
Dusts serve three primary purposes: **bottled dust crafting** (8 dusts + bottle → ore bar via smelting), decoration (small placeable dust piles), and optional bonus drops from crucible-type smelters like the Lava Crucible.

**Configuration note:** By default, direct 9-dust → ingot crafting is disabled. Servers can enable it via the `ore_dust.enable_direct_dust_crafting` setting if backward compatibility is needed.
```

**Step 3.4:** Document Configuration in DEVELOPMENT.md

Add a "Configuration" section to [DEVELOPMENT.md](DEVELOPMENT.md):

```markdown
## Configuration

**Setting:** `ore_dust.enable_direct_dust_crafting`
- **Type:** Boolean
- **Default:** `false`
- **Description:** When `false` (default), only bottled dust crafting is available (8 dusts + bottle → ore bar). When `true`, the original 9-dust → ingot recipes are also enabled for backward compatibility.

To enable legacy crafting, add this to a server's `minetest.conf`:
```
ore_dust.enable_direct_dust_crafting = true
```

---

## Validation & Testing

### Unit Tests (if Busted available)

Create or update test file (if applicable) to verify:

1. **Bottled dust node registration**
   - Verify each bottled dust node exists
   - Verify `mineral_dust` group membership
   - Verify texture filenames are correct

2. **Crafting recipe existence**
   - Verify 8-dust + bottle → bottled dust recipe is registered for all types

3. **Furnace recipe existence**
   - Verify bottled dust → ore bar recipe is registered for all types
   - Verify cook time is 10 seconds

### Smoke Test Checklist

**Prerequisites:** Minetest running with ore_dust mod loaded, test world with creative inventory.

#### Positive Tests

1. **Diamond bottled dust**
   - [ ] Craft: Place 8× diamond dust + 1× glass bottle on crafting grid
   - [ ] Expected: Bottled Diamond Dust produced
   - [ ] Furnace: Place bottled diamond dust + fuel in furnace
   - [ ] Expected: Diamond appears in output after 10 seconds

2. **Gold bottled dust**
   - [ ] Craft: Place 8× gold dust + 1× glass bottle
   - [ ] Expected: Bottled Gold Dust produced
   - [ ] Furnace: Smelt with fuel
   - [ ] Expected: Gold Ingot in output

3. **Iron bottled dust**
   - [ ] Craft: Place 8× iron dust + 1× glass bottle
   - [ ] Expected: Bottled Iron Dust produced
   - [ ] Furnace: Smelt with fuel
   - [ ] Expected: Steel Ingot in output

4. **Copper, Coal, Obsidian** (repeat above for each)

5. **Optional moreores (if installed)**
   - [ ] Repeat for Silver, Tin, Mithril bottled dusts

#### Negative Tests

1. **Insufficient dusts**
   - [ ] Place 7× gold dust + 1× glass bottle on grid
   - [ ] Expected: No craft output

2. **Mixed dust types**
   - [ ] Place 4× gold dust + 4× copper dust + 1× glass bottle
   - [ ] Expected: No craft output

3. **No bottle**
   - [ ] Place 8× gold dust (no bottle)
   - [ ] Expected: No craft output

#### Regression Tests

1. **Original 9-dust → ingot recipe still works**
   - [ ] Craft: Place 9× gold dust on grid
   - [ ] Expected: Gold Ingot produced (no change from before)

2. **Startup log is clean**
   - [ ] Run smoke test
   - [ ] Expected: No errors, no warnings related to ore_dust

---

## Acceptance Criteria

- [ ] All 9 bottled dust nodes registered (6 core + 3 optional moreores)
- [ ] All 9 crafting recipes registered (8 dust + bottle → bottled dust)
- [ ] All 9 furnace recipes registered (bottled dust → ore bar)
- [ ] All 9 texture files created (`dust_bottle_*.png`)
- [ ] USAGE.md updated with "Bottled Dust" section and examples
- [ ] DEVELOPMENT.md updated with "Bottled Dust Registration" section
- [ ] All positive smoke tests passing
- [ ] All negative smoke tests passing
- [ ] Regression tests passing (original 9-dust → ingot recipes work)
- [ ] Mod startup logs show no errors
- [ ] No unintended side effects to existing functionality

---

## Risks & Follow-up

### Known Limitations

1. **Empty bottle not returned:** Furnace smelting consumes the glass bottle with the bottled dust. This is a limitation of Minetest's standard furnace API, which doesn't support multi-output cooking recipes. Future enhancement: if a custom furnace mod with multi-output support becomes available, this can be improved.

2. **Texture creation effort:** 9 textures must be created manually. Recommend using a consistent glass bottle base with colored dust fills to match existing dust aesthetic.

### Potential Follow-ups

1. **Custom furnace integration:** If a mod with multi-output furnace support is added, enhance furnace recipe to return both ore bar + empty bottle.
2. **Bottled dust in loot:** If lava_crucible or similar mods are enhanced to include bottled dusts in bonus drops, update ore_dust dependency list.
3. **Stack size optimization:** Consider whether bottled dusts should have different stack sizes (currently 64, same as ingots).

---

## Execution Notes

- Coordinate texture creation early; this is the main blocker for completion.
- Test all 9 dust types in smoke tests to catch registration or recipe typos.
- Verify moreores-dependent registrations only execute when moreores is installed (existing pattern in dusts.lua).
- After implementation, run full test suite and smoke tests before merging.

---

## Sign-Off

Ready for implementation when textures are available.
