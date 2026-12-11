# Game API notes (fill in during Phase 1)
Record every class, function, property and signature you discover, with game patch, UE4SS
version and date. Format: `Name — what it does — how found — verified on <patch>`.

## Versions
- Game patch: 2.1.x, Steam build id 26123434 (`Stalker2-Win64-Shipping.exe` dated 2026-10-29),
  test PC heliod (Windows 11 Pro, RTX 3090) — seen 2026-12-11.
- UE4SS build: v3.0.1 Beta, git SHA 1ba38db4, from iDek9x's package (Nexus 2810, v2.1.0),
  installed with Vortex. Log shows `GUObjectArray address` → signatures OK on this build.
- Built-in dump hotkeys (UE4SS `Mods/Keybinds`): Ctrl+J object dump, Ctrl+H C++ headers,
  Ctrl+Num7 all actors, Ctrl+Num9 UHT headers. Lua equivalents: `DumpAllObjects()`,
  `GenerateSDK()`, `DumpAllActors()`.
- Game keys to avoid for our binds (UE4SS does not swallow keys): F5 quicksave, F8 quickload,
  numpad (moves the camera, tested 2026-12-11).
- UE4SS Lua is 5.4. UE4SS hot reload (Ctrl+R) re-installs *all* mods, C++ ones included.
  It crashed the game on heliod 2026-12-11 while restarting MagazinesRechamberedNative (also
  loaded: UObjectCacheMod, ZoneCompanion). In the dev setup (Vortex profile "Poputnyk dev":
  only the UE4SS package, C++ mod UObjectCacheMod) it **works**, verified 2026-12-11; one press
  can reload 2–3 times (key repeat), harmless. Plain R does not trigger it.

Source of everything below unless noted: `UE4SS_ObjectDump.txt` (Ctrl+J) on build 26123434,
2026-12-11, near friendly stalkers. Dumps live outside the repo in
`~/Documents/projects/poputnyk-dumps/`. "Verified" = tested in game; everything else is
only seen in the dump.

## Key fact: GSC's game logic is mostly not reflected
`FollowNPCSubsystem` (TickableWorldSubsystem, 2 live instances), `GSCAIController`
(subclass of AIModule.AIController), `NPCComponent`, `SquadStrategy` have **0 reflected
functions/properties**. No live AIController instances exist (only `Default__`), so NPCs are
not driven by UE's AI framework and `AIController:MoveToActor` etc. are useless. NPC AI is
GSC-native. Reachable from UE4SS: the `Obj` class and the developer console managers below.

