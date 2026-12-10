# Brain ↔ game protocol (v1)

Transport: TCP, game mod listens on `127.0.0.1:47017` (configurable). One JSON object per
line (UTF-8, `\n`). The brain reconnects automatically. Schema: `shared/protocol.schema.json`.

## Handshake
brain → game: `{"type":"hello","protocol_version":1,"client":"poputnyk-brain/0.1.0"}`
game → brain: `{"type":"hello_ack","protocol_version":1,"mod":"poputnyk-mod/0.1.0","game_version":"2.1.x"}`
Version mismatch → game replies `{"type":"error","code":"version_mismatch"}` and closes.

## Commands (brain → game)
```json
{"type":"command","id":"c-42","action":"take_cover","target":null,"source":"fast_path"}
```
`action` must be one of `shared/actions.yaml`. Game answers:
```json
{"type":"ack","id":"c-42","ok":true}
{"type":"ack","id":"c-43","ok":false,"reason":"no_companion"}
```

## State (game → brain, 2 Hz)
```json
{"type":"state","t":1734.2,
 "area":"Zalissya","time_of_day":"night","weather":"rain","emission":"none",
 "player":{"hp":0.74,"pos":[1,2,3],"in_combat":true},
 "companion":{"id":"npc_1","hp":0.9,"pos":[4,5,6],"order":"follow","in_cover":false},
 "hostiles":[{"kind":"bandit","dist":38,"bearing":"north"}]}
```

## Events (game → brain, immediate)
```json
{"type":"event","name":"enemy_spotted","data":{"kind":"bloodsucker","dist":25}}
```
Names v1: `enemy_spotted`, `shot_fired_near`, `player_hit`, `companion_hit`,
`companion_downed`, `emission_warning`, `emission_started`, `emission_ended`,
`area_entered`, `item_looted`, `save_loaded`.

## Speech (brain → game, optional, Phase 5)
`{"type":"speaking","on":true}` so the mod can play a talk animation / subtitle.
