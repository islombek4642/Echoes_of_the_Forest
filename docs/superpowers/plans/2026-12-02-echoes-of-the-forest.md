# Echoes of the Forest Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a playable Godot 4 metroidvania with 25 rooms, 4 abilities, 8 enemy types, 4 bosses, 10 quests, and 2 endings.

**Architecture:** Pure rule scripts (`RefCounted`) decide abilities, doors, quests, combat, and saves. Autoloads and scenes only apply those rules. Room links live in one `WorldGraph` dictionary copied from the spec; scenes do not invent their own gates.

**Tech Stack:** Godot 4.x stable, GDScript, headless script tests, original PNG/WAV generated with Python stdlib.

**Spec:** `docs/superpowers/specs/2026-12-02-echoes-of-the-forest-design.md`

## Global Constraints

- Godot 4.x, GDScript, project root `game/`.
- Windows is the development target; a Linux export preset is added, not manually tested here.
- Player-facing copy is Uzbek.
- Art and audio are original files inside the repo. No paid asset packs.
- No multiplayer, touch controls, or console export.
- Viewport 480×270, window 1280×720, stretch mode `viewport`, aspect `keep`.
- Base walk speed 120 px/s, coyote 0.1 s, jump buffer 0.12 s, dash 0.15 s over 180 px, dash cooldown 0.6 s.
- Player max health 5. Normal attack damage 1, cooldown 0.35 s. Special damage 2, cooldown 0.8 s. Hurt i-frames 0.7 s.
- Save file `user://save.json` version 1. Settings `user://settings.cfg`. Secrets are not written into code.
- Ability order: `double_jump`, `dash`, `wall_climb`, `special_attack`.
- One plan covers the whole game. The pieces do not ship as separate products; each task leaves `game/` tests green.

## Review Focus

These are the failures most likely to ruin a run. Each one has a test on the owning task.

- A corrupt `save.json` must stay on disk, be copied to `save.json.bak`, and come back as `ok == false`.
- A door whose ability, boss, lore, or ending flag is missing must not change room, and must return the Uzbek reason.
- Dying or choosing “Save point ga qaytish” reloads the last written save point and must not store the room you died in.
- New Game while a save exists does nothing until `confirmed` is true.
- `forest_heart` takes 0 from a normal hit and 0 from a special hit while `window_open` is false. `qoriqchi` takes 0 from a normal hit and 2 from a special hit.

## File Structure

Rules, one responsibility each, under `game/scripts/`:

- `rules/test_runner.gd` — counts failed checks.
- `rules/ability_rules.gd` — unlock order.
- `rules/door_rules.gd` — pass or deny.
- `rules/quest_rules.gd` — the 10-quest chain.
- `rules/combat_rules.gd` — player hurt and attack damage.
- `rules/ending_rules.gd` — seal / release, write-once.
- `rules/game_flow.gd` — which modes pause the sim.
- `rules/new_game_rules.gd` — overwrite confirm.
- `rules/save_rules.gd` — schema, save point, death snapshot, continue target.
- `rules/move_rules.gd` — jump, dash, wall climb gates.
- `rules/input_bindings.gd` — combat-key conflicts.
- `rules/enemy_brain.gd` — shared state names.
- `rules/boss_brain.gd` — phase from health.
- `data/world_graph.gd` — 25 rooms and gates.
- `data/enemy_catalog.gd` — 8 archetypes and 4 bosses.
- `managers/save_files.gd` — FileAccess around `SaveRules`. The autoload node is a separate script and does not reuse this class name.
- `managers/game_state.gd`, `audio_manager.gd`, `quest_manager.gd`, `world_map.gd` — autoloads.
- `gameplay/player.gd`, `door.gd`, `save_point.gd`, `shrine.gd`, `pickup.gd`.
- `ai/enemy.gd`, `ai/boss.gd`.
- `ui/hud.gd`, `map_view.gd`, `quest_log.gd`, `dialogue_box.gd`.

Scenes mirror those scripts under `game/scenes/`. Tests live in `game/tests/` and are started by `game/tests/run.gd`. Official Godot binary goes in `tools/godot/` and is gitignored.

IDs locked here, display names from the spec:

- Bosses: `root_warden`, `echo`, `branch_king`, `forest_heart`.
- Lore: `lore_1` … `lore_4`. Rooms `g05`, `c05`, `n04`, `h03`.
- Shards: `shard_g02`, `shard_g05`, `shard_c04`, `shard_c05`, `shard_n03`, `shard_n04`, `shard_h01`, `shard_h03`.
- Modes: `menu`, `playing`, `paused`, `dialogue`, `ending`.

Main-path door requirements (every other neighbor link is `{}`):

- `g06` east → `{ "boss": "root_warden" }`
- `c06` east → `{ "boss": "echo" }`
- `n05` east → `{ "boss": "branch_king" }`
- `h03` east → `{ "lore": ["lore_1", "lore_2", "lore_3", "lore_4"] }`
- `h04` east → `{ "ending_set": true }`

Internal gates, not neighbor doors: `c04` crossing needs `dash`; `n03` shaft needs `wall_climb`; `g05` upper shard needs `double_jump`. West links exist for every east link. Save points: `g01`, `g04`, `g07`, `c03`, `c07`, `n02`, `n06`, `h02`.

