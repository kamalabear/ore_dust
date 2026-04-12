# Ore Dust — Developer's Guide

## File structure

| File | Purpose |
|---|---|
| `init.lua` | Entry point — loads `dusts.lua` |
| `dusts.lua` | All dust item definitions and crafting recipes |
| `mod.conf` | Mod name, display name, description, `depends`, `optional_depends` |
| `textures/` | All dust textures (13 variants) |
| `LICENSE` | MIT license |

---

## Dust item registration

All dusts are registered as **craftitems** in `dusts.lua`. Each entry is a table defining:

```lua
minetest.register_craftitem("ore_dust:<name>_dust", {
    description = "<Name> Dust",
    inventory_image = "<name>_dust.png",
    groups = { mineral_dust = 1 },
    stack_max = 64,
})
```

### Properties

- **Type:** Craftitem (not a node or tool)
- **Group:** All dusts have `mineral_dust = 1`
- **Stack:** 64 items per stack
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
| Silver | `ore_dust:silver_dust` | `silver_dust.png` | Included |
| Indium | `ore_dust:indium_dust` | `indium_dust.png` | Included |

### Optional dusts (if moreores installed)

| Dust name | Registered as | Texture | Requires |
|-----------|---|---------|----------|
| Tin | `ore_dust:tin_dust` | `tin_dust.png` | `moreores` mod |
| Mithril | `ore_dust:mithril_dust` | `mithril_dust.png` | `moreores` mod |

---

## Crafting recipes

### Dust-to-ingot conversion

Each dust has a **shapeless recipe** converting 9 dusts back to 1 ingot/gem:

```lua
minetest.register_craft({
    type = "shapeless",
    output = "<ingot_name>",
    recipe = {
        "ore_dust:<dust_name>",
        "ore_dust:<dust_name>",
        -- ... (9 total)
    },
})
```

**Examples:**

```lua
minetest.register_craft({
    type = "shapeless",
    output = "default:diamond",
    recipe = {
        "ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust",
        "ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust",
        "ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust",
    },
})
```

---

## Extending ore_dust

### Adding custom dusts

To add a new dust to your mod, simply register a craftitem with the `mineral_dust` group:

```lua
minetest.register_craftitem("mymod:custom_dust", {
    description = "Custom Dust",
    inventory_image = "custom_dust.png",
    groups = { mineral_dust = 1 },
    stack_max = 64,
})
```

Then add a craft recipe to convert 9× dusts back to the original:

```lua
minetest.register_craft({
    type = "shapeless",
    output = "mymod:custom_ingot",
    recipe = {
        "mymod:custom_dust", "mymod:custom_dust", "mymod:custom_dust",
        "mymod:custom_dust", "mymod:custom_dust", "mymod:custom_dust",
        "mymod:custom_dust", "mymod:custom_dust", "mymod:custom_dust",
    },
})
```

Crucible and other smelters will automatically include custom dusts in their loot pools if they scan for the `mineral_dust` group.

### Integrating with crucibles

If your mod defines a crucible-like smelter, you can incorporate ore_dust dust bonuses by:

1. Depending on `ore_dust` in `mod.conf`
2. At bonus-roll time, selecting a random registered dust:
   ```lua
   local dust_options = {}
   for item, def in pairs(minetest.registered_craftitems) do
       if minetest.get_item_group(item, "mineral_dust") > 0 then
           table.insert(dust_options, item)
       end
   end
   -- Now randomly pick from dust_options on your bonus roll
   ```

---

## Compatibility notes

- **Obsidian Dust:** Uses a colorized version of the coal dust texture (dark gray instead of black). The colorization happens at mod load via Minetest's item definition system.
- **Moreores support:** All moreores dusts (tin, mithril, silver, indium) are registered only if moreores is detected as active.
- **Indium:** Pre-5.6 versions of moreores may not have indium; ore_dust attempts registration regardless for forward compatibility.

## License

See [LICENSE](LICENSE).
