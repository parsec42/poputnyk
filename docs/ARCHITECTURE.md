# Architecture

```
 ┌────────────── Poputnyk.exe (brain, Python) ───────────────┐        ┌──── Stalker2 process ────┐
 │                                                            │        │                          │
 │  Mic ─► PTT ─► STT (CPU) ─► intent fast path ──────────────┼─cmd──► │  UE4SS mod (Lua → C++)   │
 │                                 │ no match                 │        │   • command queue         │
 │                                 ▼                          │        │   • executes on game      │
 │                     LLM (llama-server, GPU) ───────────────┼─cmd──► │     thread                │
 │                         ▲          │ "say"                 │        │   • companion behaviour   │
 │   state summary ────────┘          ▼                       │        │                           │
 │   + memory/lore             TTS (CPU) ─► speakers          │ ◄─state│   • state snapshot 2 Hz   │
 │                                                            │ ◄event │   • events (immediate)    │
 └────────────────────────────────────────────────────────────┘        └──────────────────────────┘
                     TCP 127.0.0.1:47017, newline-delimited JSON (docs/PROTOCOL.md)
```

## Why this split
- **System 1 / System 2** (the PUBG Ally pattern): reflex orders take the fast path and the
  game's own AI executes them; the LLM only interprets intent and talks.
- **Out-of-process brain** (the Mantella pattern): crashes in Python/LLM never take the game
  down; models can be swapped without touching the game mod; Linux-testable.
- **In-game part stays thin:** read state, run commands, emit events. Game patches only
  break this layer.

## Latency budget (targets, measure in Phase 3–5)
| Step | Budget |
|---|---|
| PTT release → transcript (CPU STT, ≤ 4 s audio) | 300–500 ms |
| Fast path → NPC reacts | < 100 ms |
| LLM first token (2–4B, Q4, stable prefix cached) | 300–700 ms |
| First TTS audio (first sentence) | 200–500 ms |
| **Total, talk reply** | **< 2 s median** |

## VRAM plan (game + AI on one GPU)
| Component | Where | Approx |
|---|---|---|
| LLM 2–4B Q4_K_M + 4k ctx | GPU | 2–3.5 GB |
| STT (whisper small int8 / Parakeet) | CPU | 0 |
| TTS (Pocket TTS / Piper) | CPU | 0 |
| Embeddings (Phase 6, small) | CPU | 0 |
Fallback for tiny GPUs: run the LLM on CPU (slower replies, reflexes unaffected).

## Reference projects to study (do not copy code without checking licences)
- SkyrimNet (GitHub MinLL/SkyrimNet-GamePlugin): actions embedded in the dialogue prompt,
  action pre-warming during STT, local embedding memory, plugin action API.
- Mantella (art-from-the-machine): external Python app, STT→LLM→TTS pipeline.
- TALKER for Anomaly (danclave/TALKER): event stream → LLM context in a Stalker setting.
- NVIDIA ACE Game Agent SDK + Krafton PUBG Ally write-ups: fast/slow split, KV-cache prompts.
- ue4ss-bridge: dev-time inspection of live UE4SS games.