---

### Task 1: Godot project and test runner

**Files:**
- Create: `game/project.godot`
- Create: `game/tests/run.gd`
- Create: `game/scripts/rules/test_runner.gd`
- Create: `game/tests/test_smoke.gd`
- Create: `.gitignore`
- Create: `tools/godot/README.md`
- Test: `game/tests/test_smoke.gd`

**Interfaces:**
- Consumes: nothing.
- Produces: `TestRunner.check(cond: bool, name: String) -> void`, `TestRunner.fail_count() -> int`. `tests/run.gd` extends `SceneTree`, calls every `tests/test_*.gd` method `run(runner)`, then `quit(1)` when `fail_count() > 0`.

- [ ] **Step 1: Write the failing test**

`test_smoke.gd` calls `TestRunner.new()` and `check(1 == 1, "smoke")`. The class does not exist yet.

- [ ] **Step 2: Run test to verify it fails**

Install the official Godot 4 stable standard Windows x64 binary into `tools/godot/Godot.exe`. Do not commit the binary.

Run: `tools\godot\Godot.exe --headless --path game -s res://tests/run.gd`

Expected: non-zero exit, script error that `TestRunner` is missing.

- [ ] **Step 3: Implement the runner and the project**

`project.godot`: config version 5, name `Echoes of the Forest`, viewport 480×270, window 1280×720, stretch mode `viewport`, aspect `keep`, renderer `gl_compatibility`. `TestRunner` is a `class_name` `RefCounted` with `check` and `fail_count`. `.gitignore` includes `tools/godot/*.exe`, `game/.godot/`, and `export/`.

- [ ] **Step 4: Run test to verify it passes**

Run the same Godot command. Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add .gitignore game/project.godot game/tests game/scripts/rules/test_runner.gd tools/godot/README.md
git commit -m "feat: add Godot project and headless test runner"
```

### Task 2: Ability and door rules

**Files:**
- Create: `game/scripts/rules/ability_rules.gd`
- Create: `game/scripts/rules/door_rules.gd`
- Test: `game/tests/test_doors.gd`

**Interfaces:**
- Consumes: `TestRunner.check`.
- Produces:
  - `AbilityRules.UNLOCK_ORDER` = the four ability ids, in spec order.
  - `AbilityRules.has_ability(abilities: Array, id: String) -> bool`
  - `AbilityRules.can_unlock(abilities: Array, id: String) -> bool` — true only for the first missing id in `UNLOCK_ORDER`.
  - `DoorRules.can_pass(req: Dictionary, state: Dictionary) -> bool`
  - `DoorRules.deny_reason(req: Dictionary, state: Dictionary) -> String`
  - `state` keys: `abilities`, `bosses_defeated`, `lore`, `ending`.
  - `req` keys, all optional: `ability` (String), `boss` (String), `lore` (Array of the four lore ids), `ending_set` (bool).
  - Empty `req` passes. Deny copy: ability `"Bu yo‘l uchun qobiliyat kerak: "` plus the id; boss `"Avval bossni yengish kerak"`; lore `"To‘rtta yozuv yig‘ilishi kerak"`; ending `"Avval tanlov qilish kerak"`. Pass returns `""`.

- [ ] **Step 1: Write the failing test**

Assert `can_unlock([], "double_jump")` and not `can_unlock([], "dash")`. Assert `can_pass({}, state)` is true. Assert dash missing: `can_pass` false and reason starts with `"Bu yo‘l uchun qobiliyat kerak:"`. Assert boss `root_warden` missing denies with `"Avval bossni yengish kerak"`. Assert lore `["lore_1"]` against the four-id req denies with `"To‘rtta yozuv yig‘ilishi kerak"`, and the real four ids pass. Assert `ending_set` with `ending == null` denies with `"Avval tanlov qilish kerak"`.

- [ ] **Step 2: Run test to verify it fails**

Run: `tools\godot\Godot.exe --headless --path game -s res://tests/run.gd`

Expected: non-zero, `AbilityRules` or `DoorRules` missing.

- [ ] **Step 3: Implement `AbilityRules` and `DoorRules`**

