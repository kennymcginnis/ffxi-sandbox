local original_pack, original_unpack = string.pack, string.unpack
local function format_string(format)
    return '<' .. format:gsub('I', 'I4'):gsub('H', 'I2')
end
string.pack = function(format, ...)
    return original_pack(format_string(format), ...)
end
string.unpack = function(value, format, position)
    return original_unpack(format_string(format), value, position)
end

local function collection(values)
    return setmetatable(values, {__index = {
        contains = function(self, value)
            for _, entry in ipairs(self) do
                if entry == value then return true end
            end
            return false
        end,
        length = function(self) return #self end,
        remove = table.remove,
    }})
end
L, S = collection, collection
package.preload.pack = function() return true end
package.preload.lists = function() return true end
package.preload.strings = function() return true end
package.preload.resources = function()
    return {items = {
        [12385] = {en='Acheron Shield'},
        [16522] = {en='Flame Degen'},
        [18715] = {en="Mars's Hexagun"},
    }}
end

local events, sent, messages = {}, {}, {}
local inventory = {max=80, count=0}
local npc = {id=123, index=5, name='Eternal Flame', distance=1}
_addon = {}
windower = {
    register_event = function(name, callback) events[name] = callback end,
    packets = {inject_outgoing = function(id, packet)
        sent[#sent + 1] = {id=id, packet=packet}
    end},
    ffxi = {
        get_mob_array = function() return {npc} end,
        get_mob_by_id = function(id) if id == npc.id then return npc end end,
        get_player = function() return {status=0} end,
        get_bag_info = function() return inventory end,
    },
}
print = function(message) messages[#messages + 1] = message end

local source = assert(io.open('addons\\sparky\\sparky.lua', 'rb'))
local code = source:read('*a')
source:close()
-- Standard Lua requires parentheses around string literals used as method receivers.
code = code:gsub("('[%w]+'):pack", "(%1):pack")
assert(load(code, '@sparky.lua'))()
assert(purge_items:contains(16485))
assert(purge_items:contains(16536))

local function run_buy(sparks, slots, count)
    sent, messages = {}, {}
    inventory.count = inventory.max - slots
    last_seq = nil
    if count then
        events['addon command']('buy', count)
    else
        events['addon command']('buy')
    end
    assert(sent[1].id == 0x1A)
    local menu = string.rep('\0', 4) .. original_pack('<I4I4I4', npc.id, 0, sparks) .. string.rep('\0', 32)
    assert(events['incoming chunk'](0x034, menu) == true)
    local seq = 0
    while buying do
        seq = seq + 1
        assert(seq < 100)
        events['outgoing chunk'](0, '\0\0' .. original_pack('<I2', seq), nil, false)
    end
    local packets = {}
    for _, entry in ipairs(sent) do
        if entry.id == 0x5B then packets[#packets + 1] = entry.packet end
    end
    assert(packets[#packets]:sub(9, 12) == string.char(1, 0, 0, 0))
    table.remove(packets)
    return packets
end

local function verify(packets, expected)
    assert(#packets == #expected, 'wrong purchase count')
    for index, item_id in ipairs(expected) do
        assert(packets[index]:sub(9, 12) == option_strings[item_id].str, 'wrong item at ' .. index)
    end
end

local function batch(shields)
    local result = {}
    for _ = 1, shields do result[#result + 1] = 12385 end
    result[#result + 1] = 16485
    result[#result + 1] = 16536
    return result
end

local full_batch = run_buy(99999, 80)
verify(full_batch, batch(36))
assert(full_batch[1]:sub(9, 12) == string.char(9, 0, 0x29, 0))
assert(full_batch[37]:sub(9, 12) == string.char(9, 0, 3, 0))
assert(full_batch[38]:sub(9, 12) == string.char(4, 0, 6, 0))
verify(run_buy(99999, 3), {12385, 12385, 12385})
assert(#messages == 1)
verify(run_buy(819, 80), {16485, 16536})
verify(run_buy(132, 80), {16536})
verify(run_buy(131, 80), {})
verify(run_buy(99999, 0), {})
events['addon command']('item', '18715')
verify(run_buy(819, 80), {16485, 16536})
assert(item == 18715)
verify(run_buy(100000, 80, '2'), {18715, 18715})
assert(item == 18715)
sent = {}
events['addon command']('buy', '0')
assert(#sent == 0)
io.write('Sparky buy tests passed\n')
