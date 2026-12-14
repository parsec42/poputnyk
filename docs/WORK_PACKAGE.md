# Work package — Poputnyk

Each phase ends with a **gate**: acceptance criteria that must pass before the next phase
starts. Tick boxes as you go. Thomas is the human tester for anything in-game.

---

## Phase 0 — Groundwork (no game code yet)
- [x] 0.1 Initialise git repo, push to GitHub — public: github.com/parsec42/poputnyk (2026-12-10).
- [x] 0.2 Choose licence — MIT, copyright "Poputnyk contributors" (2026-12-10).
- [x] 0.3 Make CI (`.github/workflows/ci.yml`) green on the skeleton.
- [x] 0.4 Draft a polite message to Danyo123 (Nexus) asking whether Zone Companion could
      expose an interface (file, socket or Lua global) for external orders. Save draft in
      `docs/outreach/danyo123.md`. Thomas sends it. If yes → Phase 1 may use it as the body.
- [x] 0.5 Create `docs/GAME_API_NOTES.md` and `docs/OPEN_QUESTIONS.md`.

**Gate 0:** repo exists, CI green, outreach drafted. — **passed 2026-12-10**

---

## Phase 1 — Body: an NPC that obeys hotkeys (UE4SS Lua prototype)
Goal: prove we can control one NPC. No AI yet. Step-by-step for the tester: `docs/PHASE1_CHECKLIST.md`.
- [x] 1.1 Install UE4SS dev build in the game; confirm `[Poputnyk] loaded` in UE4SS.log. (2026-12-11, heliod)
- [ ] 1.2 With UE4SS live view / object dump + ue4ss-bridge, find: player pawn, NPC
      character class, AI controller, and whatever drives "follow", "move to", "take cover",
      "attack target". Record every finding in `docs/GAME_API_NOTES.md`.
- [ ] 1.3 Spawn or pick one companion NPC (start with a nearby friendly stalker).
      In progress: `take_along` key (default F7; Page Down is used by the ZoneTranslator Workshop mod) picks the nearest living NPC within
      `[Companion] take_along_radius`; UID via `CppMediator:GetGUID`. Friendliness not checked yet.
      Follow (Ins) works as a leash (XAddMoveTo + XResetAI, 2026-12-11); fall_back works.
- [ ] 1.4 Hotkeys from `PoputnykBridge/config.ini`, defaults Ins (follow), Home (hold/guard
      here), Page Up (take cover), Del (attack my target), End (fall back to me). Each logs and
      visibly works. UE4SS does not block game keys, so they must be keys the game ignores:
      F/H/C/A/X, F5/F8 (quicksave/quickload) and the numpad (camera) are all taken.
- [ ] 1.5 Companion survives save/load and fast travel (or document why not yet).
- [ ] 1.6 Game-state snapshot function: player position/health, companion position/health,
      current area name, nearby hostiles (count, distance, type), weather/emission flag,
      time of day. Dump as JSON to log every 2 s.

**Gate 1A (control):** Thomas plays 15 min, all five orders work reliably, state JSON looks sane.

### Phase 1B — Tactical base (mandatory before Phase 2; user decision 2026-12-11)
A stalker companion, not a goofball the first boar kills. Everything here is reflex-level:
it runs in the mod without the LLM (golden rule 1); later the LLM may only set the overall
attitude ("careful", "snipe from the hill"). Approach: steer the game's own AI (its pathing,
cover use, anomaly avoidance) with goals instead of re-implementing it. Tactics tables
(mutant reactions, weapon roles, distances) live in a data file, not in code. Draft
behaviours: `docs/TACTICS.md`. Engine findings: GAME_API_NOTES "Navigation, cover, tactics".
- [ ] 1.7 Low-profile default behaviour (user requirement, 2026-12-11): while following he
      sneaks when the player sneaks, keeps a low profile, and only engages when the player
      engages or is shot at. Needs, each to be found and tested: player crouching
      (`Obj:IsCrouching`, hooks `PC:OnCrouchPressed/Released`); making him crouch
      (`OP:XNpcSetStateTag` Crouch 1024? ShouldSprint had no effect); keeping him from
      engaging on his own (per-NPC relations via `AI2:XSetRelation`, quest behaviour Pacifist,
      `AM:XOverrideCombatTacticsInRadius`?); noticing that the player shoots or is hit
      (damage data carries `DamageDealerUID`). Builds on `hold_fire`/`free_fire`/`protect`.
- [ ] 1.8 Prerequisites, each found and tested: move him to **any point** (today only to the
      player), with a stance (walk/run/crouch); make him aim at a point/target; read the
      game's cover database; read his weapon type; list nearby enemies with type (human,
      zombie, each mutant class).
- [ ] 1.9 Mirror the player: crouches when the player crouches, aims in the player's
      direction when the player walks aiming, takes cover near the player's cover.
- [ ] 1.10 Anomalies: never walks into one (check what the native pathing already avoids,
      especially on our move orders).
- [ ] 1.11 Threat response by enemy type: humans/zombies → cover first; per mutant class its
      own reaction (draft table in `docs/TACTICS.md`), e.g. snorks/bloodsuckers → high ground
      (car roof, building). Car roofs are probably not reachable for NPCs; find out, fall back
      to reachable high ground or a doorway/corridor.
- [ ] 1.12 Weapon roles: shotgun → assault by bounding cover to cover; assault rifle →
      mid-range cover, suppressive fire; sniper rifle → stay far back, pick targets off.
- [ ] 1.13 Terrain awareness: underground, buildings, forest, swamp (area/level name, indoor
      flag) feeding the choices above.
- [ ] 1.14 Dynamic cover search: from the game's cover database if readable, else our own
      (line-of-sight checks from the enemy positions).