Lore passes only when every id in `req.lore` is in `state.lore`. `ending_set` passes only when `state.ending` is `"seal"` or `"release"`.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/rules/ability_rules.gd game/scripts/rules/door_rules.gd game/tests/test_doors.gd
git commit -m "feat: add ability order and door requirements"
```

### Task 3: Quest chain

**Files:**
- Create: `game/scripts/rules/quest_rules.gd`
- Test: `game/tests/test_quests.gd`

**Interfaces:**
- Consumes: ability ids and boss ids from Task 2.
- Produces:
  - `QuestRules.initial() -> Dictionary` — `q01` is `active`, `q02`…`q10` are `locked`.
  - `QuestRules.active_id(quests: Dictionary) -> String`
  - `QuestRules.on_event(quests: Dictionary, event: String, payload: Dictionary, progress: Dictionary) -> Dictionary`
  - `progress` keys: `abilities`, `bosses_defeated`, `lore`, `ending`, `map_rooms`, `shards`.
  - Events: `enter_room` (`room_id`), `ability_gained` (`ability`), `boss_defeated` (`boss`), `lore_changed` (`lore`), `ending_chosen` (`ending`).
  - Completion: `q01` room `g03`; `q02` `double_jump`; `q03` `root_warden`; `q04` `dash`; `q05` `echo`; `q06` `wall_climb`; `q07` `branch_king`; `q08` `special_attack`; `q09` all four lore ids; `q10` ending `seal` or `release`.
  - After each event, mark the active quest `done` and activate the next while its condition is already true.

- [ ] **Step 1: Write the failing test**

`initial()` active id is `q01`. `boss_defeated` / `root_warden` on a new game leaves `q03` locked. Enter `g03`, then the double-jump already in `progress.abilities` makes both `q01` and `q02` `done` and `q03` `active`. Eight shard ids and no ending leave `q10` locked. `ending_chosen` / `seal` does not complete `q10` until `q09` is `done`.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, `QuestRules` missing.

- [ ] **Step 3: Implement `QuestRules`**

Do not read shard ids when deciding `q09` or `q10`.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/rules/quest_rules.gd game/tests/test_quests.gd
git commit -m "feat: add the ten-quest chain"
```

### Task 4: Combat, endings, pause, new-game confirm

**Files:**
- Create: `game/scripts/rules/combat_rules.gd`
- Create: `game/scripts/rules/ending_rules.gd`
- Create: `game/scripts/rules/game_flow.gd`
- Create: `game/scripts/rules/new_game_rules.gd`
- Test: `game/tests/test_combat.gd`

**Interfaces:**
- Consumes: `TestRunner`.
- Produces:
  - `CombatRules.apply_player_damage(health: int, iframes_left: float, damage: int) -> Dictionary` with keys `health` and `iframes_left`. If `iframes_left > 0`, both values stay. Otherwise `health` drops by `damage` floored at 0 and `iframes_left` becomes `0.7`.
  - `CombatRules.attack_damage(kind: String, target_id: String, window_open: bool) -> int`. Normal is 1, special is 2. `qoriqchi`: normal 0, special 2. `forest_heart`: normal 0, special 2 only when `window_open` else 0.
  - `EndingRules.choose(current: Variant, choice: String) -> Variant`. `null` plus `seal` or `release` returns that choice. Any later call returns `current`. Other strings return `current` unchanged (`null` stays `null`).
  - `GameFlow.pauses_simulation(mode: String) -> bool`. True for `menu`, `paused`, `dialogue`, `ending`. False for `playing`.
  - `NewGameRules.needs_confirm(save_exists: bool) -> bool`
  - `NewGameRules.may_replace(save_exists: bool, confirmed: bool) -> bool`. False when a save exists and `confirmed` is false.

- [ ] **Step 1: Write the failing test**

Health 5, i-frames 0, damage 1 → health 4 and i-frames 0.7. Health 4, i-frames 0.2, damage 1 → health stays 4. `attack_damage("normal", "forest_heart", true)` is 0. `attack_damage("special", "forest_heart", false)` is 0. `attack_damage("special", "forest_heart", true)` is 2. `attack_damage("normal", "qoriqchi", true)` is 0. `attack_damage("special", "qoriqchi", false)` is 2. `choose(null, "seal")` is `seal`; `choose("seal", "release")` stays `seal`. `pauses_simulation("playing")` is false; `"paused"` is true. `may_replace(true, false)` is false; `may_replace(true, true)` is true; `may_replace(false, false)` is true.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, class missing.

- [ ] **Step 3: Implement the four rule classes**

Use the values in the interfaces block. No scene tree.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/rules/combat_rules.gd game/scripts/rules/ending_rules.gd game/scripts/rules/game_flow.gd game/scripts/rules/new_game_rules.gd game/tests/test_combat.gd
git commit -m "feat: add combat, ending, and new-game rules"
```

### Task 5: Save schema and files

**Files:**
- Create: `game/scripts/rules/save_rules.gd`
- Create: `game/scripts/managers/save_files.gd`
- Test: `game/tests/test_save.gd`

**Interfaces:**
- Consumes: boss id `forest_heart`, room ids, `EndingRules` values `seal` and `release`.
- Produces:
  - `SaveRules.VERSION` is 1.
  - `SaveRules.new_game() -> Dictionary` with the spec keys: `version`, `room_id` `g01`, `health` 5, empty `abilities`, `bosses_defeated`, `lore`, `shards`, `map_rooms` `["g01"]`, `quests` equal to `QuestRules.initial()`, `ending` null, `save_point` `g01`, plus `tutorial_seen` false.
  - `SaveRules.validate(data: Variant) -> Dictionary` keys `ok` and `error`. `ok` is true only for a Dictionary with `version == 1` and a String `room_id`.
  - `SaveRules.apply_save_point(data: Dictionary, room_id: String) -> Dictionary` sets `health` 5, `save_point` and `room_id` to `room_id`.
  - `SaveRules.death_snapshot(data: Dictionary) -> Dictionary` sets `room_id` from `save_point` and `health` 5. It does not change `bosses_defeated` or `save_point`.
  - `SaveRules.continue_target(data: Dictionary) -> String` returns `"ending"` when `ending` is `seal` or `release` and `bosses_defeated` contains `forest_heart`. Otherwise it returns `room_id`.
  - `SaveFiles.write_save(data: Dictionary, path: String) -> void`
  - `SaveFiles.read_save(path: String) -> Dictionary` keys `ok`, `data`, `error`. Invalid JSON or a failed `validate`: `ok` false, original file still exists, a copy exists at `path + ".bak"`.
  - `class_name SaveFiles`. Do not also `class_name` it `SaveManager`. Godot autoload names occupy that global.

- [ ] **Step 1: Write the failing test**

Round-trip `new_game()` through a temp path under `user://test_save.json` and expect `ok` true, `room_id` `g01`. Write `{ "version": 2 }` and expect `ok` false and the original file still present. Write the bytes `not-json` and expect `ok` false, the original bytes unchanged, and `user://test_save.json.bak` present. Death snapshot from `room_id` `g06`, `save_point` `g01`, `health` 0, `bosses_defeated` `["root_warden"]` returns room `g01`, health 5, the same boss list, save point `g01`. Continue target with ending `seal` and boss `forest_heart` is `"ending"`. Continue target with ending null is the `room_id`.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, `SaveRules` missing.

