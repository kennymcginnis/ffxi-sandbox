--[[
LiveParam - a live, on-screen version of checkparam.

Shows the totals of the gear stats that matter for your current job, in a
draggable box, and redraws it whenever your equipment or job changes.

Stat parsing is based on checkparam by from20020516 & Kigen (BSD license).
]]

_addon.name = 'LiveParam'
_addon.author = 'TheZeven'
_addon.version = '1.0'
_addon.commands = {'liveparam', 'lp'}

require('logger')
require('tables')
require('strings')
require('sets')
local config = require('config')
local texts = require('texts')
local res = require('resources')
local extdata = require('extdata')

local data = require('statdata')
local integrate, enhanced, combination, caps = data.integrate, data.enhanced, data.combination, data.caps

local defaults = {
    -- Seconds the gear must stay unchanged before the box redraws.
    -- Stops it flickering through GearSwap's precast/midcast swaps.
    -- Set to 0 to show every swap.
    delay = 0.5,
    show_zero = true,
    -- true: show every stat found on your gear (job stats listed first).
    -- false: show only the job's stat list.
    show_all = true,
    -- Apply the per-job hide lists below (//lp filter toggles).
    filter = true,
    -- Per-job hide lists, '|' separated. Stats on a job's main list (jobs, below) always show.
    --   group:Magic      hide a whole group (Pet, Songs, Defense, Ranged, Magic, Melee,
    --                    Attributes, Recovery, Skills, Other)
    --   magic burst*     hide by name; * is a wildcard
    --   +magic accuracy  keep this stat even if a group/wildcard above hides it
    -- MP/refresh are hidden for jobs with no MP of their own; if your subjob gives MP,
    -- use //lp showstat mp.
    hide = {
        WAR = 'group:Magic|group:Pet|group:Songs|group:Ranged|mp|refresh',
        MNK = 'group:Magic|group:Pet|group:Songs|group:Ranged|mp|refresh',
        THF = 'group:Magic|group:Pet|group:Songs|group:Ranged|mp|refresh',
        SAM = 'group:Magic|group:Pet|group:Songs|group:Ranged|mp|refresh',
        DRG = 'group:Magic|group:Songs|group:Ranged|mp|refresh',
        BST = 'group:Magic|group:Songs|group:Ranged|mp|refresh',
        PUP = 'group:Magic|group:Songs|group:Ranged|mp|refresh',
        DNC = 'group:Magic|group:Pet|group:Songs|group:Ranged|mp|refresh',
        -- Ranged jobs: magic hidden except what magical WS / Quick Draw use.
        RNG = 'group:Magic|+magic attack bonus|+magic accuracy|+magic damage|group:Pet|group:Songs|mp|refresh',
        COR = 'group:Pet|group:Songs|mp|refresh|magic burst*|cure*|healing*|enhancing*|enfeebling*|elemental*|dark magic*|divine*',
        NIN = 'group:Pet|group:Songs|mp|refresh|conserve mp|magic burst damage ii|cure*|healing*|enhancing*|enfeebling*|elemental*|dark magic*|divine*',
        -- Melee/magic hybrids
        DRK = 'group:Pet|group:Songs|group:Ranged|cure*|healing*|enhancing*|enfeebling*|divine*|elemental magic casting time|quick cast',
        PLD = 'group:Pet|group:Songs|group:Ranged|magic attack bonus|magic burst*|magic damage|elemental*|dark magic*|enfeebling*',
        RUN = 'group:Pet|group:Songs|group:Ranged|magic burst damage ii|elemental*|dark magic*|enfeebling*|divine*|cure potency ii',
        BLU = 'group:Pet|group:Songs|group:Ranged',
        RDM = 'group:Pet|group:Songs|group:Ranged',
        -- Mages
        WHM = 'group:Pet|group:Songs|group:Ranged|magic burst*|elemental*|dark magic*|store tp|critical*|tp bonus',
        BLM = 'group:Melee|group:Pet|group:Songs|group:Ranged|cure*|healing*|enhancing*|divine*',
        SCH = 'group:Melee|group:Pet|group:Songs|group:Ranged',
        GEO = 'group:Melee|group:Songs|group:Ranged|cure*|healing*|enhancing*|divine*',
        SMN = 'group:Melee|group:Songs|group:Ranged|magic burst*|elemental*|dark magic*|enfeebling*|cure*|healing*|divine*',
        BRD = 'group:Pet|group:Ranged|magic attack bonus|magic burst*|magic damage|elemental*|dark magic*|divine*|cure*|healing*',
    },
    jobs = {
        WAR = 'store tp|double attack|triple attack|quadruple attack|weapon skill damage',
        MNK = 'store tp|double attack|triple attack|quadruple attack|martial arts|subtle blow',
        WHM = 'cure potency|cure potency ii|fast cast|quick cast|cure spellcasting time|enmity|healing magic casting time|divine benison|damage taken|physical damage taken|magic damage taken',
        BLM = 'magic attack bonus|magic burst damage|magic burst damage ii|int|magic accuracy|magic damage|fast cast|elemental magic casting time',
        RDM = 'damage taken|physical damage taken|magic damage taken|magic attack bonus|magic burst damage|magic burst damage ii|magic accuracy|fast cast|quick cast|enfeebling magic skill|enhancing magic skill|store tp|dual wield',
        THF = 'store tp|double attack|triple attack|quadruple attack|dual wield|critical hit rate|critical hit damage|haste|weapon skill damage|steal|sneak attack|trick attack',
        PLD = 'enmity|damage taken|physical damage taken|magic damage taken|spell interruption rate|phalanx|cure potency|fast cast',
        DRK = 'store tp|double attack|triple attack|quadruple attack|weapon skill damage',
        BST = 'pet: double attack|pet: magic attack bonus|pet: damage taken',
        BRD = 'all songs|song effect duration|fast cast|song spellcasting time|singing skill|wind skill|string skill',
        RNG = 'store tp|snapshot|rapid shot|weapon skill damage',
        SAM = 'enmity|damage taken|physical damage taken|magic damage taken|store tp|double attack|triple attack|quadruple attack|weapon skill damage',
        NIN = 'store tp|double attack|triple attack|quadruple attack|subtle blow',
        DRG = 'store tp|double attack|triple attack|quadruple attack|weapon skill damage',
        SMN = 'physical damage taken|magic damage taken|pet: physical damage taken|pet: magic damage taken|blood pact delay|blood pact delay ii|blood pact damage|avatar perpetuation cost|pet: magic attack bonus|pet: attack|pet: double attack|pet: accuracy|pet: magic accuracy|summoning magic skill|pet: blood pact damage|pet: magic damage',
        BLU = 'physical damage taken|magic damage taken|haste|dual wield|store tp|double attack|triple attack|quadruple attack|critical hit rate|critical hit damage|weapon skill damage|fast cast|magic attack bonus|magic accuracy|cure potency',
        COR = 'physical damage taken|magic damage taken|haste|dual wield|store tp|snapshot|rapid shot|fast cast|cure potency|magic accuracy|magic attack bonus|magic damage|weapon skill damage',
        PUP = 'pet: hp|pet: damage taken|pet: regen|martial arts|store tp|double attack|triple attack|quadruple attack',
        DNC = 'store tp|double attack|triple attack|quadruple attack',
        SCH = 'magic attack bonus|magic burst damage|magic burst damage ii|magic accuracy|magic damage|fast cast|elemental magic casting time|cure potency|enhancing magic effect duration',
        GEO = 'pet: regen|pet: damage taken|indicolure effect duration|fast cast|magic evasion|handbell skill|geomancy skill|geomancy',
        RUN = 'enmity|damage taken|physical damage taken|magic damage taken|spell interruption rate|phalanx|inquartata|fast cast',
    },
    display = {
        pos = {x = 100, y = 300},
        bg = {alpha = 180, red = 0, green = 0, blue = 0, visible = true},
        padding = 6,
        text = {font = 'Consolas', size = 10, red = 255, green = 255, blue = 255,
                stroke = {width = 1, alpha = 200, red = 0, green = 0, blue = 0}},
        flags = {draggable = true, bold = false},
    },
}

local settings = config.load(defaults)
local box = texts.new('', settings.display, settings)

local slots = {}
for i = 0, 15 do
    slots[#slots + 1] = res.slots[i].english:lower():gsub(' ', '_')
end

local colors = {
    label = '\\cs(220,220,220)',
    dim = '\\cs(120,120,120)',
    value = '\\cs(120,200,255)',   -- stat without a known cap
    under = '\\cs(255,255,255)',   -- below cap
    capped = '\\cs(100,255,100)',  -- exactly at cap
    over = '\\cs(255,120,80)',     -- over cap (wasted)
    head = '\\cs(255,220,120)',
    group = '\\cs(180,160,255)',   -- group headers
    job = '\\cs(255,235,150)',     -- stats on your job's list
}
local function c(color, s) return colors[color] .. s .. '\\cr' end

---------------------------------------------------------------------------
-- Stat parsing (from checkparam)
---------------------------------------------------------------------------

local function add(tbl, key, value)
    tbl[key] = value + (tbl[key] or 0)
end

-- FFXI writes elemental resistances with private-use icons U+E000-E007 (UTF-8 EE 80 80-87),
-- in the order Fire, Ice, Wind, Earth, Lightning, Water, Light, Dark.
local element_names = {'fire', 'ice', 'wind', 'earth', 'lightning', 'water', 'light', 'dark'}
local TILDE = '\239\189\158' -- full-width tilde (U+FF5E) used for ranges

local function clean_text(text)
    -- "<fire icon>+20" -> "Fire resistance+20"
    text = text:gsub('\238\128([\128-\135])', function(b)
        return ' ' .. element_names[b:byte() - 127] .. ' resistance'
    end)
    -- Ranges like "HP+10～35" or "Enmity-1～-5": use the top of the range.
    text = text:gsub('([%+%-]?)%d+%s*' .. TILDE .. '%s*([%+%-]?)(%d+)', function(s1, s2, b)
        return (s2 ~= '' and s2 or s1) .. b
    end)
    text = text:gsub(TILDE, ' ')
    -- "HP+5% (Max. 150)": at 99 the cap is what you get, so count it as HP+150.
    text = text:gsub('([%+%-])%d+%%%s*%(Max%.?%s*(%d+)%)', '%1%2')
    -- Unity Ranking bonuses count as the stat itself (top rank).
    text = text:gsub('Unity Ranking:%s*', '')
    return text
end

-- Rejects junk "stats" pulled from flavor text, job-level lines, etc.
local function valid_key(key)
    if key == '' or #key > 40 then return false end
    if not key:match("^[a-z][a-z0-9 :'&/%-%(%)]*$") then return false end
    if key:match('%f[%a]lv$') then return false end -- "WHM Lv.3 / RDM Lv.1"
    local _, open = key:gsub('%(', '')
    local _, close = key:gsub('%)', '')
    return open == close
end

local function split_text(tbl, text, prefix)
    text = clean_text(text)
    for key, value in string.gmatch(text, '/?([%D]-):?([%+%-]?[0-9]+)%%?%s?') do
        key = windower.regex.replace(key:lower(), '(\\"|\\.)', ''):trim()
        key = integrate[key] or key
        if valid_key(key) then
            key = prefix and prefix .. key or key
            value = tonumber(value)
            if key == 'blood pact damage' then
                add(tbl, 'pet: blood pact damage', value)
            elseif key == 'pet: damage taken' then
                add(tbl, 'pet: physical damage taken', value)
                add(tbl, 'pet: magic damage taken', value)
            elseif key == 'damage taken' then
                add(tbl, 'physical damage taken', value)
                add(tbl, 'magic damage taken', value)
                add(tbl, 'breath damage taken', value)
            else
                add(tbl, key, value)
            end
        end
    end
end

local pet_split = '(Pet|Avatar|Automaton|Wyvern|Luopan): '

local function parse_item(tbl, id, ext_raw)
    local desc = res.item_descriptions[id]
    local helptext = desc and desc.english or ''
    local stats = windower.regex.split(helptext, pet_split)
    for _, line in ipairs(windower.regex.split(stats[1], '\n')) do
        split_text(tbl, line)
    end
    if stats[2] then
        split_text(tbl, stats[2]:trim(), 'pet: ')
    end

    local ok, ext = pcall(extdata.decode, {id = id, extdata = ext_raw})
    if ok and ext and ext.augments then
        for _, aug in ipairs(ext.augments) do
            local parts = windower.regex.split(aug, pet_split)
            if parts[2] then
                split_text(tbl, parts[2]:trim(), 'pet: ')
            else
                split_text(tbl, aug)
            end
        end
    end

    if enhanced[id] then
        local e = enhanced[id]:gsub('([+-:][0-9]+)', ',%1'):split(',')
        add(tbl, e[1], tonumber(e[2]))
    end
end

local function apply_set_bonuses(tbl, ids)
    for _, set in pairs(combination) do
        local count = 0
        for _, id in ipairs(ids) do
            if set.item[id] then count = count + 1 end
        end
        if count > 1 then
            for stat, per in pairs(set.stats) do
                add(tbl, stat, per * math.min(count + set.type, 5))
            end
        end
    end
end

---------------------------------------------------------------------------
-- Gear tracking
---------------------------------------------------------------------------

local function gear_signature(equip, player)
    local parts = {player.main_job or '', player.sub_job or ''}
    for _, slot in ipairs(slots) do
        parts[#parts + 1] = (equip[slot .. '_bag'] or 0) .. ':' .. (equip[slot] or 0)
    end
    return table.concat(parts, ',')
end

local function compute(equip)
    local tbl, ids = {}, {}
    for _, slot in ipairs(slots) do
        local index = equip[slot]
        if index and index > 0 then
            local item = windower.ffxi.get_items(equip[slot .. '_bag'], index)
            if item and item.id and item.id > 0 and item.id ~= 65535 then
                parse_item(tbl, item.id, item.extdata)
                ids[#ids + 1] = item.id
            end
        end
    end
    apply_set_bonuses(tbl, ids)
    return tbl
end

local function fmt_num(n)
    if n == math.floor(n) then return tostring(n) end
    return ('%.1f'):format(n)
end

local function job_stats(job)
    local list = settings.jobs[job]
    if not list or list == '' then return {} end
    local out = {}
    for _, key in ipairs(windower.regex.split(list, '[|]')) do
        key = key:lower():trim()
        -- 'damage taken' and 'blood pact damage' are folded into other keys while parsing.
        if key ~= '' and key ~= 'damage taken' and key ~= 'blood pact damage' then
            out[#out + 1] = key
        end
    end
    return out
end

-- Stat groups, checked top to bottom; a stat goes in the first group that matches.
-- 'exact' matches the whole name, 'find' matches any part of it.
local groups = {
    -- Always first. 'order' sorts this group like the in-game Status screen instead of A-Z.
    {name = 'Attributes', exact = {'hp', 'mp', 'str', 'dex', 'vit', 'agi', 'int', 'mnd', 'chr'},
                          order = {'hp', 'mp', 'str', 'dex', 'vit', 'agi', 'int', 'mnd', 'chr'}},
    {name = 'Pet',     find = {'pet: ', 'blood pact', 'avatar', 'automaton', 'wyvern', 'luopan'}},
    {name = 'Songs',    find = {'song', 'singing', 'wind skill', 'string skill'}},
    {name = 'Defense',  exact = {'def', 'evasion', 'enmity', 'phalanx', 'stoneskin'},
                        find = {'damage taken', 'magic evasion', 'magic def', 'resist', 'spell interruption', 'shield', 'parrying', 'guard',
                                'potency of cure effects received'}},
    {name = 'Ranged',   find = {'ranged', 'snapshot', 'rapid shot', 'recycle', 'archery', 'marksmanship', 'throwing', 'barrage', 'double shot', 'triple shot'}},
    {name = 'Magic',    find = {'magic', 'cast', 'cure', 'burst', 'conserve mp', 'occult', 'drain', 'aspir', 'cursna',
                                'spell', 'enhancing', 'enfeebling', 'elemental', 'healing', 'dark', 'divine', 'ninjutsu',
                                'blue', 'geomancy', 'handbell', 'indicolure', 'summoning', 'helix', 'regen potency', 'refresh potency'}},
    {name = 'Melee',    exact = {'dmg', 'delay', 'attack', 'accuracy', 'haste', 'counter', 'zanshin'},
                        find = {'double attack', 'triple attack', 'quadruple attack', 'store tp', 'dual wield', 'martial arts',
                                'subtle blow', 'critical', 'weapon skill', 'tp bonus', 'skillchain', 'kick', 'save tp', 'attack', 'accuracy'}},
    {name = 'Recovery', exact = {'regen', 'refresh', 'regain'}, find = {'hp recovered', 'mp recovered', 'converts'}},
    {name = 'Skills',   find = {' skill'}},
    {name = 'Other'},
}
for _, g in ipairs(groups) do
    g.exact = S(g.exact or {})
    if g.order then
        local rank = {}
        for i, k in ipairs(g.order) do rank[k] = i end
        g.sort = function(a, b)
            local ra, rb = rank[a] or math.huge, rank[b] or math.huge
            if ra ~= rb then return ra < rb end
            return a < b
        end
    end
end

local function group_of(key)
    for i, g in ipairs(groups) do
        if g.exact[key] then return i end
        if g.find then
            for _, f in ipairs(g.find) do
                if key:find(f, 1, true) then return i end
            end
        end
        if not g.find and g.exact:empty() then return i end -- catch-all
    end
    return #groups
end

-- Hide-list rules: 'group:<name>', a name with optional * wildcards, or '+<rule>' to keep.
local function hide_entries(job)
    local list = settings.hide[job]
    if not list or list == '' then return {} end
    local out = {}
    for _, e in ipairs(windower.regex.split(list, '[|]')) do
        e = e:lower():trim()
        if e ~= '' then out[#out + 1] = e end
    end
    return out
end

local function compile_rule(entry)
    local keep = entry:sub(1, 1) == '+'
    if keep then entry = entry:sub(2):trim() end
    local group = entry:match('^group:%s*(.+)$')
    if group then
        return {keep = keep, test = function(key) return groups[group_of(key)].name:lower() == group end}
    end
    local pattern = '^' .. entry:gsub('[%^%$%(%)%%%.%[%]%+%-%?]', '%%%0'):gsub('%*', '.*') .. '$'
    return {keep = keep, test = function(key) return key:find(pattern) ~= nil end}
end

local function hidden_by_filter(key, rules)
    local hide = false
    for _, r in ipairs(rules) do
        if r.test(key) then
            if r.keep then return false end
            hide = true
        end
    end
    return hide
end

local function render(tbl, player)
    local mjob, sjob = player.main_job or '?', player.sub_job

    -- Job stats are always included (so you can see a 0); in all mode, every other stat on
    -- your gear is added unless the job's hide list filters it out.
    local job_keys = S(job_stats(mjob))
    local keys = job_keys:copy()
    local hidden = 0
    if settings.show_all then
        local rules = {}
        if settings.filter then
            for _, e in ipairs(hide_entries(mjob)) do rules[#rules + 1] = compile_rule(e) end
        end
        for k in pairs(tbl) do
            if job_keys[k] or not hidden_by_filter(k, rules) then
                keys:add(k)
            else
                hidden = hidden + 1
            end
        end
    end

    local head = ('%s  %s%s'):format(player.name or '', mjob, sjob and ('/' .. sjob) or '')
    local lines = {c('head', head) .. (hidden > 0 and c('dim', ('  (%d hidden)'):format(hidden)) or '')}
    if not settings.show_zero then
        for k in pairs(keys:copy()) do
            if not tbl[k] then keys:remove(k) end
        end
    end

    local buckets = {}
    local width = 10
    for k in pairs(keys) do
        local g = group_of(k)
        buckets[g] = buckets[g] or {}
        table.insert(buckets[g], k)
        width = math.max(width, #k)
    end

    local shown = 0
    for gi, g in ipairs(groups) do
        local list = buckets[gi]
        if list then
            table.sort(list, g.sort)
            lines[#lines + 1] = c('group', '[' .. g.name .. ']')
            for _, key in ipairs(list) do
                local value = tbl[key]
                local label = (' %-' .. width .. 's  '):format(key)
                local cap = caps[key]
                local vtext
                if not value then
                    vtext = c('dim', '0') .. (cap and c('dim', '/' .. fmt_num(cap)) or '')
                    label = c('dim', label)
                else
                    if not cap then
                        vtext = c('value', fmt_num(value))
                    elseif value == cap then
                        vtext = c('capped', fmt_num(value)) .. c('dim', '/' .. fmt_num(cap))
                    elseif math.abs(value) > math.abs(cap) then
                        vtext = c('over', fmt_num(value)) .. c('dim', '/' .. fmt_num(cap))
                    else
                        vtext = c('under', fmt_num(value)) .. c('dim', '/' .. fmt_num(cap))
                    end
                    label = c(job_keys[key] and 'job' or 'label', label)
                end
                lines[#lines + 1] = label .. vtext
                shown = shown + 1
            end
        end
    end

    if shown == 0 then
        lines[#lines + 1] = c('dim', settings.show_all and '(no stats parsed)' or ('(no stats set for ' .. mjob .. ' - //lp add <stat>)'))
    end

    box:text(table.concat(lines, '\n'))
end

local last_sig, pending_sig, pending_since
local hidden = false
local next_poll = 0

local function refresh(force)
    local player = windower.ffxi.get_player()
    local equip = player and windower.ffxi.get_items('equipment')
    if not player or not equip then
        box:hide()
        return
    end
    local sig = gear_signature(equip, player)
    local now = os.clock()

    if force then
        last_sig, pending_sig = sig, nil
        render(compute(equip), player)
    elseif sig ~= last_sig then
        if sig ~= pending_sig then
            pending_sig, pending_since = sig, now
        elseif now - pending_since >= settings.delay then
            last_sig, pending_sig = sig, nil
            render(compute(equip), player)
        end
    else
        pending_sig = nil
    end

    if not hidden and not box:visible() then box:show() end
end

windower.register_event('prerender', function()
    local now = os.clock()
    if now < next_poll then return end
    next_poll = now + 0.1
    refresh(false)
end)

windower.register_event('load', 'login', 'job change', function()
    last_sig = nil
end)

windower.register_event('logout', function()
    box:hide()
    last_sig = nil
end)

---------------------------------------------------------------------------
-- Commands
---------------------------------------------------------------------------

local function current_job()
    local p = windower.ffxi.get_player()
    return p and p.main_job
end

local help = [[LiveParam commands (//lp):
  show | hide | toggle      Show or hide the box
  refresh                   Force a redraw
  add <stat>                Add a stat to the current job's list
  remove <stat>             Remove a stat from the current job's list
  list                      Print the current job's stat list
  all                       Toggle every stat on your gear vs. job stats only
  filter                    Toggle the job's hide list on/off
  hidestat <rule>           Hide a stat for this job (name, wild*card, or group:Magic)
  showstat <rule>           Un-hide a stat for this job
  hidden                    Print this job's hide list
  zero                      Toggle showing stats that are 0
  delay <seconds>           How long gear must be stable before a redraw (0 = instant)
  size <n>                  Font size
  Drag the box to move it.]]

windower.register_event('addon command', function(cmd, ...)
    cmd = cmd and cmd:lower() or 'help'
    local arg = table.concat({...}, ' '):lower():trim()

    if cmd == 'show' then
        hidden = false
        box:show()
    elseif cmd == 'hide' then
        hidden = true
        box:hide()
    elseif cmd == 'toggle' then
        hidden = not hidden
        if hidden then box:hide() else box:show() end
    elseif cmd == 'refresh' or cmd == 'r' then
        refresh(true)
    elseif cmd == 'all' then
        settings.show_all = not settings.show_all
        settings:save()
        log('Showing ' .. (settings.show_all and 'every stat on your gear.' or 'job stats only.'))
        refresh(true)
    elseif cmd == 'zero' then
        settings.show_zero = not settings.show_zero
        settings:save()
        log('Zero-value stats ' .. (settings.show_zero and 'shown.' or 'hidden.'))
        refresh(true)
    elseif cmd == 'add' or cmd == 'remove' then
        local job = current_job()
        if not job or arg == '' then
            error('Usage: //lp ' .. cmd .. ' <stat name>')
            return
        end
        local list = job_stats(job)
        -- keep folded keys the user may have listed
        if settings.jobs[job] then
            for _, k in ipairs(windower.regex.split(settings.jobs[job], '[|]')) do
                k = k:lower():trim()
                if k == 'damage taken' or k == 'blood pact damage' then table.insert(list, k) end
            end
        end
        if cmd == 'add' then
            if table.find(list, arg) then
                log(arg .. ' is already listed for ' .. job .. '.')
                return
            end
            list[#list + 1] = arg
        else
            local i = table.find(list, arg)
            if not i then
                error(arg .. ' is not listed for ' .. job .. '.')
                return
            end
            table.remove(list, i)
        end
        settings.jobs[job] = table.concat(list, '|')
        settings:save()
        log(job .. ': ' .. settings.jobs[job])
        refresh(true)
    elseif cmd == 'filter' then
        settings.filter = not settings.filter
        settings:save()
        log('Hide lists ' .. (settings.filter and 'on.' or 'off - showing everything.'))
        refresh(true)
    elseif cmd == 'hidestat' or cmd == 'showstat' then
        local job = current_job()
        if not job or arg == '' then
            error('Usage: //lp ' .. cmd .. ' <stat | group:Name | wild*card>')
            return
        end
        local entries = hide_entries(job)
        local hide_rule, keep_rule = arg, '+' .. arg
        local function drop(rule)
            local i = table.find(entries, rule)
            if i then table.remove(entries, i) return true end
        end
        if cmd == 'hidestat' then
            -- Undo an explicit keep if there is one, otherwise add a hide rule.
            if not drop(keep_rule) and not table.find(entries, hide_rule) then
                entries[#entries + 1] = hide_rule
            end
        else
            -- Remove the hide rule if it's there; if a group/wildcard still hides it, add a keep.
            drop(hide_rule)
            local rules = {}
            for _, e in ipairs(entries) do rules[#rules + 1] = compile_rule(e) end
            if hidden_by_filter(arg, rules) and not table.find(entries, keep_rule) then
                entries[#entries + 1] = keep_rule
            end
        end
        settings.hide[job] = table.concat(entries, '|')
        settings:save()
        log(job .. ' hide list: ' .. (settings.hide[job] ~= '' and settings.hide[job] or '(empty)'))
        refresh(true)
    elseif cmd == 'hidden' then
        local job = current_job()
        log((job or '?') .. ' hide list: ' .. (job and settings.hide[job] or '(none)')
            .. (settings.filter and '' or '  [filter is OFF]'))
    elseif cmd == 'list' then
        local job = current_job()
        log((job or '?') .. ': ' .. (job and settings.jobs[job] or '(none)'))
    elseif cmd == 'delay' then
        local n = tonumber(arg)
        if not n or n < 0 then error('Usage: //lp delay <seconds>') return end
        settings.delay = n
        settings:save()
        log('Redraw delay set to ' .. n .. 's.')
    elseif cmd == 'size' then
        local n = tonumber(arg)
        if not n then error('Usage: //lp size <n>') return end
        settings.display.text.size = n
        box:size(n)
        settings:save()
    else
        for line in help:gmatch('[^\n]+') do
            windower.add_to_chat(207, line)
        end
    end
end)