**Gate 1B:** with each weapon class he fights humans sensibly from cover; against a boar,
a dog pack, a snork and a bloodsucker he reacts as the table says; he sneaks when the
player sneaks, engages only when the player does or is shot at, and never dies to an anomaly.

---

## Phase 2 — Bridge: game ↔ outside world
- [ ] 2.1 Implement the protocol (`docs/PROTOCOL.md`): localhost TCP, newline-delimited JSON.
      Start in Lua (luasocket in `ue4ss/Mods/shared`) for speed of iteration.
- [ ] 2.2 Port the bridge to a UE4SS C++ mod (`game-mod/cpp`) with a background socket
      thread and a game-thread command queue. Lua version stays as a fallback.
- [ ] 2.3 `brain` CLI test client: `uv run poputnyk send follow` moves the NPC.
- [ ] 2.4 State stream to brain at 2 Hz + immediate events (shot fired, hit, enemy
      spotted, emission warning, companion downed).
- [ ] 2.5 Hook/signature failure → log + disable, never crash (test by renaming a signature).

**Gate 2:** round trip command → NPC moves in < 100 ms; state stream stable for 30 min.

---

## Phase 3 — Ears + reflexes (voice commands, no LLM)
- [ ] 3.1 Push-to-talk (configurable key, default Left Alt — check it doesn't clash in-game;
      fallback Caps Lock) with global hotkey while the game has focus.
- [ ] 3.2 STT backend interface with two implementations: faster-whisper (small/base, CPU,
      int8) and Parakeet TDT 0.6B v3. Pick via config. German + English.
- [ ] 3.3 `intent.py` keyword/fuzzy fast path for the action list in EN + DE
      ("cover me", "in Deckung", "folge mir", "bleib hier", ...). Unit tests for each.
- [ ] 3.4 Latency logging: key release → transcript → command sent.

**Gate 3:** voice "take cover" → NPC moves in < 800 ms on Thomas's PC, ≥ 95 % correct on a
test list of 50 spoken commands.

---

## Phase 4 — Brain (local LLM)
- [ ] 4.1 Bundle/launch `llama-server` as a child process; OpenAI-compatible client.
- [ ] 4.2 Model shortlist + benchmark script `tools/bench_models.py` (latency, VRAM, JSON
      validity, in-character quality). Candidates: Qwen 3/3.5 ~2–4B, Llama 3.2 3B,
      Mistral-NeMo-Minitron 2B, Raon-1 nano (needs KRAFTON llama.cpp fork — test separately).
- [ ] 4.3 Output contract: `{"say": str|null, "action": <enum from actions.yaml>|null,
      "target": str|null}` enforced via GBNF / json_schema. Invalid output → no action.
- [ ] 4.4 Prompt = character sheet + compact state summary + recent events + memory
      snippets. Hard token budget (≤ 1,200 prompt tokens). Keep a stable prefix for KV cache.
- [ ] 4.5 Proactive speech: event-driven triggers (emission warning, new area, long silence,
      player low health) with cooldowns so he does not chatter.

**Gate 4:** free conversation works; LLM never emits an action outside the list in 500
fuzzed prompts; median reply start < 1.5 s on an 8 GB GPU with the game running.

---

## Phase 5 — Voice
- [ ] 5.1 TTS interface; Pocket TTS (voice cloned from a 5–10 s sample Thomas records or
      licenses — never clone a real person without consent), Piper fallback.
      Candidate to test too: Supertonic 3 (Supertone Inc., OpenRAIL-M, ONNX on CPU, speaks
      uk/ru/en/de/fr/pl; licence forbids impersonating people without consent).
- [ ] 5.2 Sentence streaming: speak sentence 1 while sentence 2 is generated.
- [ ] 5.3 Audio plays positionally if the game API allows; otherwise plain playback with a
      radio/PDA filter so it fits the Zone.
- [ ] 5.4 Interrupt: pressing push-to-talk stops current speech.
- [ ] 5.5 The voice must fit the Zone (user, 2026-12-12: T.A.L.K.E.R.'s voices do not): a
      blind listening test of candidate local models/voices against game dialogue; the user
      picks. Not by cloning the game's voice actors from game audio (real people, no consent).

**Gate 5:** full loop speech → reply audio starts < 2 s median, and the user rates the voice
as fitting the Zone.

---

## Phase 6 — Rookie who grows (knowledge + memory)
- [ ] 6.1 Files in `brain/data/character/`: `character.yaml` (fixed sheet), `knowledge_start.yaml`,
      `lore_locked.yaml` (each entry has an unlock condition), `actions.yaml` link.
- [ ] 6.2 Journal: per-save memory file (events, places visited together, trust/mood values).
      Keyed to the game save so loading an old save restores the old memory.
- [ ] 6.3 Retrieval: small local embedding model or BM25; top-k snippets into the prompt.
- [ ] 6.4 Unlock engine: area visited, emission survived, faction met, N days together.

**Gate 6:** after visiting a new area he talks about it later; on a fresh save he doesn't.

---

## Phase 7 — Packaging + release
- [ ] 7.1 Nuitka one-file `Poputnyk.exe` (brain); models downloaded on first launch with
      checksum verification into `%LOCALAPPDATA%\Poputnyk\models`.
- [ ] 7.2 Inno Setup installer: finds the game folder, checks UE4SS, installs mod files,
      installs brain, creates start-menu entry. Uninstaller removes everything.
- [ ] 7.3 Signing via SignPath Foundation (OSS) — see `docs/RELEASE.md`.
- [ ] 7.4 Release pipeline green: GitHub Release + Nexus upload + (optional) Workshop.
- [ ] 7.5 Nexus page text, screenshots, VirusTotal link per release, AI disclosure tags.

**Gate 7:** a clean Windows VM goes from download to talking companion in < 10 minutes.