- [ ] **Step 3: Implement `SaveRules` and `SaveFiles`**

`read_save` copies the bad file onto the `.bak` path and does not delete the original. Tests pass explicit paths. Default save path constant is `user://save.json`. This task does not write `user://settings.cfg`.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0. Delete the temp `user://test_save.json` and `.bak` at the end of the test.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/rules/save_rules.gd game/scripts/managers/save_files.gd game/tests/test_save.gd
git commit -m "feat: add versioned save files"
```

### Task 6: World graph

**Files:**
- Create: `game/scripts/data/world_graph.gd`
- Test: `game/tests/test_world.gd`

**Interfaces:**
- Consumes: door requirement dictionaries from the File Structure section.
- Produces:
  - `WorldGraph.ids() -> Array` — 25 ids in the spec tables, grove `g01`–`g07`, caves `c01`–`c07`, canopy `n01`–`n06`, heart `h01`–`h05`.
  - `WorldGraph.neighbor(from_id: String, direction: String) -> String` — `""` when absent.
  - `WorldGraph.requirement(from_id: String, direction: String) -> Dictionary`
  - `WorldGraph.internal_gate(room_id: String) -> Dictionary` — `c04` `{ "ability": "dash" }`, `n03` `{ "ability": "wall_climb" }`, otherwise `{}`.
  - `WorldGraph.shard_gate(shard_id: String) -> Dictionary` — `shard_g05` `{ "ability": "double_jump" }`, otherwise `{}`.
  - `WorldGraph.SAVE_POINTS` as listed above.
  - `WorldGraph.display_name(room_id: String) -> String` — the Uzbek room name from the spec table.

- [ ] **Step 1: Write the failing test**

`ids().size()` is 25. Every east neighbor has a west link back. `g06` east requirement boss is `root_warden`. `c04` internal gate ability is `dash`. `n03` internal gate ability is `wall_climb`. `h03` east lore array has four ids. `h04` east `ending_set` is true. `g05` east requirement is `{}`. `SAVE_POINTS` has 8 ids and each is a room id. Shard ids listed above are the only shards, and only `shard_g05` has an ability gate.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, `WorldGraph` missing.

- [ ] **Step 3: Implement `WorldGraph`**

Copy links and Uzbek names from the spec room tables. Use only the main-path requirements listed in File Structure. Do not require an ability on an east/west neighbor.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/data/world_graph.gd game/tests/test_world.gd
git commit -m "feat: add the 25-room world graph"
```

### Task 7: Movement and input conflicts

**Files:**
- Create: `game/scripts/rules/move_rules.gd`
- Create: `game/scripts/rules/input_bindings.gd`
- Test: `game/tests/test_move.gd`

**Interfaces:**
- Consumes: ability ids.
- Produces:
  - Constants `WALK_SPEED` 120.0, `COYOTE_TIME` 0.1, `JUMP_BUFFER` 0.12, `DASH_DURATION` 0.15, `DASH_DISTANCE` 180.0, `DASH_COOLDOWN` 0.6, `ATTACK_COOLDOWN` 0.35, `SPECIAL_COOLDOWN` 0.8.
  - `MoveRules.jump_allowed(on_floor: bool, coyote_left: float, buffer_left: float, air_jumps_used: int, double_jump: bool) -> bool`. True when `buffer_left > 0` and (`on_floor` or `coyote_left > 0` or (`double_jump` and `air_jumps_used < 1`)).
  - `MoveRules.dash_allowed(owned: bool, cooldown_left: float) -> bool`
  - `MoveRules.wall_climb_allowed(owned: bool, on_wall: bool) -> bool`
  - `InputBindings.EXCLUSIVE` = `jump`, `attack`, `dash`, `special`, `interact`.
  - `InputBindings.conflict(bindings: Dictionary, action: String, key: String) -> bool`. True when `action` is exclusive and another exclusive action already maps to `key`.

- [ ] **Step 1: Write the failing test**

