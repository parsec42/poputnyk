# Game mod

## lua/ — prototype (Phase 1–2)
Copy `lua/PoputnykBridge` to `Stalker2\Binaries\Win64\ue4ss\Mods\` and add an `enabled.txt`
(or list it in `mods.txt`). Fast to iterate: UE4SS can hot-reload Lua mods.

## cpp/ — final bridge (Phase 2.2+)
A UE4SS C++ mod (`main.dll` + `dlls/` layout, recognised by the Stalker 2 Vortex extension).
Responsibilities: socket thread on 127.0.0.1:47017, game-thread command queue, state snapshot,
event hooks. Every signature/hook in `cpp/signatures/` with a clear log + self-disable on miss.

Build notes for Claude Code:
- Start from the RE-UE4SS C++ mod template (xmake). Building needs the UEPseudo submodule,
  which requires a GitHub account linked to an Epic Games account. In CI, provide access with
  the `UEPSEUDO_TOKEN` secret (a fine-grained token of a linked account); without it the CI
  job skips the C++ build and only builds the brain.
- Target the UE4SS build the community uses on game patch 2.1.x
  (RE-UE4SS experimental + the 2.1 signature fix). Record exact versions in GAME_API_NOTES.md.

## Paks (optional)
If we need new assets (talk animation, custom NPC blueprint, Wwise events) they are built in
Zone Kit and shipped as a pak under `Stalker2\Content\Paks\~mods\Poputnyk\`.
Note: Zone Kit is blocked in Germany, Brazil, Australia, South Korea (age rating); Austria is fine.
