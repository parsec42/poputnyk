# Open questions
- Can a Workshop item updated via SteamCMD (not Zone Kit) be loaded by the game? (see RELEASE.md)
- ~~Does Danyo123 allow an external interface for Zone Companion?~~ Answered 2026-12-11: parts may
  be used with conditions, see `docs/outreach/danyo123.md`.
- Which NPC orders are exposed to Blueprints/UE4SS (follow, move-to, cover, attack)?
- Raon-1 nano: needs KRAFTON's llama.cpp fork — worth shipping a custom llama-server build?
- `ue4ss-bridge` (named in CLAUDE.md as a pip package for live inspection) could not be found
  on PyPI or by web search (2026-12-10). Is it published under another name / only on GitHub?
  Until then Phase 1.2 uses UE4SS's own Live View and Dumpers tabs (see PHASE1_CHECKLIST.md).
- How does Lua get a nearby NPC's UID (needed by `XMoveToPlayer` etc.)? Not reflected on
  `Obj`. Ideas: `DialogFolderInfo:MemberUID` when the player talks to the NPC ("recruit by
  talking"), hit/damage args, or a native read in the C++ mod (Phase 2). See GAME_API_NOTES.md.
- Do the `X*` console commands work in the shipping build, and does `XMoveToPlayer` make an NPC
  follow or only walk to the player once?