Buffer 0.1, in air, coyote 0, no double jump → jump false. Buffer 0.1, coyote 0.05 → jump true. Buffer 0.1, air, `air_jumps_used` 0, double jump owned → true. Same with `air_jumps_used` 1 → false. Dash not owned → false. Dash owned and cooldown 0 → true. Bindings `{ "attack": "J" }` plus dash `"J"` conflicts. Attack `"J"` and map `"J"` does not conflict.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, class missing.

- [ ] **Step 3: Implement `MoveRules` and `InputBindings`**

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/rules/move_rules.gd game/scripts/rules/input_bindings.gd game/tests/test_move.gd
git commit -m "feat: add movement and input-binding rules"
```

### Task 8: Enemy and boss data

**Files:**
- Create: `game/scripts/rules/enemy_brain.gd`
- Create: `game/scripts/rules/boss_brain.gd`
- Create: `game/scripts/data/enemy_catalog.gd`
- Test: `game/tests/test_ai.gd`

**Interfaces:**
- Consumes: boss ids.
- Produces:
  - `EnemyBrain.next_state(current: String, event: String) -> String`. States: `patrol`, `alert`, `attack`, `hurt`, `dead`. `see` from `patrol` or `attack` goes to `alert`. `windup_done` from `alert` goes to `attack`. `recover` from `attack` goes to `patrol`. `hurt` from anything except `dead` goes to `hurt`. `recover` from `hurt` goes to `patrol`. `die` goes to `dead`. `dead` stays `dead`.
  - `BossBrain.phase(health: int, max_health: int) -> int`. `2` when `health * 2 <= max_health`, else `1`.
  - `EnemyCatalog.enemies() -> Array` of the 8 ids: `qovoq`, `ninachi`, `ildiz_tish`, `spor`, `shoxchi`, `barg`, `qoriqchi`, `aks_soya`.
  - `EnemyCatalog.bosses() -> Dictionary` id → `{ "room": String, "max_health": int, "name": String }`. Health: root 10, echo 12, branch 14, heart 16. Names are the spec’s Uzbek boss names. Rooms `g06`, `c06`, `n05`, `h05`.

- [ ] **Step 1: Write the failing test**

`patrol` + `see` is `alert`. `dead` + `hurt` is `dead`. Phase of health 6 / max 10 is 1. Health 5 / max 10 is 2. Catalog has 8 enemies and 4 bosses. `qoriqchi` is in the enemy list, not the boss list. `forest_heart` room is `h05` and max health is 16.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, class missing.

- [ ] **Step 3: Implement the three scripts**

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/rules/enemy_brain.gd game/scripts/rules/boss_brain.gd game/scripts/data/enemy_catalog.gd game/tests/test_ai.gd
git commit -m "feat: add enemy states and boss catalog"
```

### Task 9: Autoloads, input map, title

**Files:**
- Create: `game/scripts/managers/game_state.gd`
- Create: `game/scripts/managers/audio_manager.gd`
- Create: `game/scripts/managers/quest_manager.gd`
- Create: `game/scripts/managers/world_map.gd`
- Create: `game/scenes/main/title.tscn`
- Create: `game/scenes/main/settings.tscn`
- Create: `game/scenes/main/pause.tscn`
- Create: `game/scripts/ui/title.gd`
- Create: `game/scripts/ui/settings_menu.gd`
- Create: `game/scripts/ui/pause_menu.gd`
- Modify: `game/project.godot`
- Test: `game/tests/test_boot.gd`

**Interfaces:**
- Consumes: `GameFlow`, `NewGameRules`, `SaveFiles`, `QuestRules`, `InputBindings`, `WorldGraph`.
- Produces:
  - Autoload nodes named `GameState`, `SaveManager`, `AudioManager`, `QuestManager`, `WorldMap`. Their scripts do not declare a `class_name` that matches the autoload name. `world_map.gd` may use `class_name WorldMapState`.
  - `SaveManager` node forwards `write_save` / `read_save` to `SaveFiles`.
  - `GameState.set_mode(mode: String) -> void` sets `get_tree().paused` from `GameFlow.pauses_simulation`. `GameState.show_hint(text: String) -> void` shows a short label. Pause, settings, and title UI use `PROCESS_MODE_WHEN_PAUSED`.
  - `QuestManager.notify(event: String, payload: Dictionary) -> void` calls `QuestRules.on_event`. Progress is the current save dictionary.
  - `WorldMap.reveal(room_id: String) -> void`, `WorldMap.current() -> String`.
  - `AudioManager.play_sfx(id: String) -> void` and `play_music(id: String) -> void` return when the stream is missing. `AudioManager.apply_mode(mode: String) -> void` multiplies the music bus by 0.35 when mode is `paused`, and restores it for `playing`.
  - Input actions: `move_left`, `move_right`, `move_up`, `move_down`, `jump`, `attack`, `dash`, `interact`, `special`, `map`, `quests`, `pause`. Defaults: WASD and arrows, Space, J, K, E, Q, M, Tab, Esc. Rebinds that pass `InputBindings.conflict` are stored in `user://settings.cfg` under `bindings` and applied to `InputMap` on boot. Rejected keys stay on the previous binding.
  - `settings.cfg` keys `music`, `sfx`, `fullscreen`, `bindings`. Fullscreen uses `DisplayServer.window_set_mode` immediately.
  - Title buttons: Yangi o‘yin, Davom ettirish, Sozlamalar, Chiqish. Davom ettirish disabled when `read_save` is not ok. Yangi o‘yin calls `may_replace` and asks with the line `"Saqlangan o‘yin almashtirilsinmi?"` when `needs_confirm` is true.
  - `run/main_scene` is the title scene.

