-- Poputnyk bridge — UE4SS Lua prototype (Phase 1/2).
-- Installs to: Stalker2\Binaries\Win64\ue4ss\Mods\PoputnykBridge\Scripts\main.lua
-- Phase 1 TODO for Claude Code: discover the real classes/functions with UE4SS live view and
-- ue4ss-bridge, record them in docs/GAME_API_NOTES.md, then fill in the stubs below.

local TAG = "[Poputnyk] "
local function log(msg) print(TAG .. tostring(msg) .. "\n") end

local Companion = { npc = nil, uid = nil, order = "none", halted = false }
local Config = {}  -- filled from config.ini below

-- GSC developer console managers (CustomConsoleManagerAM, ...): see GAME_API_NOTES.md
local function console_manager(group)
    local mgr = FindFirstOf("CustomConsoleManager" .. group)
    if mgr and mgr:IsValid() then return mgr end
    return nil
end

local UEHelpers = require("UEHelpers")

-- GSC's Blueprint function library; GetGUID(npc) is the NPC UID (GAME_API_NOTES.md)
local function mediator()
    local med = StaticFindObject("/Script/Stalker2.Default__CppMediator")
    if not (med and med:IsValid()) then error("CppMediator not found") end
    return med
end

local function get_player()
    local player = UEHelpers.GetPlayer()
    if not (player and player:IsValid()) then error("player not found") end
    return player
end

local function dist_m(a, b)
    local p, l = a:K2_GetActorLocation(), b:K2_GetActorLocation()
    return math.sqrt((l.X - p.X) ^ 2 + (l.Y - p.Y) ^ 2 + (l.Z - p.Z) ^ 2) / 100  -- UE units are cm
end