## Player
- `BP_Stalker2PlayerContoller_C` (sic, typo is GSC's) : `Stalker2PlayerController` — the player controller.
- Player pawn is also an `Obj`; `Obj:IsCurrentPlayer()` tells it apart from NPCs.

## NPC / companion
- NPC class chain: `/Game/GameLite/Blueprints/Characters/NPC/Final/BP_AI_Human.BP_AI_Human_C`
  → `Stalker2.Agent` → `Stalker2.Obj` → `Stalker2.ModelCharacter` → `Engine.Character`.
  24 `BP_AI_Human_C` instances in the loaded area at dump time.
- `Obj` (544 members) readable state: `GetHP`, `GetMaxHP`, `IsAlive`, `IsWounded`, `GetRank`,
  `IsCrouching`, `IsAiming`, `IsShooting`, `IsMoving`, `GetMovementBehaviour`, `IsHuman`,
  `IsZombie`, `IsCurrentPlayer`, ... ; `Agent:IsInThreat`. Setter `Obj:SetTargetUID(UID)`.
- **No reflected way to read an NPC's UID** (struct `Stalker2.UID {int UID}`); UIDs appear in
  `BriefDamageData:AttackerUID`, `CommonHitArgs:DamageDealerUID`, `DialogFolderInfo:MemberUID`.
  Manual: console `XShowUnitAndSquadUIDs <Radius>` draws UIDs over NPCs. Radius is in
  **centimetres**: `3000` = 30 m (`30` shows nothing).

## AI controller / orders — GSC developer console commands
Reflected `UFUNCTION`s on `Stalker2.CustomConsoleManager*` classes. Live instances hang off
`/Engine/Transient.Stalker2GameEngine_*:BP_Global_C_*.CustomConsoleManagerAM_*` etc.
In game: console via F10 / Tilde (ConsoleEnablerMod). From Lua: call on the instance
(e.g. `FindFirstOf("CustomConsoleManagerAM"):XMoveToPlayer(uid, 3)`) — not tested yet.
- `AM:XMoveToPlayer(int NPC_UID, EMovementBehaviour Behaviour)` — candidate for follow / fall back
  - Verified 2026-12-11: typed in the console (`XMoveToPlayer 717 3`, `... Run`,
    `... EMovementBehaviour::Run`) it does nothing visible. `XShowUnitAndSquadUIDs 3000` works
    (shows `uid: 717__squad_hex: 0x280003fc, is protected: 0`). Called directly from Lua
    (`poputnyk_call AM XMoveToPlayer 717 3`) it also does nothing → likely stripped in shipping.
- `AM:XAddMoveTo(int UID)` — **verified 2026-12-11: NPC 717 moves** when called from Lua
  (`FindFirstOf("CustomConsoleManagerAM"):XAddMoveTo(717)`). Wired to the fall_back order.
  Via take_along + End (2026-12-11): NPC 717 walked to the player. NPC 1401 (HP 200, probably
  a special/quest NPC) ignored it, no error. Afterwards 717 **walked back to his old spot**
  (his own routine takes over again). Open: which NPCs ignore it (the "is protected" flag of
  XShowUnitAndSquadUIDs?). Follow is therefore built by re-sending XAddMoveTo on a timer.
  XAddMoveTo targets the player's exact position: the NPC runs into the player model.
  Re-sending it while he is moving restarts him (stop-and-go; every 250 ms = he only twitches).
- `Agent:TogglePathFollowingComponent(false)` does **not** stop an NPC running an XAddMoveTo
  order (tested 2026-12-11). `Obj:SetSpeedMultiplier(0)` does not stop him either (tested
  2026-12-11). **`AM:XResetAI(UID)` stops him** (verified 2026-12-11): he halts at once and
  goes back to his idle behaviour (wanders, pulls out his PDA). Follow = XAddMoveTo beyond
  10 m + XResetAI within 3 m: works as a leash; he idles and drifts, then is called back.
  When the player sprints he falls far behind (47 m): XAddMoveTo seems to target the player's
  position at send time (he stops there, then waits for the next send), and he walks/jogs.
  `OP:XNpcSetStateTag(UID, 4 = ShouldSprint, true)` is accepted (no error) but has **no
  effect** on his movement (tested 2026-12-11, code removed again).
- No per-NPC way to suspend the routine found yet. `EStateTag` (for `OP:XNpcSetStateTag`) is
  only movement/animation states (ShouldWalk 1, ShouldRun 2, Crouch 1024, ...). `EAIFeature`
  (for `AM:XActivateAIFeature`/`XDeactivateAIFeature`, global, no UID) has ALifeDirector 4096,
  LeaveRestrictedArea 8192, ALifePopulationManager 65536, NeedsIncreasing 2097152, All 4194303.
  Other candidates not tried: `AM:XResetAI(UID)`, `MS:XSetAIStayGoal(ObjUID, AnimPath)`,
  `AI2:XNeedsSetNeedsValue(Need, Value, UID)`, `AI2:XSetRelation(UID, UID, Relation)`.
- `AM:XResetAI(int UID)`
- `AM:XOverrideCombatTacticsInRadius(float Radius, ECombatTactics)` — hold / attack / retreat
- `AM:XActivateAIFeature(EAIFeature)` / `XDeactivateAIFeature` — global AI toggles
- `AI2:XSetRelation(int FirstUID, int SecondUID, int Relation)`,
  `AI2:XSetRelationBetweenFactions(str, str, int)`
- `VD:XShowUnitAndSquadUIDs(float Radius)`, `VD:XProtectSquad(str SquadUID, bool)`
- `AA:XTeleportNPCToPlayer(str NPCSID)`, `AA:XTeleportNPCToSpawn(str NPCSID)`
- `OP:XNpcSetStateTag(int NpcUID, EStateTag, bool)` (e.g. Crouch = 1024)
- `IM:XHighlightCovers(str NavMeshAgentName)`; exe also has `XToggleStaticCovers`
- Enums: `EMovementBehaviour` 1 Idle, 2 Walk, 3 Run, 4 Sprint, 5 Jogging;
  `ECombatTactics` 1 Hold, 2 Attack, 3 Retreat;
  `EAIFeature` bit flags (Tick 1, UpdateDecision 2, Threat 4, Combat 8, ... All 4194303).
## Quest system: GSC's own AI behaviours (lead, not usable from Lua yet)
No public API documentation exists (2026-12-11): the Zone Kit modding guide (cdn.stalker2.com,
`S2_HoC-Zone_Kit_Full_Modding_Guide.pdf`) only covers creating, packing and uploading mods; the
X* console commands are undocumented debug commands. But quests (defined in `.cfg` files) have
node types that drive NPCs, per the dump:
- `EQuestNodeType`: SetAIBehavior, AddOrRemoveFromSquad, ResetAI, ChangeRelationships,
  SetPersonalRestriction, TeleportCharacter, Spawn, SpawnSingleObj, SpawnSquad, Despawn,
  SendSignal, OnSignalReceived, ConsoleCommand, OnNPCDeathEvent, ...
- `EBehaviorType` (for SetAIBehavior): Kill, **Follow**, Panic, Rest, Flee, Sleep, **Stay**,
  Berserk, Pacifist, Confused, **Guard**, **MoveTo**, **Escort**, Patrol, **ShootTarget**,
  AttackLair, UseAbility, BaseSquad, Loot, PrepareForAttack.
- No reflected property or function uses EBehaviorType: quest nodes run natively. Possible
  route: a config mod with a quest whose SetAIBehavior node is triggered by a signal that the
  Lua mod sends (`AA:XTryReceiveSignal(str Guid)`?). Next: read how GSC's own quest .cfg files
  use SetAIBehavior/Follow (game data, not another mod).

## Relations (for a companion who fights the player's enemies)
In combat the NPC's own AI takes over and ignores XAddMoveTo; he only fights his faction's
enemies (717 = Ward, not hostile to Mercs; seen 2026-12-11).
- `AI2:XSetRelation(int FirstUID, int SecondUID, int Relation)` — per NPC pair. Value scale
  unknown (ERelationLevel 0–4 or the config points scale?), to test.
- `AM:GetRelationBetween(int LHS, int RHS)` — no return value (prints somewhere?).
- `AI2:XSetRelationBetweenFactions(str, str, int)`, `AA:XSetRelationsInRadius(float, int)`.
- `ERelationLevel`: Enemy 0, Disaffection 1, Neutral 2, Friend 3, Self 4.
  `EFactionRelationType`: Neutral 0, Friend 1, Enemy 2. `ESetRelationType`: Default 0, Force 1.
- `CppMediator:GetFocusedEnemy(Obj) -> Obj`: **called with the player it crashed the game**
  (EXCEPTION_ACCESS_VIOLATION reading 0x38, 2026-12-11; native crash, pcall cannot catch it).
  Only try it with an NPC, carefully. `PC:GetLastCrosshairRelation() -> enum` untested.
- Quest nodes: ChangeRelationships, ChangeFaction.

## CppMediator — GSC's Blueprint function library (263 members)
Call on the class default object: `StaticFindObject("/Script/Stalker2.Default__CppMediator")`.
Seen in dump, not yet tested:
- `GetGUID(Actor) -> int` **is the NPC UID** that `XAddMoveTo`/`XShowUnitAndSquadUIDs` use:
  verified 2026-12-11, `GetGUID` on a `BP_AI_Human_C` returned 717 for the NPC shown as
  "uid: 717" (dev command `poputnyk_npcs [metres]`). `HasValidGUID(Actor) -> bool`,
  `GetActorByGuid(struct) -> Actor` not tested yet.
- Loading a save replaces every NPC actor (717: `BP_AI_Human_C_2147465436` → `..._2147374947`);
  the UID stays. Keep the UID, not the actor, and look the actor up again (done in
  `companion_uid()`, 2026-12-11).
- **A UID is not the same person in every save** (2026-12-11): in the save from 18:54, UID 717
  is a different NPC (in power armour) than in the later saves. So a UID only identifies an
  NPC within one running game; for saving the companion choice (task 1.5) something else is
  needed. Re-finding by UID after loading *another* save can pick a different person.
- In the later saves (after a quickload at ~19:07) 717 ignores `XAddMoveTo`, even after
  `XResetAI` (both "ok"); in the 18:54 save the 717 there follows. Cause unknown.
- `GetVelocity()` of a running NPC mostly reads 0 (distance 23 → 15 → 2.7 m in 12 s, logged
  speed 0.0): his movement does not go through the velocity. The follow loop now measures
  the approach speed from the change in distance per tick instead.
- Combat (18:54 save): he ignored the fight until he reached the player, then fought, but
  follow's re-sends kept pulling him out of it. Follow must pause while he fights.
- **`Agent:IsInThreat() -> bool` tells whether an NPC is in combat** (verified 2026-12-11 on
  717 via `poputnyk_comp`: false when calm, true during a fight, no crash). `Obj:IsAiming()`
  and `Obj:IsShooting()` stayed false even while he fought: useless for NPCs. Follow now
  pauses (no XAddMoveTo, no XResetAI) while IsInThreat is true.
- `GetFocusedEnemy(Obj) -> Obj` — for attack_target (the player's current enemy).
- `ObjGetHP(Obj)`, `IsObjAlive(Obj)`, `IsMoving(Actor)`, `IsWalking(Actor)`,
  `IsFarAwayFromPlayer(Location)`, `IsPlayerCloseToLocation(Location, Distance)`.
- `CreateAIEvent(SenderObj, Location, EventType enum)`, `CreateAIVoiceEvent(SenderObj, Location, Direction)`.
- `MakeInvulnerable(Obj)` / `ResetInvulnerable(Obj)`.
- `Agent:TogglePathFollowingComponent` exists (params not checked yet).

## Navigation, cover, tactics (dump only, 2026-12-11; for Phase 1B)
- **No UE navmesh in use:** at dump time only `Default__RecastNavMesh` exists, no live
  RecastNavMesh (one `NavMeshBoundsVolume` is placed in WorldMap_WP). `NavigationSystemV1`
  queries (`FindPathToLocationSynchronously`, `K2_ProjectPointToNavigation`, ...) are reflected
  but probably have no data. NPCs navigate with GSC's own native system, which we cannot query;
  it does the pathing when we give a move order.
- **The game has a pre-built cover database:** `CoversStorage` (1 live) with 22 loaded
  `CoversStorageDataChunkActor`s; struct `CoverData {SegStart, SegEnd, Type, Actions,
  ReliablePoly}`; `ESmartCoverType` Generic, High, Low, BehindTreeCover, NoCover,
  NoShootingPosition. No reflected functions on it; reading its properties is untested.
  If readable, cover search = query the game's own covers instead of building our own.
- `ECombatTactics` None 0, Hold 1, Attack 2, Retreat 3, used by
  `AM:XOverrideCombatTacticsInRadius(float Radius, ECombatTactics)` (untested; per radius,
  not per NPC).
- Avoidance: `DynamicObstacleAvoidanceManager`, `Obj:ShouldAvoidDangerPolygons`,
  `Agent:SpawnDangerArea`, `IM:XHighlightDangerAreas`: anomaly avoidance looks native.
- Crouch: `Obj:IsCrouching`, hookable `PC:OnCrouchPressed/Released` (player).
- Mutant classes (BlueprintGeneratedClass `BP_AI_<name>_C`): Blinddog, Bloodsucker, Boar,
  Burer, Cat, Chimera, Controller, Deer, Flesh, Poltergeist (+ E_/F_/T_ variants),
  Pseudodog, Pseudogiant, Snork, Tushkan; `_Collar_` variants of Blinddog, Bloodsucker,
  Cat, Controller, Pseudogiant, Snork. Zombies are humans (`BP_AI_Human_C`?) — untested.
  Enums `EObjType`, `EMutantAttackType` (values not read yet).

## World state (area, weather, emission, time)
## Events worth hooking