- [ ] **Step 1: Write the failing test**

Assert `ProjectSettings.get_setting("application/run/main_scene")` contains `title.tscn` and that action `pause` exists. Load `title.tscn` and assert it has buttons named `NewGame`, `Continue`, `Settings`, `Quit`.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, main scene empty or scene missing.

- [ ] **Step 3: Implement autoloads and the three menus**

Settings sliders write `settings.cfg` keys `music`, `sfx`, and `fullscreen` through `ConfigFile`. Rebind uses `InputBindings.conflict` and rejects the conflicting key without closing the menu. Pause buttons: Davom etish, Save point ga qaytish, Sozlamalar, Title. “Save point ga qaytish” loads `death_snapshot` of the last file and does not call `write_save` first. Chiqish quits the tree.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0. Also run the full `tests/run.gd` suite.

- [ ] **Step 5: Commit**

```powershell
git add game/project.godot game/scripts/managers game/scripts/ui game/scenes/main game/tests/test_boot.gd
git commit -m "feat: add title, settings, and pause flow"
```

### Task 10: Player scene

**Files:**
- Create: `game/scenes/player/player.tscn`
- Create: `game/scripts/gameplay/player.gd`
- Test: `game/tests/test_player_scene.gd`

**Interfaces:**
- Consumes: `MoveRules`, `AbilityRules`, `CombatRules`.
- Produces: `Player` `CharacterBody2D` with `grant_ability(id: String) -> void`, `take_damage(amount: int) -> void`, `begin_dash() -> void`, `health() -> int`, `abilities() -> Array`. Start health 5. `take_damage` uses `CombatRules.apply_player_damage` and stores `iframes_left`. `begin_dash()` sets those i-frames for `DASH_DURATION` when `dash_allowed`. Attack cooldown reads `ATTACK_COOLDOWN`; special reads `SPECIAL_COOLDOWN`. Damage numbers come from `CombatRules.attack_damage` against group `hurtbox`. Dash speed is `DASH_DISTANCE / DASH_DURATION`. A locked ability calls `GameState.show_hint("Hali ochilmagan")`.

- [ ] **Step 1: Write the failing test**

Instance `player.tscn`. `health()` is 5. `grant_ability("dash")` then `abilities()` contains `dash`. `take_damage(1)` sets health to 4. The next `take_damage(1)` leaves health at 4. `begin_dash()` then `take_damage(1)` leaves health at 4. Node is in group `player`.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, scene missing.

- [ ] **Step 3: Implement `Player`**

Jump uses `jump_allowed`. Wall climb only when `wall_climb_allowed`. Gravity is the project default. Do not put room or quest code on the player.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scenes/player game/scripts/gameplay/player.gd game/tests/test_player_scene.gd
git commit -m "feat: add the player controller"
```

### Task 11: Rooms, doors, shrines, pickups

**Files:**
- Create: `game/scripts/gameplay/door.gd`
- Create: `game/scripts/gameplay/save_point.gd`
- Create: `game/scripts/gameplay/shrine.gd`
- Create: `game/scripts/gameplay/pickup.gd`
- Create: `game/scripts/managers/room_loader.gd`
- Create: `game/scenes/rooms/g01.tscn` through the 25 ids from `WorldGraph.ids()`
- Create: `game/scenes/objects/door.tscn`, `save_point.tscn`, `shrine.tscn`, `pickup.tscn`
- Test: `game/tests/test_rooms.gd`

**Interfaces:**
- Consumes: `WorldGraph`, `DoorRules`, `SaveRules`, `QuestManager`, `WorldMapState`.
- Produces:
  - `RoomLoader.change_room(from_id: String, direction: String, state: Dictionary) -> Dictionary` keys `ok`, `room_id`, `reason`. On success `room_id` is the neighbor and `WorldMap.reveal` is called. On failure `room_id` stays `from_id` and `reason` is `DoorRules.deny_reason`.
  - Each room scene has `Marker2D` named `Spawn`, and `Camera2D` limits set to the room rect.
  - A `Door` child stores `direction`. Its target comes from `WorldGraph`, not from a hand-typed room id.
  - `SavePoint.room_id` is one of `SAVE_POINTS`. Interact writes `apply_save_point` and plays the hint `"Saqlandi"`.
  - `Shrine.ability` is `double_jump` in `g04`, `dash` in `c03`, `wall_climb` in `n02`, `special_attack` in `h02`. Interact calls `can_unlock` and `QuestManager.notify("ability_gained", ...)`.
  - Pickups: lore and shards with the ids from File Structure. Lore notifies `lore_changed`.
  - `c04` and `n03` each contain an `Area2D` named `InternalGate` whose requirement is `internal_gate`. Falling into `Pit` in those rooms sets the player position to `Spawn` and does not call `take_damage`.
  - `g01` shows the control lines once: `"WASD — yurish, Space — sakrash, J — hujum, E — muloqot, Esc — pauza"`, then sets `tutorial_seen` true on the save.

- [ ] **Step 1: Write the failing test**

For every id, `load("res://scenes/rooms/%s.tscn" % id)` is not null and the instance has `Spawn`. `RoomLoader.change_room("g06", "east", state_without_boss)` is `ok` false, reason `"Avval bossni yengish kerak"`, room stays `g06`. The same call with `root_warden` defeated is `ok` true and room `g07`. `h04` east without ending stays `h04`.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, first missing room scene.

- [ ] **Step 3: Implement loader, objects, and 25 rooms**

Rooms are `TileMapLayer` plus the objects the spec table names for that id. Enemies and bosses are spawned in Task 12; this task places `Marker2D` nodes named `EnemySpawn` with metadata `kind`, and `BossSpawn` in the four boss rooms. Main path from `g01` to `h05` is walkable in the tile map once the matching ability or boss gate is open. No east door requires an ability.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/gameplay game/scripts/managers/room_loader.gd game/scenes/rooms game/scenes/objects game/tests/test_rooms.gd
git commit -m "feat: add rooms, doors, and save points"
```

