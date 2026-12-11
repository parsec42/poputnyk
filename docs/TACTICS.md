# Tactics — draft behaviour tables (Phase 1B)

Draft from the series' known mutant behaviour, **to be checked in game** and corrected by
the user. In the mod these become a data file (not code), so they can be tuned without a
release. Class names: GAME_API_NOTES "Navigation, cover, tactics".

## Default stance (task 1.7)
- Sneaks when the player sneaks, keeps a low profile.
- Engages only when the player engages or is shot at.

## Humans and zombies
- Cover first, then fight from it. Zombies: slow, poor aim; still cover first, aim for the head.

## Mutants (task 1.11)
| Class (`BP_AI_*_C`) | Threat | Draft reaction |
|---|---|---|
| Flesh | weak charger | shoot; step aside from the charge |
| Boar | straight charges, heavy hits | sidestep or keep an obstacle between; shoot when it turns |
| Blinddog | pack, flanks | stay back to back with the player; don't spread out |
| Pseudodog | tough pack leader | as blind dogs; focus fire on it |
| Tushkan | small, fast swarm | short range fire, keep moving |
| Cat (Bayun) | ambush in tight places | watch the flanks, keep to open ground |
| Snork | leaps, ambush | high ground (car roof, building) if reachable, else close-range fire |
| Bloodsucker | invisible, hit and run | high ground or back to a wall, fire when it shows |
| Controller | psy attack on line of sight | break line of sight, close in from cover |
| Burer | telekinesis, throws objects | stay out of sight, flank, fire in its pauses |
| Poltergeist (E/F/T) | invisible, elemental / thrown objects | keep distance, stay in cover |
| Pseudogiant | stomp shockwave | keep far away, never close in |
| Chimera | very fast, heavy damage | high ground if reachable, else all fire; avoid if possible |
| Deer | unknown | find out in game |

`_Collar_` variants: probably controlled mutants; same reaction until proven otherwise.

## Weapon roles (task 1.12)
| Weapon | Role |
|---|---|
| Shotgun | assault: bound cover to cover, fight close |
| Assault rifle | mid-range cover, suppressive fire |
| Sniper rifle | stay far back, pick targets off |
