# Open questions
- Can a Workshop item updated via SteamCMD (not Zone Kit) be loaded by the game? (see RELEASE.md)
- ~~Does Danyo123 allow an external interface for Zone Companion?~~ Answered 2026-12-11: parts may
  be used with conditions, see `docs/outreach/danyo123.md`.
- Which NPC orders are exposed to Blueprints/UE4SS (follow, move-to, cover, attack)?
- Raon-1 nano: needs KRAFTON's llama.cpp fork — worth shipping a custom llama-server build?
- `ue4ss-bridge` (named in CLAUDE.md as a pip package for live inspection) could not be found
  on PyPI or by web search (2026-12-10). Is it published under another name / only on GitHub?
  Until then Phase 1.2 uses UE4SS's own Live View and Dumpers tabs (see PHASE1_CHECKLIST.md).
- ~~How does Lua get a nearby NPC's UID?~~ Answered 2026-12-11: `CppMediator:GetGUID(npc)`,
  see GAME_API_NOTES.md.
- Do the `X*` console commands work in the shipping build, and does `XMoveToPlayer` make an NPC
  follow or only walk to the player once?
- The Home key (hold) did not stop follow (2026-12-11, game streamed via Moonlight): the log has
  no "order: hold" line, so the key press never reached the mod (the hold order itself would end
  follow). No other UE4SS mod binds Home. A second try at 19:34 worked ("order: hold", follow
  stopped), so presses get lost now and then (Moonlight? console open?). Watch for it.
- After a quickload 717 ignores `XAddMoveTo` (speed 0, even when picked fresh with F7 at 1 m;
  before the quickload the same command worked). Stuck orders in his saved AI state, or a
  scripted state? `XResetAI 717` then `XAddMoveTo 717` by hand: both "ok", he still does not
  move (19:36). Next: does another NPC react (717-specific or global)? Does 717 react in a save
  from before any orders were sent?
- Final mod loader: UE4SS C++ mod (current plan) or a native plugin via **Ultimate ASI Loader**
  (github.com/ThirteenAG/Ultimate-ASI-Loader, MIT; Danyo123's mods use it, per the user,
  2026-12-12)? The ASI loader only injects a DLL; it gives no Unreal reflection (finding
  objects, calling UFunctions, hooks), which we would have to build ourselves (generated SDK,
  e.g. Dumper-7, plus pattern scans kept up to date per patch). Gain: no UE4SS for players,
  one DLL to ship, its crash dumps. Decision: keep UE4SS for Phase 1 discovery (Lua, live
  view, hot reload); decide at Phase 2 (C++ bridge) or 7.2 (installer) at the latest.
