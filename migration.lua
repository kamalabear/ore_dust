-- migration.lua
-- One-time migration of bottled dust items and nodes to regular dusts.
-- The LBMs target legacy node names stored in the world (no node registration
-- needed — LBMs work on unknown nodes per the engine API).
-- This file can be removed in a future version once all worlds have been migrated.

local bottled_types = {
    diamond = "ore_dust:diamond_dust",
    gold = "ore_dust:gold_dust",
    copper = "ore_dust:copper_dust",
    iron = "ore_dust:iron_dust",
    coal = "ore_dust:coal_dust",
    obsidian = "ore_dust:obsidian_dust",
}

local moreores_bottled_types = {
    silver = "ore_dust:silver_dust",
    tin = "ore_dust:tin_dust",
    mithril = "ore_dust:mithril_dust",
}

-- Merge the type tables for full coverage
if minetest.get_modpath("moreores") then
    for k, v in pairs(moreores_bottled_types) do
        bottled_types[k] = v
    end
end

-- Build reverse lookup: bottled node → regular dust
local bottle_node_to_dust = {}
for short_name, dust_name in pairs(bottled_types) do
    bottle_node_to_dust["ore_dust:bottled_" .. short_name .. "_dust"] = dust_name
end

-- Register LBM to convert placed bottled dust nodes to 8 regular dusts
for node_name, dust_name in pairs(bottle_node_to_dust) do
    local safe_name = node_name:gsub(":", "_")
    minetest.register_lbm({
        name = "ore_dust:migrate_" .. safe_name,
        nodenames = {node_name},
        run_at_every_load = false,
        action = function(pos)
            minetest.remove_node(pos)
            minetest.add_item(pos, dust_name .. " 8")
        end,
    })
end

-- Scan inventories for bottled dust items after world loads
minetest.after(0, function()
    local converted = 0

    -- Build reverse item lookup (same as node lookup, items share the name)
    local bottle_item_to_dust = bottle_node_to_dust

    -- Scan all player inventories
    for _, player in ipairs(minetest.get_connected_players()) do
        local inv = player:get_inventory()
        for _, list_name in ipairs(inv:get_lists()) do
            local size = inv:get_size(list_name)
            for i = 1, size do
                local stack = inv:get_stack(list_name, i)
                if not stack:is_empty() then
                    local dust_item = bottle_item_to_dust[stack:get_name()]
                    if dust_item then
                        local count = stack:get_count()
                        inv:set_stack(list_name, i, ItemStack(dust_item .. " " .. (count * 8)))
                        converted = converted + count
                    end
                end
            end
        end
    end

    -- Scan all loaded node inventories (chests, furnaces, etc.)
    local function scan_node_inventory(pos)
        local meta = minetest.get_meta(pos)
        if not meta then return end
        local inv = meta:get_inventory()
        if not inv then return end
        for _, list_name in ipairs(inv:get_lists()) do
            local size = inv:get_size(list_name)
            for i = 1, size do
                local stack = inv:get_stack(list_name, i)
                if not stack:is_empty() then
                    local dust_item = bottle_item_to_dust[stack:get_name()]
                    if dust_item then
                        local count = stack:get_count()
                        inv:set_stack(list_name, i, ItemStack(dust_item .. " " .. (count * 8)))
                        converted = converted + count
                    end
                end
            end
        end
    end

    -- Iterate all loaded nodes
    for _, player in ipairs(minetest.get_connected_players()) do
        local pos = player:get_pos()
        if pos then
            local radius = 64
            local minp = vector.subtract(pos, radius)
            local maxp = vector.add(pos, radius)
            local positions = minetest.find_nodes_in_area(minp, maxp, "group:attached_node")
            for _, p in ipairs(positions) do
                local node = minetest.get_node(p)
                if bottle_node_to_dust[node.name] then
                    scan_node_inventory(p)
                end
            end
        end
    end

    print("[Ore Dust] Migration complete. Converted " .. converted .. " bottled dust items in inventories.")
end)