-- NPCs (BP_AI_Human_C) within radius_m metres of the player, nearest first.
local function npcs_near(radius_m)
    local player = get_player()
    local found = {}
    for _, npc in ipairs(FindAllOf("BP_AI_Human_C") or {}) do
        if npc:IsValid() then
            local d = dist_m(player, npc)
            if d <= radius_m then found[#found + 1] = { npc = npc, dist_m = d } end
        end
    end
    table.sort(found, function(a, b) return a.dist_m < b.dist_m end)
    return found
end

-- Loading a save (or the NPC going offline and back) replaces his actor: find him again by UID.
local function companion_uid()
    if not Companion.uid then error("no companion - press the take_along key next to a stalker") end
    if not (Companion.npc and Companion.npc:IsValid()) then
        Companion.npc = nil
        for _, npc in ipairs(FindAllOf("BP_AI_Human_C") or {}) do
            if npc:IsValid() and mediator():GetGUID(npc) == Companion.uid then
                Companion.npc = npc
                log("companion uid " .. Companion.uid .. " found again (" .. npc:GetFName():ToString() .. ")")
                break
            end
        end
        if not Companion.npc then error("companion uid " .. Companion.uid .. " not in the world") end
    end
    return Companion.uid
end

-- Follow halts the companion with XResetAI, meant to cancel his XAddMoveTo order. Neither
-- TogglePathFollowingComponent(false) nor SetSpeedMultiplier(0) stopped him (2026-12-11).
local function halt(uid)
    local am = console_manager("AM")
    if not am then error("CustomConsoleManagerAM not found") end
    am:XResetAI(uid)
    Companion.halted = true
end

-- Phase 1.3: the nearest living NPC within [Companion] take_along_radius becomes the companion.
-- Not yet checked: whether he is friendly (no reflected relation getter found so far).
local function take_along()
    local radius = tonumber((Config.Companion or {}).take_along_radius) or 5
    for _, e in ipairs(npcs_near(radius)) do
        if e.npc:IsAlive() and not e.npc:IsCurrentPlayer() then
            Companion.halted = false
            Companion.npc, Companion.uid, Companion.order = e.npc, mediator():GetGUID(e.npc), "none"
            log(string.format("companion: uid %d at %.0f m (%s)",
                Companion.uid, e.dist_m, e.npc:GetFName():ToString()))
            return
        end
    end
    log("take_along: no living NPC within " .. radius .. " m")
end
local Controls = { take_along = take_along }  -- player-side keys, not companion actions

-- XAddMoveTo: the NPC walks to the player once, then returns to his own routine
-- (verified 2026-12-11). XMoveToPlayer does nothing.
local function move_to_player(uid)
    local am = console_manager("AM")
    if not am then error("CustomConsoleManagerAM not found") end
    am:XAddMoveTo(uid)
end

local Orders = {}
function Orders.follow()
    -- The follow loop below re-sends XAddMoveTo while this order is active.
    log("order: follow (companion uid " .. companion_uid() .. ")")
end
function Orders.hold()          log("order: hold (TODO)") end
function Orders.take_cover()    log("order: take_cover (TODO)") end
function Orders.protect()       log("order: protect (TODO)") end
function Orders.attack_target() log("order: attack_target (TODO)") end
function Orders.fall_back()
    local uid = companion_uid()
    move_to_player(uid)
    log("order: fall_back -> XAddMoveTo(" .. uid .. ")")
end
function Orders.hold_fire()     log("order: hold_fire (TODO)") end
function Orders.free_fire()     log("order: free_fire (TODO)") end

local function execute(action)
    local fn = Orders[action]
    if not fn then return false, "unknown_action" end
    Companion.halted = false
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
    local run
    if Orders[action] then
        run = function() return execute(action) end
    elseif Controls[action] then
        run = function() return pcall(Controls[action]) end
    end
    if not run then
        log("config: unknown action '" .. action .. "' - skipped")
    elseif key == nil then
        log("config: unknown key '" .. key_name .. "' for " .. action .. " - skipped")
    else
        RegisterKeyBind(key, function()
            ExecuteInGameThread(function()
                local ok, err = run()
                if not ok then log("failed: " .. action .. " " .. tostring(err)) end
            end)
        end)
        log("hotkey " .. key_name .. " -> " .. action)
    end
end

-- ---------------------------------------------------------------------------
-- Follow: while the order is "follow", halt the companion within stop_distance
-- (XAddMoveTo walks him right into the player), and re-send XAddMoveTo when he is
-- further than follow_distance and halted or not already heading to the player
-- (each re-send makes him stop and re-plan). Any other order stops following.
-- ---------------------------------------------------------------------------
local stop_distance = tonumber((Config.Companion or {}).stop_distance) or 3
local follow_distance = tonumber((Config.Companion or {}).follow_distance) or 10
local follow_interval = tonumber((Config.Companion or {}).follow_interval_ms) or 250
-- After a re-send he needs time to plan and start moving; re-sending sooner restarts him.
local resend_ticks = math.ceil((tonumber((Config.Companion or {}).resend_wait_ms) or 3000) / follow_interval)
local wait_ticks = 0
local tick_pending = false  -- while the game thread is busy (loading), don't queue more ticks
local lost_logged = false

-- Approach speed (m/s, negative = gap growing) from the change in distance since the last
-- tick. Not GetVelocity(): it reads 0 while an NPC runs (2026-12-11).
local last_d = nil
local fighting = false

LoopAsync(follow_interval, function()
    if wait_ticks > 0 then wait_ticks = wait_ticks - 1 end
    if Companion.order == "follow" and not tick_pending then
        tick_pending = true
        ExecuteInGameThread(function()
            tick_pending = false
            local ok, err = pcall(function()
                local uid = companion_uid()
                local player = get_player()
                local d = dist_m(player, Companion.npc)
                local v = last_d and (last_d - d) / (follow_interval / 1000) or 0
                last_d = d
                -- While he fights, leave him alone: re-sends pull him out of the fight and
                -- XResetAI would end it. Agent:IsInThreat() is true in combat (2026-12-11).
                if Companion.npc:IsInThreat() ~= fighting then
                    fighting = not fighting
                    log(fighting and "follow: he is fighting - paused" or "follow: fight over - following again")
                end
                if fighting then return end
                if d <= stop_distance then
                    if not Companion.halted then
                        halt(uid)
                        log(string.format("follow: %.1f m away -> halted", d))
                    end
                elseif d > follow_distance then
                    if wait_ticks == 0 and (Companion.halted or v < 0.5) then
                        Companion.halted = false
                        move_to_player(uid)
                        wait_ticks = resend_ticks
                        log(string.format("follow: %.0f m away, approaching at %.1f m/s -> XAddMoveTo(%d)",
                            d, v, uid))
                    end
                end
            end)
            if not ok then last_d = nil end
            if ok then
                lost_logged = false
            elseif Companion.uid then
                -- Lost (loading, out of range): keep following, he is found again by UID.
                if not lost_logged then log("follow: waiting - " .. tostring(err)) end
                lost_logged = true
            else
                Companion.order = "none"
                log("follow stopped: " .. tostring(err))
            end
        end)
    end
    return false  -- keep looping
end)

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
    local ok, ret = pcall(function() return mgr[fn](mgr, table.unpack(args)) end)
    local msg = "call " .. group .. ":" .. fn .. "(" .. table.concat(params, " ", 3) .. ") -> "
        .. (ok and ("ok" .. (ret ~= nil and (" = " .. tostring(ret)) or "")) or ("error: " .. tostring(ret)))
    log(msg)
    ar:Log(msg)
    return true
end)

