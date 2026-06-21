local modpath = minetest.get_modpath("ore_dust")

print("[Ore Dust] Loading...")

local ok, err = pcall(dofile, modpath.."/dusts.lua")
if not ok then
    error("[Ore Dust] Failed to load dusts.lua: " .. tostring(err))
end

ok, err = pcall(dofile, modpath.."/migration.lua")
if not ok then
    error("[Ore Dust] Failed to load migration.lua: " .. tostring(err))
end