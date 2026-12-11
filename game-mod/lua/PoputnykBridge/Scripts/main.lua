-- Poputnyk bridge — UE4SS Lua prototype (Phase 1/2).
-- Installs to: Stalker2\Binaries\Win64\ue4ss\Mods\PoputnykBridge\Scripts\main.lua
-- Phase 1 TODO for Claude Code: discover the real classes/functions with UE4SS live view and
-- ue4ss-bridge, record them in docs/GAME_API_NOTES.md, then fill in the stubs below.

local TAG = "[Poputnyk] "
local function log(msg) print(TAG .. tostring(msg) .. "\n") end

local Companion = { npc = nil, order = "none" }
local Config = {}  -- filled from config.ini below

-- GSC developer console managers (CustomConsoleManagerAM, ...): see GAME_API_NOTES.md
local function console_manager(group)
    local mgr = FindFirstOf("CustomConsoleManager" .. group)
    if mgr and mgr:IsValid() then return mgr end
    return nil
end

-- Interim until Lua can find UIDs itself: [Companion] uid in config.ini.
local function companion_uid()
    local uid = tonumber((Config.Companion or {}).uid)
    if not uid then error("no [Companion] uid in config.ini") end
    return uid
end

-- ---------------------------------------------------------------------------
-- Stubs to implement once the game API is known (Phase 1.2)
-- ---------------------------------------------------------------------------
local function find_player()
    -- e.g. FindFirstOf("<PlayerCharacterClass>") — class name TBD, see GAME_API_NOTES.md
    return nil
end

local function pick_companion()
    -- Phase 1.3: nearest friendly stalker, or a spawned one.
    return nil
end

local Orders = {}
function Orders.follow()        log("order: follow (TODO)") end
function Orders.hold()          log("order: hold (TODO)") end
function Orders.take_cover()    log("order: take_cover (TODO)") end
function Orders.protect()       log("order: protect (TODO)") end
function Orders.attack_target() log("order: attack_target (TODO)") end
function Orders.fall_back()
    -- XAddMoveTo moved NPC 717 (verified 2026-12-11); XMoveToPlayer does nothing.
    local uid = companion_uid()
    local am = console_manager("AM")
    if not am then error("CustomConsoleManagerAM not found") end
    am:XAddMoveTo(uid)
    log("order: fall_back -> XAddMoveTo(" .. uid .. ")")
end
function Orders.hold_fire()     log("order: hold_fire (TODO)") end
function Orders.free_fire()     log("order: free_fire (TODO)") end

local function execute(action)
    local fn = Orders[action]
    if not fn then return false, "unknown_action" end
    if not Companion.npc then Companion.npc = pick_companion() end
    -- if not Companion.npc then return false, "no_companion" end  -- enable after 1.3
    local ok, err = pcall(fn)
    if ok then Companion.order = action end
    return ok, err
end

