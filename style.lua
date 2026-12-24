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
