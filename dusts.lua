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

-- Register placeable dust nodes
register_placeable_dust("ore_dust:diamond_dust", "Diamond Dust", "diamond_dust.png")
register_placeable_dust("ore_dust:gold_dust", "Gold Dust", "gold_dust.png")
register_placeable_dust("ore_dust:copper_dust", "Copper Dust", "copper_dust.png")
register_placeable_dust("ore_dust:iron_dust", "Iron Dust", "iron_dust.png")
register_placeable_dust("ore_dust:coal_dust", "Coal Dust", "coal_dust.png")
register_placeable_dust("ore_dust:obsidian_dust", "Obsidian Dust", "coal_dust.png^[colorize:#4a1d63:95")

-- Register direct dust-to-ingot recipes (enabled by default, can be disabled via config)
local enable_direct = minetest.settings:get_bool("ore_dust.enable_direct_dust_crafting", true)

if enable_direct then
    minetest.register_craft({
        output = "default:diamond",
        recipe = {
            {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
            {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
            {"ore_dust:diamond_dust", "ore_dust:diamond_dust", "ore_dust:diamond_dust"},
        },
    })

    minetest.register_craft({
        output = "default:gold_ingot",
        recipe = {
            {"ore_dust:gold_dust", "ore_dust:gold_dust", "ore_dust:gold_dust"},
            {"ore_dust:gold_dust", "ore_dust:gold_dust", "ore_dust:gold_dust"},
            {"ore_dust:gold_dust", "ore_dust:gold_dust", "ore_dust:gold_dust"},
        },
    })

    minetest.register_craft({
        output = "default:copper_ingot",
        recipe = {
            {"ore_dust:copper_dust", "ore_dust:copper_dust", "ore_dust:copper_dust"},
            {"ore_dust:copper_dust", "ore_dust:copper_dust", "ore_dust:copper_dust"},
            {"ore_dust:copper_dust", "ore_dust:copper_dust", "ore_dust:copper_dust"},
        },
    })

    minetest.register_craft({
        output = "default:steel_ingot",
        recipe = {
            {"ore_dust:iron_dust", "ore_dust:iron_dust", "ore_dust:iron_dust"},
            {"ore_dust:iron_dust", "ore_dust:iron_dust", "ore_dust:iron_dust"},
            {"ore_dust:iron_dust", "ore_dust:iron_dust", "ore_dust:iron_dust"},
        },
    })

    minetest.register_craft({
        output = "default:coal_lump",
        recipe = {
            {"ore_dust:coal_dust", "ore_dust:coal_dust", "ore_dust:coal_dust"},
            {"ore_dust:coal_dust", "ore_dust:coal_dust", "ore_dust:coal_dust"},
            {"ore_dust:coal_dust", "ore_dust:coal_dust", "ore_dust:coal_dust"},
        },
    })
end

-- Optional moreores dusts
if minetest.get_modpath("moreores") then
    register_placeable_dust("ore_dust:silver_dust", "Silver Dust", "silver_dust.png")
    register_placeable_dust("ore_dust:tin_dust", "Tin Dust", "tin_dust.png")
    register_placeable_dust("ore_dust:mithril_dust", "Mithril Dust", "mithril_dust.png")

    if enable_direct then
        minetest.register_craft({
            output = "moreores:silver_ingot",
            recipe = {
                {"ore_dust:silver_dust", "ore_dust:silver_dust", "ore_dust:silver_dust"},
                {"ore_dust:silver_dust", "ore_dust:silver_dust", "ore_dust:silver_dust"},
                {"ore_dust:silver_dust", "ore_dust:silver_dust", "ore_dust:silver_dust"},
            },
        })

        minetest.register_craft({
            output = "moreores:tin_ingot",
            recipe = {
                {"ore_dust:tin_dust", "ore_dust:tin_dust", "ore_dust:tin_dust"},
                {"ore_dust:tin_dust", "ore_dust:tin_dust", "ore_dust:tin_dust"},
                {"ore_dust:tin_dust", "ore_dust:tin_dust", "ore_dust:tin_dust"},
            },
        })

        minetest.register_craft({
            output = "moreores:mithril_ingot",
            recipe = {
                {"ore_dust:mithril_dust", "ore_dust:mithril_dust", "ore_dust:mithril_dust"},
                {"ore_dust:mithril_dust", "ore_dust:mithril_dust", "ore_dust:mithril_dust"},
                {"ore_dust:mithril_dust", "ore_dust:mithril_dust", "ore_dust:mithril_dust"},
            },
        })
    end
end
