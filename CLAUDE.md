# CLAUDE.md — Poputnyk (AI companion for S.T.A.L.K.E.R. 2)

Working name: **Poputnyk** (Ukrainian "попутник", fellow traveller). Do NOT call it
"Zone Companion" — that name belongs to an existing mod by Danyo123.

## What we are building
A rookie stalker companion NPC whose behaviour and speech are driven by a fully
local AI stack, running on the same PC as the game:

- **Ears:** push-to-talk mic → local speech-to-text (faster-whisper or NVIDIA Parakeet, CPU).
- **Brain:** small local LLM via `llama-server` (llama.cpp), picks one action from a
  fixed list and/or a short spoken line. Target: runs on 8 GB GPUs next to the game.
- **Voice:** local TTS on CPU (Pocket TTS for a cloned voice, Piper as fallback).
- **Body:** a UE4SS mod inside the game that reads game state and executes actions.

Read `docs/WORK_PACKAGE.md` for the phased plan and `docs/ARCHITECTURE.md` for the design.
Always work on the lowest unfinished phase. Do not skip Phase 0/1 gates.

## Golden rules
1. **Reflexes never wait for the LLM.** Combat orders ("cover", "follow", "hold",
   "fall back") go through the keyword fast path in `brain/src/poputnyk/intent.py`
   and are sent to the game immediately. The LLM only handles talk and slow decisions.
2. **The LLM can only choose actions from `shared/actions.yaml`.** Enforce with a JSON
   schema / GBNF grammar. Never execute free-form text as a command.
3. **The protocol in `docs/PROTOCOL.md` + `shared/protocol.schema.json` is the contract**
   between brain and game mod. Change both sides together and bump `protocol_version`.
4. **Everything local.** No cloud APIs, no telemetry. Bind sockets to 127.0.0.1 only.
5. **Respect other modders.** Do not copy, decompile or patch files from other mods
   (e.g. Danyo123's T.A.L.K.E.R./Zone Companion forbid modification without permission).
   Interop only via their public behaviour or with written permission.
   Danyo123 gave permission for parts of Zone Companion on 2026-12-11, with conditions
   (credit + link, no copy of the whole mod, no Donation Points/paid access, not MIT):
   **Decision 2026-12-11: we do not use his parts at all** (keeps donations possible): don't
   open his DLL or paks; see `docs/outreach/danyo123.md`.
   **T.A.L.K.E.R. voice experiments: allowed by Danyo123 (Nexus reply, 2026-12-12)**, as a
   separate side project outside this repo. Nothing from T.A.L.K.E.R. goes into Poputnyk;
   publishing anything from it needs his OK first. Voices of the game's voice actors (user
   decision 2026-12-14): fine for private use on our own PC; never distributed (no voice
   pack, no model files) without the actors' consent; never in Poputnyk releases.
6. **Game patches break hooks.** Every engine hook / signature lives in one place
   (`game-mod/*/signatures`) and logs clearly when not found, then disables itself
   instead of crashing.

## Repo layout
```
brain/        Python app: mic, STT, intent fast path, LLM client, TTS, socket client
game-mod/lua  UE4SS Lua prototype (Phase 1) — fastest iteration
game-mod/cpp  UE4SS C++ mod (Phase 2+) — final bridge
shared/       actions.yaml, protocol.schema.json (single source of truth)
tools/        packaging + dev helpers
packaging/    installer, Workshop VDF template
docs/         plan, architecture, protocol, release setup
.github/      CI + release pipelines (Nexus Mods, Steam Workshop)
```

## Dev environment
- Windows 10/11 is required for the game side. The brain also runs on Linux for tests.
- Python 3.11, managed with `uv`. Run tests: `cd brain && uv run pytest`.
- Lint: `uv run ruff check .` — keep CI green.
- Game: S.T.A.L.K.E.R. 2 patch 2.1.x + UE4SS (RE-UE4SS experimental + 2.1 signature fix).
- Use **ue4ss-bridge** (pip `ue4ss-bridge`) during development to inspect live objects
  and call functions from outside the game. Never ship it.

## Coding conventions
- Python: type hints, `asyncio`, small modules, pytest for everything not needing the game.
- Lua/C++: prefix log lines with `[Poputnyk]`. All tunables in an `.ini`, not hard-coded.
- Keep latency budgets in `docs/ARCHITECTURE.md` honest — measure, log, and report them.

## When you are unsure
Write the question into `docs/OPEN_QUESTIONS.md` with what you tried, and continue with
the next task that does not depend on it. Never guess engine function names — discover
them with UE4SS's live view / object dumper and record them in `docs/GAME_API_NOTES.md`.
