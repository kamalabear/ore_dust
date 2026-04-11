-- Register dust items
minetest.register_craftitem("mineral_dust:diamond_dust", {
    description = "Diamond Dust",
    inventory_image = "diamond_dust.png",
    groups = {mineral_dust=1},
})

minetest.register_craftitem("mineral_dust:gold_dust", {
    description = "Gold Dust",
    inventory_image = "gold_dust.png",
    groups = {mineral_dust=1},
})

minetest.register_craftitem("mineral_dust:copper_dust", {
    description = "Copper Dust",
    inventory_image = "copper_dust.png",
    groups = {mineral_dust=1},
})

minetest.register_craftitem("mineral_dust:iron_dust", {
    description = "Iron Dust",
    inventory_image = "iron_dust.png",
    groups = {mineral_dust=1},
})

minetest.register_craftitem("mineral_dust:coal_dust", {
    description = "Coal Dust",
    inventory_image = "coal_dust.png",
    groups = {mineral_dust=1},
})

-- Register crafting recipes to convert dust back to items
minetest.register_craft({
    output = "default:diamond",
    recipe = {
        {"mineral_dust:diamond_dust", "mineral_dust:diamond_dust", "mineral_dust:diamond_dust"},
        {"mineral_dust:diamond_dust", "mineral_dust:diamond_dust", "mineral_dust:diamond_dust"},
        {"mineral_dust:diamond_dust", "mineral_dust:diamond_dust", "mineral_dust:diamond_dust"},
    },
})

minetest.register_craft({
    output = "default:gold_ingot",
    recipe = {
        {"mineral_dust:gold_dust", "mineral_dust:gold_dust", "mineral_dust:gold_dust"},
        {"mineral_dust:gold_dust", "mineral_dust:gold_dust", "mineral_dust:gold_dust"},
        {"mineral_dust:gold_dust", "mineral_dust:gold_dust", "mineral_dust:gold_dust"},
    },
})

minetest.register_craft({
    output = "default:copper_ingot",
    recipe = {
        {"mineral_dust:copper_dust", "mineral_dust:copper_dust", "mineral_dust:copper_dust"},
        {"mineral_dust:copper_dust", "mineral_dust:copper_dust", "mineral_dust:copper_dust"},
        {"mineral_dust:copper_dust", "mineral_dust:copper_dust", "mineral_dust:copper_dust"},
    },
})

minetest.register_craft({
    output = "default:steel_ingot",
    recipe = {
        {"mineral_dust:iron_dust", "mineral_dust:iron_dust", "mineral_dust:iron_dust"},
        {"mineral_dust:iron_dust", "mineral_dust:iron_dust", "mineral_dust:iron_dust"},
        {"mineral_dust:iron_dust", "mineral_dust:iron_dust", "mineral_dust:iron_dust"},
    },
})

minetest.register_craft({
    output = "default:coal_lump",
    recipe = {
        {"mineral_dust:coal_dust", "mineral_dust:coal_dust", "mineral_dust:coal_dust"},
        {"mineral_dust:coal_dust", "mineral_dust:coal_dust", "mineral_dust:coal_dust"},
        {"mineral_dust:coal_dust", "mineral_dust:coal_dust", "mineral_dust:coal_dust"},
    },
})

-- Add silver dust definition after other dust items
minetest.register_craftitem("mineral_dust:silver_dust", {
    description = "Silver Dust",
    inventory_image = "silver_dust.png",
    groups = {mineral_dust=1},
})

-- Add silver crafting recipe after other dust recipes
minetest.register_craft({
    output = "default:silver_ingot",
    recipe = {
        {"mineral_dust:silver_dust", "mineral_dust:silver_dust", "mineral_dust:silver_dust"},
        {"mineral_dust:silver_dust", "mineral_dust:silver_dust", "mineral_dust:silver_dust"},
        {"mineral_dust:silver_dust", "mineral_dust:silver_dust", "mineral_dust:silver_dust"},
    },
})

-- Optional moreores dusts
if minetest.get_modpath("moreores") then
    minetest.register_craftitem("mineral_dust:tin_dust", {
        description = "Tin Dust",
        inventory_image = "tin_dust.png",
        groups = {mineral_dust=1},
    })
    minetest.register_craft({
        output = "moreores:tin_ingot",
        recipe = {
            {"mineral_dust:tin_dust", "mineral_dust:tin_dust", "mineral_dust:tin_dust"},
            {"mineral_dust:tin_dust", "mineral_dust:tin_dust", "mineral_dust:tin_dust"},
            {"mineral_dust:tin_dust", "mineral_dust:tin_dust", "mineral_dust:tin_dust"},
        },
    })

    minetest.register_craftitem("mineral_dust:mithril_dust", {
        description = "Mithril Dust",
        inventory_image = "mithril_dust.png",
        groups = {mineral_dust=1},
    })
    minetest.register_craft({
        output = "moreores:mithril_ingot",
        recipe = {
            {"mineral_dust:mithril_dust", "mineral_dust:mithril_dust", "mineral_dust:mithril_dust"},
            {"mineral_dust:mithril_dust", "mineral_dust:mithril_dust", "mineral_dust:mithril_dust"},
            {"mineral_dust:mithril_dust", "mineral_dust:mithril_dust", "mineral_dust:mithril_dust"},
        },
    })
end
