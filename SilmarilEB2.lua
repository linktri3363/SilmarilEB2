_addon.name = 'SilmarilEB2'
_addon.author = 'Linktri'
_addon.version = '1.0'
_addon.commands = {'smeb2'}

--[[
    Puts the style hook back into Silmaril.lua when a Silmaril update has
    removed it, reloads Silmaril if it had to, then unloads itself.
    The look itself is in style.lua.
]]

local MARK   = '-- EB2 style hook'
local target = windower.addon_path .. '../Silmaril/Silmaril.lua'

local function say(msg) windower.add_to_chat(207, 'SilmarilEB2: ' .. msg) end

local function read(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local s = f:read('*a')
    f:close()
    return s
end

local function write(path, s)
    local f = io.open(path, 'wb')
    if not f then return false end
    local ok = f:write(s)
    f:close()
    return ok and true or false
end

local function run()
    local source = read(target)
    local hook = read(windower.addon_path .. 'hook.txt')
    if not source then return say('could not find Silmaril.lua.') end
    if not hook then return say('hook.txt is missing.') end
    if source:find(MARK, 1, true) then return say('style is already in place.') end

    -- Keep the untouched file, and stop if that copy fails
    if not write(target .. '.bak', source) then return say('could not write a backup, so nothing was changed.') end
    if not write(target, source .. '\r\n\r\n' .. hook) then return say('could not write Silmaril.lua.') end

    say('style restored, reloading Silmaril.')
    windower.send_command('lua reload silmaril')
end

run()
windower.send_command('wait 1; lua unload SilmarilEB2')