-- ---------------------------------------------------------------------------
-- Settings: PoputnykBridge\config.ini (all tunables live there, not in code)
-- ---------------------------------------------------------------------------
local function read_ini(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local ini, section = {}, nil
    for raw in f:lines() do
        local line = raw:gsub("%s*;.*$", "")
        local s = line:match("^%s*%[([^%]]+)%]")
        if s then
            section = s
            ini[s] = ini[s] or {}
        else
            local k, v = line:match("^%s*([%w_]+)%s*=%s*(%S+)")
            if k and section then ini[section][k] = v end
        end
    end
    f:close()
    return ini
end

local function load_config()
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    local candidates = {
        (src:match("^(.*)[/\\]Scripts[/\\][^/\\]+$") or "") .. "\\config.ini",
        "ue4ss\\Mods\\PoputnykBridge\\config.ini",  -- relative to Win64, the game's working dir
    }
    for _, path in ipairs(candidates) do
        local ini = read_ini(path)
        if ini then
            log("config: " .. path)
            return ini
        end
    end
    log("config.ini not found - hotkeys disabled")
    return {}
end

Config = load_config()

-- ---------------------------------------------------------------------------
-- Phase 1.4 hotkeys from [Keys] (run on the game thread)
-- ---------------------------------------------------------------------------
for action, key_name in pairs(Config.Keys or {}) do
    local key = Key[key_name]
    if not Orders[action] then
        log("config: unknown action '" .. action .. "' - skipped")
    elseif key == nil then
        log("config: unknown key '" .. key_name .. "' for " .. action .. " - skipped")
    else
        RegisterKeyBind(key, function()
            ExecuteInGameThread(function()
                local ok, err = execute(action)
                if not ok then log("order failed: " .. action .. " " .. tostring(err)) end
            end)
        end)
        log("hotkey " .. key_name .. " -> " .. action)
    end
end

-- ---------------------------------------------------------------------------
-- Dev console command (Phase 1 discovery): call a GSC console-manager function
-- directly, bypassing the console's own argument parsing (enums as numbers).
--   poputnyk_call <AM|AI2|VD|OP|AA|...> <Function> [args...]
--   e.g. poputnyk_call AM XMoveToPlayer 717 3
-- ---------------------------------------------------------------------------
local function parse_arg(a)
    if a == "true" then return true elseif a == "false" then return false end
    return tonumber(a) or a
end

RegisterConsoleCommandHandler("poputnyk_call", function(_, params, ar)
    local group, fn = params[1], params[2]
    if not group or not fn then
        ar:Log("usage: poputnyk_call <AM|AI2|VD|OP|AA|...> <Function> [args...]")
        return true
    end
    local mgr = console_manager(group)
    if not mgr then
        ar:Log("CustomConsoleManager" .. group .. " not found")
        return true
    end
    local args = {}
    for i = 3, #params do args[#args + 1] = parse_arg(params[i]) end
    local ok, err = pcall(function() return mgr[fn](mgr, table.unpack(args)) end)
    local msg = "call " .. group .. ":" .. fn .. "(" .. table.concat(params, " ", 3) .. ") -> "
        .. (ok and "ok" or ("error: " .. tostring(err)))
    log(msg)
    ar:Log(msg)
    return true
end)

-- ---------------------------------------------------------------------------
-- Dev console command (Phase 1 discovery): list NPCs near the player with the
-- GUID from CppMediator:GetGUID, to check it against XShowUnitAndSquadUIDs.
--   poputnyk_npcs [radius in metres, default 30]
-- ---------------------------------------------------------------------------
local UEHelpers = require("UEHelpers")

RegisterConsoleCommandHandler("poputnyk_npcs", function(_, params, ar)
    local radius = (tonumber(params[1]) or 30) * 100  -- UE units are cm
    local player = UEHelpers.GetPlayer()
    local med = StaticFindObject("/Script/Stalker2.Default__CppMediator")
    if not (player and player:IsValid() and med and med:IsValid()) then
        ar:Log("player or CppMediator not found")
        return true
    end
    local p = player:K2_GetActorLocation()
    local count = 0
    for _, npc in ipairs(FindAllOf("BP_AI_Human_C") or {}) do
        if npc:IsValid() then
            local l = npc:K2_GetActorLocation()
            local d = math.sqrt((l.X - p.X) ^ 2 + (l.Y - p.Y) ^ 2 + (l.Z - p.Z) ^ 2)
            if d <= radius then
                count = count + 1
                local ok, msg = pcall(function()
                    return string.format("npc guid=%s dist=%.0fm hp=%.2f alive=%s player=%s %s",
                        tostring(med:GetGUID(npc)), d / 100, npc:GetHP(), tostring(npc:IsAlive()),
                        tostring(npc:IsCurrentPlayer()), npc:GetFName():ToString())
                end)
                if not ok then msg = "npc error: " .. tostring(msg) end
                log(msg)
                ar:Log(msg)
            end
        end
    end
    ar:Log(count .. " npc(s) within " .. radius / 100 .. " m")
    return true
end)

-- Phase 2.1: luasocket server on 127.0.0.1:47017 goes here (see docs/PROTOCOL.md).
-- Keep socket work non-blocking (settimeout(0)) and poll from a LoopAsync timer.

log("loaded (prototype, protocol v1). Orders are placeholders until Phase 1.4.")