-- ---------------------------------------------------------------------------
-- Dev console command (Phase 1 discovery): call a function on the companion actor.
-- Untested game functions can crash the game: try one at a time, quicksave first.
--   poputnyk_comp <Function> [args...]   e.g. poputnyk_comp IsInThreat
-- ---------------------------------------------------------------------------
RegisterConsoleCommandHandler("poputnyk_comp", function(_, params, ar)
    local fn = params[1]
    if not fn then
        ar:Log("usage: poputnyk_comp <Function> [args...]")
        return true
    end
    local args = {}
    for i = 2, #params do args[#args + 1] = parse_arg(params[i]) end
    local ok, ret = pcall(function()
        companion_uid()
        return Companion.npc[fn](Companion.npc, table.unpack(args))
    end)
    local msg = "comp " .. tostring(Companion.uid) .. ":" .. fn .. "(" .. table.concat(params, " ", 2) .. ") -> "
        .. (ok and ("ok" .. (ret ~= nil and (" = " .. tostring(ret)) or "")) or ("error: " .. tostring(ret)))
    log(msg)
    ar:Log(msg)
    return true
end)

-- ---------------------------------------------------------------------------
-- Dev console command (Phase 1 discovery): list NPCs near the player with the
-- GUID from CppMediator:GetGUID, to check it against XShowUnitAndSquadUIDs.
--   poputnyk_npcs [radius in metres, default 30]
-- ---------------------------------------------------------------------------
RegisterConsoleCommandHandler("poputnyk_npcs", function(_, params, ar)
    local radius = tonumber(params[1]) or 30
    local ok, found = pcall(npcs_near, radius)
    if not ok then
        ar:Log(tostring(found))
        return true
    end
    -- Not GetFocusedEnemy(player): it crashed the game (access violation, 2026-12-11).
    local ok1, head = pcall(function()
        return "player guid=" .. tostring(mediator():GetGUID(get_player()))
    end)
    if not ok1 then head = "player error: " .. tostring(head) end
    log(head)
    ar:Log(head)
    for _, e in ipairs(found) do
        local npc = e.npc
        local ok2, msg = pcall(function()
            return string.format("npc guid=%s dist=%.0fm hp=%.2f alive=%s player=%s %s",
                tostring(mediator():GetGUID(npc)), e.dist_m, npc:GetHP(), tostring(npc:IsAlive()),
                tostring(npc:IsCurrentPlayer()), npc:GetFName():ToString())
        end)
        if not ok2 then msg = "npc error: " .. tostring(msg) end
        log(msg)
        ar:Log(msg)
    end
    ar:Log(#found .. " npc(s) within " .. radius .. " m")
    return true
end)

-- Phase 2.1: luasocket server on 127.0.0.1:47017 goes here (see docs/PROTOCOL.md).
-- Keep socket work non-blocking (settimeout(0)) and poll from a LoopAsync timer.

log("loaded (prototype, protocol v1). Orders are placeholders until Phase 1.4.")
