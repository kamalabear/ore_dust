-- Expanded minetest API mock for ore_dust tests.
-- Extends the base mock with craft/LBM/player stubs needed for bottled dust removal tests.

_G.minetest = {
    LIGHT_MAX = 14,

    log = function(level, msg) end,

    settings = {
        _data = {},
        get = function(self, key)
            return self._data[key]
        end,
        get_bool = function(self, key, default)
            local v = self._data[key]
            if v == nil then return default end
            return v == "true" or v == true
        end,
        set = function(self, key, value)
            self._data[key] = value
        end,
    },

    get_translator = function(modname)
        return function(s) return s end
    end,

    -- Registered items tracking
    registered_items = {},
    registered_nodes = {},
    registered_crafts = {},
    registered_lbms = {},

    register_node = function(name, def)
        minetest.registered_items[name] = def
        minetest.registered_nodes[name] = def
    end,

    register_craft = function(def)
        table.insert(minetest.registered_crafts, def)
    end,

    register_lbm = function(def)
        table.insert(minetest.registered_lbms, def)
    end,

    get_modpath = function(name)
        -- Return the mod root when running tests (Busted runs from mod root)
        local available = {
            ore_dust = ".",
        }
        return available[name]
    end,

    get_connected_players = function()
        return {}
    end,

    after_callbacks = {},
    after = function(delay, func)
        -- Queue callbacks; tests can run them explicitly if needed
        if delay == 0 then
            func()
        end
    end,

    add_item = function(pos, item) end,
    remove_node = function(pos) end,
    get_node = function(pos) return {name = "air"} end,
    get_meta = function(pos) return nil end,
    find_nodes_in_area = function(minp, maxp, group) return {} end,
    get_item_group = function(name, group)
        local def = minetest.registered_items[name]
        if def and def.groups then
            return def.groups[group] or 0
        end
        return 0
    end,
}

-- Vector stub for migration.lua
_G.vector = {
    subtract = function(a, b)
        if type(b) == "number" then
            return {x = a.x - b, y = a.y - b, z = a.z - b}
        end
        return {x = a.x - b.x, y = a.y - b.y, z = a.z - b.z}
    end,
    add = function(a, b)
        if type(b) == "number" then
            return {x = a.x + b, y = a.y + b, z = a.z + b}
        end
        return {x = a.x + b.x, y = a.y + b.y, z = a.z + b.z}
    end,
}

-- Player stub for inventory testing
function create_player_stub(inventory_lists)
    inventory_lists = inventory_lists or {}
    return {
        get_inventory = function()
            local lists = {}
            for name, stacks in pairs(inventory_lists) do
                lists[name] = stacks
            end
            return {
                get_lists = function(self)
                    local names = {}
                    for name in pairs(lists) do
                        table.insert(names, name)
                    end
                    return names
                end,
                get_size = function(self, list_name)
                    local list = lists[list_name]
                    return list and #list or 0
                end,
                get_stack = function(self, list_name, i)
                    local list = lists[list_name]
                    return list and list[i] or ItemStack({name = "", count = 0})
                end,
                set_stack = function(self, list_name, i, stack)
                    if not lists[list_name] then
                        lists[list_name] = {}
                    end
                    lists[list_name][i] = stack
                end,
            }
        end,
        get_pos = function()
            return {x = 0, y = 0, z = 0}
        end,
    }
end

-- ItemStack stub
function ItemStack(item)
    if type(item) == "string" then
        local parts = {}
        for part in item:gmatch("%S+") do
            table.insert(parts, part)
        end
        local name = parts[1] or ""
        local count = tonumber(parts[2]) or 1
        return {
            _name = name,
            _count = count,
            get_name = function() return name end,
            get_count = function() return count end,
            is_empty = function() return name == "" end,
            to_string = function() return name .. " " .. count end,
        }
    end
    return {
        _name = item.name or "",
        _count = item.count or 0,
        get_name = function() return item.name or "" end,
        get_count = function() return item.count or 0 end,
        is_empty = function() return not item.name or item.name == "" end,
    }
end

-- Convenience reset functions
function reset_mock_settings(data)
    minetest.settings._data = data or {}
end

function reset_mock_nodes()
    minetest.registered_items = {}
    minetest.registered_nodes = {}
end

function reset_mock_crafts()
    minetest.registered_crafts = {}
end

function reset_mock_lbms()
    minetest.registered_lbms = {}
end

function reset_all_mocks()
    reset_mock_settings()
    reset_mock_nodes()
    reset_mock_crafts()
    reset_mock_lbms()
    minetest.get_connected_players = function() return {} end
    minetest.get_meta = function(pos) return nil end
    minetest.find_nodes_in_area = function(minp, maxp, group) return {} end
    minetest.get_node = function(pos) return {name = "air"} end
end
