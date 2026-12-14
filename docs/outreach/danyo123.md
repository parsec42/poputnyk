# Danyo123 (Zone Companion) — permission and conditions

## Outcome (Nexus private messages, 2026-12-10 → 2026-12-11)
We asked whether we may use Zone Companion as the base for a standalone companion mod with its
own voice/LLM app. Danyo123 (no time to collaborate) answered on 2026-12-11. His conditions:

- We may **use parts of Zone Companion to solve specific problems** — "for example, the follow
  behaviour".
- **No re-upload or published copy** of his entire mod.
- If we use any part: **proper credit and a link to his mod page.**
- Those parts **must not be offered through Donation Points or paid access.**
- He may help with smaller things when he has time.

Full conversation: kept privately by Thomas (not in this public repo).

### What this means for us
- Code derived from Zone Companion is **not MIT**: it goes in its own folder with a NOTICE
  stating his conditions, separate from our MIT code, and the README credits him with a link.
- Nexus: no Donation Points for any file that contains his parts (see RELEASE.md).
- Players may still install Zone Companion itself as a separate requirement.

### Decision (Thomas, 2026-12-11): we do not use his parts
We want Nexus Donation Points / donations later, so **nothing from Zone Companion goes into
Poputnyk**: no code, no looking inside his DLL (`ZoneCompanionAsi.dll`, `main.dll`) or paks.
We build follow etc. on our own findings (game functions, see GAME_API_NOTES.md). Watching his
mod's visible behaviour in game is fine. We don't ask him for help for now.

### T.A.L.K.E.R. voices (Nexus comments, 2026-12-12)
Thomas told him he wants to try improving T.A.L.K.E.R.'s voice-over so NPCs sound better and
closer to the game's own voices. Danyo123: "feel free to experiment a little. I'm curious to
see what you come up with!" Scope as we read it: experimenting with T.A.L.K.E.R.'s voices,
for ourselves. Kept as a separate side project outside this repo, so the Zone Companion
decision above stays intact. Before publishing anything (a voice pack, a fork): ask him.

---

## Original draft (not sent — Thomas wrote his own message)

Hi Danyo,

your Zone Brain / T.A.L.K.E.R. / Zone Companion mods are exactly what Stalker 2 was missing.

I'm starting an open-source hobby project: a companion whose orders and speech come from a
fully local AI (voice in, voice out, nothing leaves the PC). Your Zone Companion already does
the hard in-game part (follow, wait, fight, fast travel).

Would you be open to Zone Companion accepting orders from an outside program — for example a
tiny file, a localhost socket, or a Lua/global function other mods may call? I would not touch
or redistribute your files; players would simply install your mod as a requirement, and you
would be credited prominently. Happy to write the interface spec so it costs you little time.

Either way, thanks for the mods!
Thomas
