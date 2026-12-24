--[[
    EnemyBar2 look for Silmaril's Sortie box and party box.
    Runs inside Silmaril (see the hook at the end of Silmaril.lua). It replaces
    drawing functions only: tracking, commands and window positions stay Silmaril's.

    Silmaril is by Mirdain (GPL v2). This file is GPL v2 as well.
]]

local FONT, FALLBACK_FONT = 'Grammara', 'Arial'
local SIZE   = 8
local STROKE = {width = 2, alpha = 180, red = 50, green = 50, blue = 50}

local LABEL  = {200, 220, 255}
local WHITE  = {255, 255, 255}
local DIM    = {150, 160, 180}
local GOLD   = {255, 215, 120}
local GREEN  = {120, 230, 140}
local BLUE   = {120, 170, 255}
local RED    = {255, 110, 110}
local YELLOW = {255, 235, 100}

-- Heading colour by objective type
local OBJECTIVE = {Shard = BLUE, Metal = BLUE, Coffer = GOLD, Casket = GREEN}

local function cs(c, s)
    return ('\\cs(%d,%d,%d)%s\\cr'):format(c[1], c[2], c[3], s)
end

local function trim(s)
    return (s:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function restyle(window)
    window:font(FONT, FALLBACK_FONT)
    window:size(SIZE)
    window:bold(true)
    window:bg_visible(false)
    window:stroke_width(STROKE.width)
    window:stroke_color(STROKE.red, STROKE.green, STROKE.blue)
    window:stroke_alpha(STROKE.alpha)
end

-- ---------------------------------------------------------------------------
-- Sortie box: recolour the finished lines, then let Silmaril show or hide them
-- ---------------------------------------------------------------------------
local function sortie_line(line)
    local text = trim(line)
    if text == '' then return '' end
    if text:find('^//sm') then return cs(DIM, text) end

    local area = text:match('^Current Area %[(.-)%]$')
    if area then return cs(LABEL, 'Current Area: ') .. cs(GOLD, area) end

    local color = OBJECTIVE[text:match('^(%a+) #') or '']
    if color then return cs(color, text) end

    -- "Name      [ 12.3 - NE]" or "Name      [Dead]"
    local name, value = text:match('^(.-)%s*%[(.-)%]$')
    if name and name ~= '' then
        value = trim(value)
        return cs(YELLOW, name) .. '  ' .. cs(value == 'Dead' and RED or WHITE, value)
    end

    return '    ' .. cs(WHITE, text)
end

local draw_sortie = tracking_box_refresh
function tracking_box_refresh(lines)
    for i, line in ipairs(lines) do lines[i] = sortie_line(line) end
    draw_sortie(lines)
end

-- ---------------------------------------------------------------------------
-- Party box: status is coloured text instead of a coloured background
-- ---------------------------------------------------------------------------
local SPINNER = {'|', '/', '-', '\\'}
local tick = 0

function display_box_refresh()
    local me, world = get_player_info(), get_world()
    tick = tick % #SPINNER + 1

    local out = {cs(LABEL, 'Silmaril') .. ' ' .. cs(DIM, SPINNER[tick])}

    local status = {}
    if get_following() then status[#status + 1] = cs(BLUE, 'Following') end
    if get_mirror_on() then status[#status + 1] = cs(RED, 'Mirroring') end
    if #status > 0 then out[#out + 1] = table.concat(status, '  ') end

    if me and world then
        for _, member in pairs(get_party_location()) do
            if member.zone == world.zone and tostring(member.id) ~= get_player_id() then
                local distance = math.sqrt((member.x - me.x) ^ 2 + (member.y - me.y) ^ 2)
                out[#out + 1] = cs(WHITE, member.name) .. '  ' .. cs(DIM, ('%.1f'):format(distance))
            end
        end
    end

    get_sm_window():text(table.concat(out, '\n'))
end

restyle(get_sortie_window())
restyle(get_sm_window())

-- ---------------------------------------------------------------------------
-- Window positions, remembered per character
--
-- The Silmaril app sends its own positions every time it connects. A box you
-- dragged in game goes back to where you left it, unless the position set in
-- the app has changed since then; in that case the app's new position is used.
-- Saved in Silmaril\data\eb2_positions_<Name>.txt
-- ---------------------------------------------------------------------------
local WINDOWS = {
    party  = get_sm_window(),
    sortie = get_sortie_window(),
    npc    = get_npc_window(),
    result = get_result_window(),
}
-- Which boxes each app message moves
local MOVED_BY = {silmaril = {'party', 'npc', 'result'}, sortie = {'sortie'}}

local owner            -- character the saved positions belong to
local saved   = {}     -- saved[key] = {x, y, app_x, app_y}
local pending = {}     -- a moved box, waiting for it to stop moving
local warned  = false

local function positions_file()
    return windower.addon_path .. 'data/eb2_positions_' .. owner .. '.txt'
end

local function save_positions()
    local f = io.open(positions_file(), 'w')
    if not f then
        if not warned then print('Silmaril EB2 style: could not save window positions.') end
        warned = true
        return
    end
    for key, p in pairs(saved) do
        f:write(('%s %d %d %d %d\n'):format(key, p.x, p.y, p.app_x, p.app_y))
    end
    f:close()
end

-- Loads the current character's positions. False while nobody is logged in.
local function load_positions()
    local name = get_player_name()
    if not name or name == 'Unknown' then return false end
    if name == owner then return true end

    owner, saved, pending = name, {}, {}
    local f = io.open(positions_file(), 'r')
    if f then
        for line in f:lines() do
            local key, x, y, app_x, app_y = line:match('^(%a+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)')
            if key and WINDOWS[key] then
                saved[key] = {x = tonumber(x), y = tonumber(y), app_x = tonumber(app_x), app_y = tonumber(app_y)}
                WINDOWS[key]:pos(saved[key].x, saved[key].y)
            end
        end
        f:close()
    end
    return true
end

local function position(key)
    local x, y = WINDOWS[key]:pos()
    return math.floor(x + 0.5), math.floor(y + 0.5)
end

-- Saves boxes that were dragged; unless forced, only once they have stopped moving
local function check_positions(force)
    local changed = false
    for key, p in pairs(saved) do
        local x, y = position(key)
        if x == p.x and y == p.y then
            pending[key] = nil
        elseif force or (pending[key] and pending[key].x == x and pending[key].y == y) then
            p.x, p.y, pending[key] = x, y, nil
            changed = true
        else
            pending[key] = {x = x, y = y}
        end
    end
    if changed then save_positions() end
end

local app_message = addon_commands
function addon_commands(message)
    local keys = MOVED_BY[message[3]]
    if message[4] == 'command' then keys = nil end
    local ready = keys and load_positions()
    if ready then check_positions(true) end

    app_message(message)
    if not ready then return end

    local changed = false
    for _, key in ipairs(keys) do
        local x, y = position(key)
        local p = saved[key]
        if p and p.app_x == x and p.app_y == y then
            WINDOWS[key]:pos(p.x, p.y)
        else
            saved[key] = {x = x, y = y, app_x = x, app_y = y}
            changed = true
        end
    end
    if changed then save_positions() end
end

local draw_windows = update_display
function update_display()
    draw_windows()
    if load_positions() then check_positions() end
end
