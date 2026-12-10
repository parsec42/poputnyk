# Poputnyk — a local-AI companion for S.T.A.L.K.E.R. 2

A rookie stalker who walks the Zone with you, takes voice orders ("take cover", "folge mir"),
talks about what is happening around you, and slowly learns the Zone — all running locally on
your PC. No cloud, no account.

**Status:** pre-alpha skeleton. See `docs/WORK_PACKAGE.md` for the plan.

## Start working with Claude Code
1. Unzip, `cd poputnyk`, `git init && git add . && git commit -m "skeleton"`, push to GitHub.
2. Open Claude Code in the folder. It reads `CLAUDE.md` automatically.
3. First prompt suggestion:
   > Read CLAUDE.md and docs/WORK_PACKAGE.md. Do Phase 0, then plan Phase 1 step by step and
   > tell me what you need me to do in the game.
4. Brain tests: `cd brain && uv sync --extra dev && uv run pytest`
5. Try the fast path: `uv run poputnyk match "cover me, I'm reloading"`

## Docs
| File | What |
|---|---|
| `CLAUDE.md` | Rules and context for Claude Code |
| `docs/WORK_PACKAGE.md` | Phases 0–7 with tasks and acceptance gates |
| `docs/ARCHITECTURE.md` | Design, latency and VRAM budgets, reference projects |
| `docs/PROTOCOL.md` | Brain ↔ game mod message format |
| `docs/RELEASE.md` | Nexus Mods, Steam Workshop and code-signing setup |
| `shared/actions.yaml` | Everything the companion may do (EN + DE phrases) |

## Requirements (players, target)
S.T.A.L.K.E.R. 2 patch 2.1+, UE4SS for Stalker 2, Windows 10/11, GPU with ≥ 8 GB VRAM recommended.
