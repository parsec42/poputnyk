# Phase 1 checklist — step by step

Goal of Phase 1: one NPC obeys hotkeys. No AI yet. You (Thomas) work on Windows in the game;
Claude Code works on the files you bring back. Each step says what to send back (**→ send**).

Paths below assume Steam. Find yours: Steam → right-click S.T.A.L.K.E.R. 2 → Manage →
Browse local files. Call that folder `<GAME>`. UE4SS lives in `<GAME>\Stalker2\Binaries\Win64`
(Game Pass installs use a different folder — tell Claude if that is your case).

---

## Step A — Install UE4SS for patch 2.1 (Windows)
Patch 2.1 changed the game exe, so the stock UE4SS no longer starts. Pick **one** of these
community packages (Nexus, not verified by us — back up anything you overwrite):

| Option | What | Link |
|---|---|---|
| A1 (simplest) | Full UE4SS package for 2.1, extract into `Win64` | nexusmods.com/stalker2heartofchornobyl/mods/3096 |
| A2 | UE4SS 3.0.1 (the one that worked on 2.0.6) + signature-only fix by Danyo123 | nexusmods.com/stalker2heartofchornobyl/mods/3095 |
| A3 | iDek9x's UE4SS package for 2.1.0 | nexusmods.com/stalker2heartofchornobyl/mods/2810 |

1. [ ] If you already have UE4SS mods, back up `ue4ss\Mods\mods.txt` (the packages replace it).
2. [ ] Extract the package into `<GAME>\Stalker2\Binaries\Win64`.
3. [ ] Turn on the developer window: in `ue4ss\UE4SS-settings.ini` set
       `ConsoleEnabled = 1`, `GuiConsoleEnabled = 1`, `GuiConsoleVisible = 1`.
       If the game crashes or the window stays black, try `GraphicsAPI = dx11`.
4. [ ] Start the game and load a save. A second UE4SS window should open.
5. [ ] Open `ue4ss\UE4SS.log`. Good: a line with the `GUObjectArray` address, no line
       repeating endlessly. Bad: the same lines repeating → wrong package for your game version.

**→ send:** game version (bottom corner of the main menu), store (Steam/GOG/Game Pass),
which option (A1/A2/A3) and its version, and `UE4SS.log`.

## Step B — Install the Poputnyk Lua mod (task 1.1)
1. [ ] Get the repo on Windows: github.com/parsec42/poputnyk → Code → Download ZIP (or `git clone`).
2. [ ] Copy `game-mod\lua\PoputnykBridge` to `<GAME>\Stalker2\Binaries\Win64\ue4ss\Mods\`.
3. [ ] Create an empty file `enabled.txt` inside `Mods\PoputnykBridge\`.
4. [ ] Start the game, load a save. `UE4SS.log` must contain
       `[Poputnyk] loaded (prototype, protocol v1)`.
5. [ ] Press Ins, Home, Page Up, Del, End. Each one must log `[Poputnyk] order: ... (TODO)`.
       Keys are set in `PoputnykBridge\config.ini`. UE4SS does not block game keys, so if one
       of them does something in the game, change it there (F8 = quickload, numpad = camera).
       (The NPC does nothing yet — that is expected.)

**→ send:** `UE4SS.log`. Task 1.1 is done when steps 4 and 5 show up.

## Step C — Dump the game's classes (task 1.2)
This is the main job of Phase 1: Claude cannot guess engine names, it needs these dumps.
1. [ ] Load a save in a place with friendly stalkers nearby (e.g. a hub like Zalissya),
       stand next to one. Do it in the loaded world, not the main menu.
2. [ ] Either press the UE4SS hotkeys (no UE4SS window needed): **Ctrl+J** object dump,
       **Ctrl+H** C++ headers, **Ctrl+Num7** all actors — or in the UE4SS window → **Dumpers** tab, click:
   - [ ] *Dump objects & properties* → `UE4SS_ObjectDump.txt`
   - [ ] *Generate Lua types* → `ue4ss\Mods\shared\types\`
   - [ ] *Generate CXX headers* → `CXXHeaderDump\` (needed later for the C++ mod)
3. [ ] Optional but helpful: in the **Live View** tab, search for and note what you see for
       `PlayerCharacter`, `NPC`, `AIController`, `Companion`, `Squad`, `Cover`, `Follow`,
       `Weather`, `Emission`. Screenshots are fine.
4. [ ] Hand the files over (they can be hundreds of MB):
   - zip `UE4SS.log`, `UE4SS_ObjectDump.txt`, `Mods\shared\types\` and `CXXHeaderDump\`
   - put the zip in your Nextcloud folder, **or** leave it on the Windows drive and, back on
     Linux, mount *Windows-SSD* in Dolphin and tell Claude the path.

**→ send:** the zip path. These dumps are game data: they stay outside the repo
(`~/Documents/projects/poputnyk-dumps/`), never committed to the public GitHub.

## Step D — Claude analyses (no game needed)
Claude searches the dumps for the player pawn, NPC class, AI controller and anything that
drives follow / move-to / cover / attack, records each finding in `docs/GAME_API_NOTES.md`,
and fills in `find_player`, `pick_companion` and the `Orders` in `main.lua`.
You may get a short list of things to try in Live View if the dump alone is not enough.

## Step E — Test rounds (tasks 1.3–1.6)
Each round: update `Mods\PoputnykBridge` from the repo, start the game, test, send `UE4SS.log`
plus a sentence about what the NPC did. (UE4SS hot reload, Ctrl+R, works in the dev
setup with only UE4SS; it crashed with MagazinesRechambered/Zone Companion installed.)
To watch the log from another PC over SSH (Windows OpenSSH on the game PC):
`tools/ue4ss-log.sh [-p] <ssh-host>` follows it live, also across game restarts; `-p` shows
only our mod's lines and hot reloads.

| Task | Test |
|---|---|
| 1.3 | Log names the chosen companion when you press any hotkey near a friendly stalker |
| 1.4 | Ins follow, Home hold, Page Up take cover, Del attack your target, End fall back — each visibly works |
| 1.5 | Save, reload, fast travel — companion still answers (or we write down why not) |
| 1.6 | Every 2 s the log shows a state JSON (positions, health, area, hostiles, weather, time) |

## Gate 1
- [ ] 15 minutes of normal play: all five orders work reliably, state JSON looks sane.
      Note anything odd (NPC stuck, wrong target, log errors) and send the log.

When Gate 1 passes, Phase 2 starts (the socket bridge between the game and the brain).
