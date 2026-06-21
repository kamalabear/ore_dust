# Ore Dust — Developer's Guide

## File structure

| File | Purpose |
|---|---|---|
| `init.lua` | Entry point — loads `dusts.lua` and `migration.lua` |
| `dusts.lua` | All dust item definitions and crafting recipes |
| `migration.lua` | One-time migration of legacy bottled dust items (can be removed after all worlds upgraded) |
| `mod.conf` | Mod name, display name, description, `depends`, `optional_depends` |
| `textures/` | All dust textures (13 variants) |
| `LICENSE` | MIT license |

---

## Dust node registration

All dusts are registered as **placeable nodes** in `dusts.lua` via a helper:

```lua
local function register_placeable_dust(name, description, image)
    minetest.register_node(name, {
        description = description,
        drawtype = "plantlike",
        visual_scale = 0.4,
        tiles = {image},
        inventory_image = image,
        wield_image = image,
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
end
```

### Properties

- **Type:** Placeable node (`drawtype = "plantlike"`)
- **Group:** All dusts have `mineral_dust = 1`
- **Placement:** Decorative dust pile; non-walkable and buildable-to
- **Texture:** Stored in `textures/` as `<name>_dust.png`

---

## Dust list and textures

### Core dusts (unconditional registration)

| Dust name | Registered as | Texture | Source |
|-----------|---|---------|--------|
| Diamond | `ore_dust:diamond_dust` | `diamond_dust.png` | Included |
| Gold | `ore_dust:gold_dust` | `gold_dust.png` | Included |
| Copper | `ore_dust:copper_dust` | `copper_dust.png` | Included |
| Iron | `ore_dust:iron_dust` | `iron_dust.png` | Included |
| Coal | `ore_dust:coal_dust` | `coal_dust.png` | Included |
| Obsidian | `ore_dust:obsidian_dust` | `coal_dust.png` (colorized) | Colorized at load time |

### Optional dusts (if moreores installed)

| Dust name | Registered as | Texture | Requires |
|-----------|---|---------|----------|
| Silver | `ore_dust:silver_dust` | `silver_dust.png` | `moreores` mod |
| Tin | `ore_dust:tin_dust` | `tin_dust.png` | `moreores` mod |
| Mithril | `ore_dust:mithril_dust` | `mithril_dust.png` | `moreores` mod |

---

## Direct Dust-to-Ingot Crafting

### Configuration

Direct 9-dust → ingot crafting is **enabled by default**. Disable it with:

**Setting:** `ore_dust.enable_direct_dust_crafting`
- **Type:** Boolean
- **Default:** `true`

To disable, add to `minetest.conf`:

```
ore_dust.enable_direct_dust_crafting = false
```

### Implementation

In `dusts.lua`:

```lua
local enable_direct = minetest.settings:get_bool("ore_dust.enable_direct_dust_crafting", true)

if enable_direct then
    -- Register 9-dust → ingot recipes
end
```

All direct crafting recipes are wrapped in this config check, allowing servers/worlds to disable them if desired.

---

## Crafting recipes

### Direct Dust-to-Ingot Recipes (Default, Enabled)

Each dust has a **3x3 recipe** converting 9 dusts back to 1 ingot/gem:

```lua
minetest.register_craft({
    output = "<ingot_name>",
    recipe = {
        {"ore_dust:<dust_name>", "ore_dust:<dust_name>", "ore_dust:<dust_name>"},
        {"ore_dust:<dust_name>", "ore_dust:<dust_name>", "ore_dust:<dust_name>"},
        {"ore_dust:<dust_name>", "ore_dust:<dust_name>", "ore_dust:<dust_name>"},
    },
})
```

**Examples:**

```lua
minetest.register_craft({
    output = "default:diamond",
    recipe = {
        {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
        {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
        {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
    },
})
```

---

## Extending ore_dust

### Adding custom dusts

To add a new dust to your mod, register a placeable node with the `mineral_dust` group:

```lua
minetest.register_node("mymod:custom_dust", {
    description = "Custom Dust",
    drawtype = "plantlike",
    visual_scale = 0.4,
    tiles = {"custom_dust.png"},
    inventory_image = "custom_dust.png",
    wield_image = "custom_dust.png",
    paramtype = "light",
    sunlight_propagates = true,
    walkable = false,
    buildable_to = true,
    floodable = true,
    groups = { mineral_dust = 1 },
})
```

Then add a craft recipe to convert 9× dusts back to the original:

```lua
minetest.register_craft({
    output = "mymod:custom_ingot",
    recipe = {
        {"mymod:custom_dust", "mymod:custom_dust", "mymod:custom_dust"},
        {"mymod:custom_dust", "mymod:custom_dust", "mymod:custom_dust"},
        {"mymod:custom_dust", "mymod:custom_dust", "mymod:custom_dust"},
    },
})
```

Crucible and other smelters will automatically include custom dusts in their loot pools if they scan for the `mineral_dust` group.

### Integrating with crucibles

If your mod defines a crucible-like smelter, you can incorporate ore_dust dust bonuses by:

1. Depending on `ore_dust` in `mod.conf`
2. At bonus-roll time, selecting a random registered dust from all items:
   ```lua
   local dust_options = {}
   for item, def in pairs(minetest.registered_items) do
       if minetest.get_item_group(item, "mineral_dust") > 0 then
           table.insert(dust_options, item)
       end
   end
   -- Now randomly pick from dust_options on your bonus roll
   ```

---

## Compatibility notes

- **Obsidian Dust:** Uses a colorized version of the coal dust texture (dark gray instead of black). The colorization happens at mod load via Minetest's item definition system.
- **Moreores support:** Optional dusts (silver, tin, mithril) are registered only if moreores is detected as active.

## License

See [LICENSE](LICENSE).


## Future enhancements
- **Add grinding:** Add dust generation through grinding (and other means?)
- **De-dup technic:** The technic system also introduces ore dusts; when technic is loaded, we should not define the same ore dusts they already have defined.