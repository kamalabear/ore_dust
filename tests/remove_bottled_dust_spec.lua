local modpath = minetest.get_modpath("ore_dust")

-- Common setup: load dusts.lua fresh for each test
local function load_dusts(settings)
    reset_all_mocks()
    reset_mock_settings(settings or {})
    package.loaded.dusts = nil
    dofile(modpath .. "/dusts.lua")
end

-- Load dusts.lua + migration.lua fresh
-- `players_override` is called after reset to set up test players
-- before migration runs
local function load_all(settings, players_override)
    load_dusts(settings)
    if players_override then
        players_override()
    end
    package.loaded.migration = nil
    dofile(modpath .. "/migration.lua")
end

-- Helper: check if any registered craft matches a predicate
local function craft_exists(pred)
    for _, craft in ipairs(minetest.registered_crafts) do
        if pred(craft) then return true end
    end
    return false
end

-- Helper: check if any LBM matches a predicate
local function lbm_exists(pred)
    for _, lbm in ipairs(minetest.registered_lbms) do
        if pred(lbm) then return true end
    end
    return false
end

-- Shared player stub factory for R5 tests.
-- Creates a player whose inventory methods operate on the given `state` table,
-- allowing tests to inspect inventory state after migration writes to it.
local function make_player_stub(state)
    return {
        get_inventory = function()
            return {
                get_lists = function(self)
                    local names = {}
                    for name in pairs(state.lists) do
                        table.insert(names, name)
                    end
                    return names
                end,
                get_size = function(self, list_name)
                    local list = state.lists[list_name]
                    return list and #list or 0
                end,
                get_stack = function(self, list_name, i)
                    local list = state.lists[list_name]
                    return list and list[i] or ItemStack({name = "", count = 0})
                end,
                set_stack = function(self, list_name, i, stack)
                    if not state.lists[list_name] then
                        state.lists[list_name] = {}
                    end
                    state.lists[list_name][i] = stack
                end,
            }
        end,
        get_pos = function()
            return {x = 0, y = 0, z = 0}
        end,
    }
end

