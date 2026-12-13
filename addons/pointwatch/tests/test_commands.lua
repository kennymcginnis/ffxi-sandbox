local events = {}
local saved_settings
local messages = {}
local original_print = print

print = function(message)
    messages[#messages + 1] = message
end

local box
box = {
    show = function() end,
    settings = function(self)
        assert(self == box)
        return {pos = {x = 10, y = 20}}
    end,
}

package.preload.texts = function()
    return {
        new = function() return box end,
        show = function(self) assert(self == box) end,
        pos = function(self, x, y)
            assert(self == box and x == 10 and y == 20)
        end,
    }
end
package.preload.config = function()
    return {
        load = function() return {text_box_settings = {}} end,
        register = function() end,
        save = function(settings) saved_settings = settings end,
    }
end
package.preload.resources = function()
    return {key_items = {en = function()
        return {map = function() return {} end}
    end}}
end
package.preload.statics = function()
    default_settings = {}
    approved_commands = {show = {n = 0}, pos = {n = 2, t = 'number'}}
    initialize = function() end
    return true
end
for _, name in ipairs({'sets', 'message_ids', 'packets', 'pack', 'chat'}) do
    package.preload[name] = function() return {} end
end
L = function(values) return values end
unpack = unpack or table.unpack
_addon = {}
windower = {
    register_event = function(name, callback) events[name] = callback end,
    send_command = function() end,
}

dofile('addons\\pointwatch\\pointwatch.lua')

events['addon command']()
assert(messages[1]:find('use //pw', 1, true))
assert(saved_settings == nil)

events['addon command']('show')
assert(saved_settings == settings)
assert(saved_settings.text_box_settings.pos.x == 10)

saved_settings = nil
events['addon command']('pos', '10', '20')
assert(saved_settings == settings)
assert(saved_settings.text_box_settings.pos.y == 20)

saved_settings = nil
events['addon command']('pos', 'bad', '20')
assert(saved_settings == nil)
assert(messages[#messages]:find('requires 2 number', 1, true))

original_print('PointWatch command tests passed.')
