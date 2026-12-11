-- Poputnyk bridge — UE4SS Lua prototype (Phase 1/2).
-- Installs to: Stalker2\Binaries\Win64\ue4ss\Mods\PoputnykBridge\Scripts\main.lua
-- Phase 1 TODO for Claude Code: discover the real classes/functions with UE4SS live view and
-- ue4ss-bridge, record them in docs/GAME_API_NOTES.md, then fill in the stubs below.

local TAG = "[Poputnyk] "
local function log(msg) print(TAG .. tostring(msg) .. "\n") end

local Companion = { npc = nil, order = "none" }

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
function Orders.fall_back()     log("order: fall_back (TODO)") end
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
-- Phase 1.4 hotkeys (run on the game thread)
-- Numpad, because UE4SS does not block game keys: F5/F8 are quicksave/quickload.
-- ---------------------------------------------------------------------------
local binds = {
    { Key.NUM_ONE, "follow" }, { Key.NUM_TWO, "hold" }, { Key.NUM_THREE, "take_cover" },
    { Key.NUM_FOUR, "attack_target" }, { Key.NUM_FIVE, "fall_back" },
}
for _, b in ipairs(binds) do
    RegisterKeyBind(b[1], function()
        ExecuteInGameThread(function()
            local ok, err = execute(b[2])
            if not ok then log("order failed: " .. b[2] .. " " .. tostring(err)) end
        end)
    end)
end

-- Phase 2.1: luasocket server on 127.0.0.1:47017 goes here (see docs/PROTOCOL.md).
-- Keep socket work non-blocking (settimeout(0)) and poll from a LoopAsync timer.

log("loaded (prototype, protocol v1). Hotkeys Numpad 1-5 are placeholders until Phase 1.4.")