### Task 12: Enemies and bosses

**Files:**
- Create: `game/scripts/ai/enemy.gd`
- Create: `game/scripts/ai/boss.gd`
- Create: `game/scenes/enemies/qovoq.tscn`, `ninachi.tscn`, `ildiz_tish.tscn`, `spor.tscn`, `shoxchi.tscn`, `barg.tscn`, `qoriqchi.tscn`, `aks_soya.tscn`, `root_warden.tscn`, `echo.tscn`, `branch_king.tscn`, `forest_heart.tscn`
- Test: `game/tests/test_actors.gd`

**Interfaces:**
- Consumes: `EnemyBrain`, `EnemyCatalog`, `BossBrain`, `CombatRules`, group `player`.
- Produces: `Enemy` and `Boss` in group `hurtbox` with `apply_hit(kind: String) -> int` returning damage actually applied. Bosses start in `EnemyCatalog` max health. `forest_heart` exposes `set_window(open: bool)`. Phase 2 starts at `BossBrain.phase == 2` and speeds the existing pattern; it does not add a new attack id. Defeating a boss calls `QuestManager.notify("boss_defeated", { "boss": id })` and unblocks the east door by writing the id into the save’s `bosses_defeated`.

Archetype motion, one behavior each: `qovoq` walks; `ninachi` flies and dives; `ildiz_tish` pops up; `spor` spits a projectile in group `hurtbox` that damages the player for 1; `shoxchi` lunges; `barg` moves on a sine; `qoriqchi` walks and only `apply_hit("special")` reduces health; `aks_soya` blinks then hits. Boss patterns match the spec table: root slam and wave, echo dash copies, branch king charge, heart shield window.

- [ ] **Step 1: Write the failing test**

Instance `qoriqchi`. `apply_hit("normal")` returns 0 and health stays at its max. `apply_hit("special")` returns 2. Instance `forest_heart`. With window closed, special returns 0. With window open, special returns 2. `BossBrain` phase is 2 after health falls to half. Each catalog id’s scene loads.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, scene missing.

- [ ] **Step 3: Implement actors**

Contact damage to the player is 1 via `Player.take_damage`. Telegraph is a 0.35 s `alert` state before `attack`. `qoriqchi` patrol must leave a gap at least 48 px wide so the main path of `h01` is not sealed.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scripts/ai game/scenes/enemies game/tests/test_actors.gd
git commit -m "feat: add enemies and boss fights"
```

### Task 13: HUD, map, dialogue, endings

**Files:**
- Create: `game/scenes/ui/hud.tscn`
- Create: `game/scenes/ui/map.tscn`
- Create: `game/scenes/ui/quest_log.tscn`
- Create: `game/scenes/ui/dialogue.tscn`
- Create: `game/scenes/main/ending.tscn`
- Create: `game/scripts/ui/hud.gd`
- Create: `game/scripts/ui/map_view.gd`
- Create: `game/scripts/ui/quest_log.gd`
- Create: `game/scripts/ui/dialogue_box.gd`
- Create: `game/scripts/ui/ending.gd`
- Create: `game/data/dialogue/lines.json`
- Test: `game/tests/test_ui.gd`

**Interfaces:**
- Consumes: `QuestManager`, `WorldMapState`, `WorldGraph`, `EndingRules`, `SaveRules.continue_target`.
- Produces:
  - `class_name EndingScreen` with `text_for(ending: String) -> String`. `seal` returns `"Yurak muhrlandi. O‘rmon saqlanadi."`. `release` returns `"Aks-sado erkin. O‘rmon jonlandi."`.
  - `class_name MapView` with `revealed_count(revealed: Array) -> int`.
  - HUD shows health and owned abilities. Map (`map` action) draws all 25 ids, highlights `WorldMap.current()`, and only fills revealed rooms. Quest log (`quests` action) shows `active_id` and every `done` quest.
  - Dialogue sets mode `dialogue`. The `h04` lines offer choice ids `seal` and `release`. Choosing calls `EndingRules.choose` and `notify("ending_chosen", ...)`.
  - Button `ToTitle` returns to the title. Continue when `continue_target` is `"ending"` opens `ending.tscn` and does not instance `h05`.
  - When a boss notify stores `forest_heart` and the save ending is already `seal` or `release`, write the save, then change to `ending.tscn`.

- [ ] **Step 1: Write the failing test**

`lines.json` has choice ids `seal` and `release`. `EndingScreen.text_for("seal")` equals the seal sentence above. `text_for("release")` equals the release sentence. `MapView.revealed_count(["g01"])` is 1.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero.

- [ ] **Step 3: Implement the UI scenes**

Boss health bar on the HUD is visible only while a `Boss` is in the tree. Door deny reasons already produced by `DoorRules` are shown through `GameState.show_hint`.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add game/scenes/ui game/scenes/main/ending.tscn game/scripts/ui game/data/dialogue game/tests/test_ui.gd
git commit -m "feat: add map, quests, dialogue, and endings"
```

