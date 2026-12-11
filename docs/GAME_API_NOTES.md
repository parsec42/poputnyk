# Game API notes (fill in during Phase 1)
Record every class, function, property and signature you discover, with game patch, UE4SS
version and date. Format: `Name — what it does — how found — verified on <patch>`.

## Versions
- Game patch: 2.1.x, Steam build id 26123434 (`Stalker2-Win64-Shipping.exe` dated 2026-10-29),
  test PC heliod (Windows 11 Pro, RTX 3090) — seen 2026-12-11.
- UE4SS build: v3.0.1 Beta, git SHA 1ba38db4, from iDek9x's package (Nexus 2810, v2.1.0),
  installed with Vortex. Log shows `GUObjectArray address` → signatures OK on this build.
- Built-in dump hotkeys (UE4SS `Mods/Keybinds`): Ctrl+J object dump, Ctrl+H C++ headers,
  Ctrl+Num7 all actors, Ctrl+Num9 UHT headers. Lua equivalents: `DumpAllObjects()`,
  `GenerateSDK()`, `DumpAllActors()`.
- Game keys to avoid for our binds (UE4SS does not swallow keys): F5 quicksave, F8 quickload,
  numpad (moves the camera, tested 2026-12-11).
- UE4SS Lua is 5.4; `UE4SS-settings.ini` `HotReloadKey = R` (Ctrl+R reloads all Lua mods).

## Player
## NPC / companion
## AI controller / orders
## World state (area, weather, emission, time)
## Events worth hooking