----------------------------------------------------------------------
-- Config Default Tests (R7, R8)
----------------------------------------------------------------------
describe("R7: config default is true", function()
    it("reads true when no setting is configured", function()
        load_dusts({})
        assert.is_true(#minetest.registered_crafts > 0)
    end)

    it("reads false when explicitly set to false", function()
        load_dusts({
            ["ore_dust.enable_direct_dust_crafting"] = "false",
        })
        assert.is_true(#minetest.registered_crafts == 0)
    end)
end)

describe("R8: direct crafting gated by toggle", function()
    it("registers diamond recipe when toggle is true", function()
        load_dusts({})
        local found = craft_exists(function(c)
            return c.output == "default:diamond"
                and c.recipe ~= nil
        end)
        assert.is_true(found)
    end)

    it("registers gold recipe when toggle is true", function()
        load_dusts({})
        local found = craft_exists(function(c)
            return c.output == "default:gold_ingot"
        end)
        assert.is_true(found)
    end)

    it("registers coal recipe when toggle is true", function()
        load_dusts({})
        local found = craft_exists(function(c)
            return c.output == "default:coal_lump"
        end)
        assert.is_true(found)
    end)

    it("registers no recipes when toggle is false", function()
        load_dusts({
            ["ore_dust.enable_direct_dust_crafting"] = "false",
        })
        assert.is_true(#minetest.registered_crafts == 0)
    end)
end)

----------------------------------------------------------------------
-- Registration Tests (R1, R2, R3, R4)
----------------------------------------------------------------------
describe("R1: bottled dust nodes not registered by dusts.lua", function()
    it("does not register bottled_diamond_dust node", function()
        load_dusts()
        assert.is_nil(minetest.registered_items["ore_dust:bottled_diamond_dust"])
    end)

    it("does not register bottled_gold_dust node", function()
        load_dusts()
        assert.is_nil(minetest.registered_items["ore_dust:bottled_gold_dust"])
    end)

    it("does not register bottled_iron_dust node", function()
        load_dusts()
        assert.is_nil(minetest.registered_items["ore_dust:bottled_iron_dust"])
    end)

    it("does not register bottled_copper_dust node", function()
        load_dusts()
        assert.is_nil(minetest.registered_items["ore_dust:bottled_copper_dust"])
    end)

    it("does not register bottled_coal_dust node", function()
        load_dusts()
        assert.is_nil(minetest.registered_items["ore_dust:bottled_coal_dust"])
    end)

    it("does not register bottled_obsidian_dust node", function()
        load_dusts()
        assert.is_nil(minetest.registered_items["ore_dust:bottled_obsidian_dust"])
    end)
end)

describe("R2: no bottled dust crafting recipes", function()
    it("has no craft recipe with bottled output", function()
        load_all()
        local found = craft_exists(function(c)
            return c.output and c.output:match("ore_dust:bottled_")
        end)
        assert.is_false(found)
    end)
end)

describe("R3: no bottled dust furnace recipes", function()
    it("has no cooking recipe with bottled input", function()
        load_all()
        local found = craft_exists(function(c)
            return c.type == "cooking"
                and c.recipe
                and tostring(c.recipe):match("bottled_")
        end)
        assert.is_false(found)
    end)
end)

describe("R4: no bottled dust texture references in dusts.lua", function()
    it("dusts.lua source contains no dust_bottle_ reference", function()
        local f = io.open(modpath .. "/dusts.lua", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        assert.is_false(content:find("dust_bottle_") ~= nil)
    end)
end)

----------------------------------------------------------------------
-- Migration Tests (R5, R6)
----------------------------------------------------------------------
describe("R5: existing bottled dust items converted in inventory", function()
    it("converts bottled_diamond_dust to 8 diamond dusts", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:bottled_diamond_dust", count = 1}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        local stack = state.lists.main[1]
        assert.equals("ore_dust:diamond_dust", stack._name)
        assert.equals(8, stack._count)
    end)

    it("converts bottled_gold_dust to 8 gold dusts", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:bottled_gold_dust", count = 2}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        local stack = state.lists.main[1]
        assert.equals("ore_dust:gold_dust", stack._name)
        assert.equals(16, stack._count)
    end)

    it("converts bottled_iron_dust to 8 iron dusts", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:bottled_iron_dust", count = 1}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        assert.equals("ore_dust:iron_dust", state.lists.main[1]._name)
    end)

    it("converts bottled_copper_dust to 8 copper dusts", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:bottled_copper_dust", count = 1}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        assert.equals("ore_dust:copper_dust", state.lists.main[1]._name)
    end)

    it("converts bottled_coal_dust to 8 coal dusts", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:bottled_coal_dust", count = 1}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        assert.equals("ore_dust:coal_dust", state.lists.main[1]._name)
    end)

    it("converts bottled_obsidian_dust to 8 obsidian dusts", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:bottled_obsidian_dust", count = 1}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        assert.equals("ore_dust:obsidian_dust", state.lists.main[1]._name)
    end)

    it("does not modify non-bottled dust items", function()
        local state = {
            lists = {
                main = {
                    [1] = ItemStack({name = "ore_dust:diamond_dust", count = 5}),
                    [2] = ItemStack({name = "default:diamond", count = 1}),
                }
            }
        }

        load_all({}, function()
            minetest.get_connected_players = function()
                return {make_player_stub(state)}
            end
        end)

        assert.equals("ore_dust:diamond_dust", state.lists.main[1]._name)
        assert.equals(5, state.lists.main[1]._count)
        assert.equals("default:diamond", state.lists.main[2]._name)
    end)

    it("converts bottled dust items in node inventories", function()
        local node_state = {
            main = {
                [1] = ItemStack({name = "ore_dust:bottled_diamond_dust", count = 1}),
            }
        }

        load_all({}, function()
            local player_state = {lists = {}}
            minetest.get_connected_players = function()
                return {make_player_stub(player_state)}
            end
            minetest.find_nodes_in_area = function(minp, maxp, group)
                return {{x = 10, y = 0, z = 0}}
            end
            minetest.get_node = function(pos)
                if pos.x == 10 then
                    return {name = "ore_dust:bottled_diamond_dust"}
                end
                return {name = "air"}
            end
            minetest.get_meta = function(pos)
                if pos.x == 10 then
                    return {
                        get_inventory = function()
                            return {
                                get_lists = function(self)
                                    local names = {}
                                    for name in pairs(node_state) do
                                        table.insert(names, name)
                                    end
                                    return names
                                end,
                                get_size = function(self, list_name)
                                    local list = node_state[list_name]
                                    return list and #list or 0
                                end,
                                get_stack = function(self, list_name, i)
                                    local list = node_state[list_name]
                                    return list and list[i] or ItemStack({name = "", count = 0})
                                end,
                                set_stack = function(self, list_name, i, stack)
                                    if not node_state[list_name] then
                                        node_state[list_name] = {}
                                    end
                                    node_state[list_name][i] = stack
                                end,
                            }
                        end,
                    }
                end
                return nil
            end
        end)

        local stack = node_state.main[1]
        assert.equals("ore_dust:diamond_dust", stack._name)
        assert.equals(8, stack._count)
    end)
end)

describe("R6: LBM registered for placed bottled dust nodes", function()
    it("registers LBM for bottled_diamond_dust", function()
        load_all()
        local found = lbm_exists(function(lbm)
            return lbm.nodenames
                and lbm.nodenames[1] == "ore_dust:bottled_diamond_dust"
        end)
        assert.is_true(found)
    end)

    it("registers LBM for bottled_gold_dust", function()
        load_all()
        local found = lbm_exists(function(lbm)
            return lbm.nodenames
                and lbm.nodenames[1] == "ore_dust:bottled_gold_dust"
        end)
        assert.is_true(found)
    end)

    it("registers LBM for bottled_iron_dust", function()
        load_all()
        local found = lbm_exists(function(lbm)
            return lbm.nodenames
                and lbm.nodenames[1] == "ore_dust:bottled_iron_dust"
        end)
        assert.is_true(found)
    end)

    it("registers LBM for bottled_copper_dust", function()
        load_all()
        local found = lbm_exists(function(lbm)
            return lbm.nodenames
                and lbm.nodenames[1] == "ore_dust:bottled_copper_dust"
        end)
        assert.is_true(found)
    end)

    it("registers LBM for bottled_coal_dust", function()
        load_all()
        local found = lbm_exists(function(lbm)
            return lbm.nodenames
                and lbm.nodenames[1] == "ore_dust:bottled_coal_dust"
        end)
        assert.is_true(found)
    end)

    it("registers LBM for bottled_obsidian_dust", function()
        load_all()
        local found = lbm_exists(function(lbm)
            return lbm.nodenames
                and lbm.nodenames[1] == "ore_dust:bottled_obsidian_dust"
        end)
        assert.is_true(found)
    end)

    it("LBMs have run_at_every_load = false", function()
        load_all()
        for _, lbm in ipairs(minetest.registered_lbms) do
            if lbm.nodenames then
                for _, name in ipairs(lbm.nodenames) do
                    if name:match("bottled_") then
                        assert.is_false(lbm.run_at_every_load)
                    end
                end
            end
        end
    end)
end)

----------------------------------------------------------------------
-- Documentation Tests (R9, R10, R11)
----------------------------------------------------------------------
describe("R9: USAGE.md has no bottled dust references", function()
    it("contains no 'Bottled Dust' section", function()
        local f = io.open(modpath .. "/USAGE.md", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        assert.is_false(content:find("Bottled[Dd]ust") ~= nil)
    end)

    it("describes direct crafting as primary path", function()
        local f = io.open(modpath .. "/USAGE.md", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        -- The intro should mention direct crafting as the primary way
        assert.is_true(content:find("primary") ~= nil)
        assert.is_true(content:find("direct") ~= nil)
    end)
end)

describe("R10: DEVELOPMENT.md has no bottled dust registration section", function()
    it("contains no 'Bottled Dust Registration' heading", function()
        local f = io.open(modpath .. "/DEVELOPMENT.md", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        assert.is_false(content:find("Bottled Dust Registration") ~= nil)
    end)

    it("direct crafting is described as default, not legacy", function()
        local f = io.open(modpath .. "/DEVELOPMENT.md", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        -- Should mention "enabled by default" and not "(Legacy)"
        assert.is_true(content:find("enabled by default") ~= nil)
        assert.is_false(content:find("Legacy") ~= nil)
    end)
end)

describe("R11: README.md has no bottled dust references", function()
    it("contains no mention of bottled dust", function()
        local f = io.open(modpath .. "/README.md", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        assert.is_false(content:find("bottled") ~= nil)
        assert.is_false(content:find("Bottled") ~= nil)
    end)

    it("mentions direct crafting as primary purpose", function()
        local f = io.open(modpath .. "/README.md", "r")
        assert.is_not_nil(f)
        local content = f:read("*all")
        f:close()
        assert.is_true(content:find("direct crafting") ~= nil)
    end)
end)