### Task 14: Art, audio, and settings polish

**Files:**
- Create: `game/tools/make_art.py`
- Create: `game/assets/sprites/` PNGs from that script
- Create: `game/assets/audio/sfx/` and `game/assets/audio/music/` WAVs from `game/tools/make_audio.py`
- Modify: player, enemies, rooms, and `AudioManager` to reference those streams
- Test: `game/tests/test_assets.gd`

**Interfaces:**
- Consumes: `AudioManager.play_sfx` / `play_music`.
- Produces: a 32×32 player sheet, one 16×16 sprite per enemy id and boss id, a tileset image. WAV files: `hit.wav`, `jump.wav`, `save.wav`, `music_grove.wav`, `music_boss.wav`. `play_sfx("missing")` returns without an error. Fullscreen stays the Task 9 setting.

- [ ] **Step 1: Write the failing test**

Each generated PNG starts with `\x89PNG` and each WAV starts with `RIFF`. Load `res://scripts/managers/audio_manager.gd`, call `play_sfx("missing")`, and treat a normal return as a pass.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero, files missing.

- [ ] **Step 3: Generate assets and wire them**

Python stdlib only. Palette: grove green, cave blue, canopy amber, heart violet, on a dark background. Loop music by restarting the stream when it finishes. Volume sliders use the `Music` and `SFX` audio buses.

- [ ] **Step 4: Run test to verify it passes**

Expected: exit 0. Run the whole suite.

- [ ] **Step 5: Commit**

```powershell
git add game/tools/make_art.py game/tools/make_audio.py game/assets game/tests/test_assets.gd
git commit -m "feat: add original sprites and audio"
```

### Task 15: Docs, export preset, and acceptance checklist

**Files:**
- Create: `README.md`
- Create: `game/docs/GDD.md`
- Create: `game/docs/controls.md`
- Create: `game/docs/changelog.md`
- Create: `game/docs/test-checklist.md`
- Create: `game/export_presets.cfg`
- Test: `game/tests/test_docs.gd`

**Interfaces:**
- Consumes: the running game from Tasks 1–14.
- Produces: README with the Godot version string from `Godot.exe --version`, the headless test command, and the play command `tools\godot\Godot.exe --path game`. GDD is a one-page summary that points at the spec and lists the 25 room ids, 8 enemies, 4 bosses, 10 quests, and 2 endings. `controls.md` lists the default keys from Task 9. Checklist copies the spec’s manual list: title, pause, both endings, save/load, corrupt save left in place, 1280×720, muted audio. Export preset name `Linux` targets `export/linux/echoes.x86_64`. Docs test only checks these files exist and that `GDD.md` contains `g01` and `forest_heart`.

- [ ] **Step 1: Write the failing test**

`FileAccess.file_exists` for `res://docs/GDD.md` and `res://docs/test-checklist.md`. Read the GDD text and check that it contains `g01` and `forest_heart`.

- [ ] **Step 2: Run test to verify it fails**

Expected: non-zero.

- [ ] **Step 3: Write the docs and the Linux preset**

Changelog first entry is the playable acceptance build. Do not claim a Linux machine was tested. Do not commit `export/` binaries.

- [ ] **Step 4: Run test to verify it passes**

Run the full suite. Expected: exit 0.

- [ ] **Step 5: Commit**

```powershell
git add README.md game/docs game/export_presets.cfg game/tests/test_docs.gd
git commit -m "docs: add GDD, controls, and acceptance checklist"
```

## Spec coverage

- Architecture, viewport, autoloads: Tasks 1 and 9.
- Four abilities and deny copy: Tasks 2, 7, 10, 11.
- 25 rooms, save points, shards, internal gates: Tasks 6 and 11.
- Eight enemies, four bosses, phase at half health: Tasks 8 and 12.
- Ten quests, retroactive credit, shards do not finish the game: Task 3 and Task 13.
- Two endings, continue shows the ending: Tasks 4, 5, and 13.
- Title, settings, pause, tutorial, Uzbek hints: Tasks 9 and 11.
- Corrupt save and death reload: Task 5.
- New-game confirm: Tasks 4 and 9.
- Art, audio, missing-stream safety: Task 14.
- README, GDD, checklist, Linux preset: Task 15.
