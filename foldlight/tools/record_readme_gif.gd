extends SceneTree

## Gameplay clip for the README GIF. Run with Godot's movie writer, e.g.
##   godot --path . --write-movie clip.avi --fixed-fps 30 --resolution 1280x720 -s res://tools/record_readme_gif.gd
## The real endless scene with a staged late-game loadout (six Lv.5 weapons,
## two bosses, a ring of ordinary enemies). Scripted inputs move the moth,
## hold Fold to store bullets, then release to return them.
## Prints CLIP_START/CLIP_END frame numbers so the clip can be trimmed.
const BOSSES: Array[StringName] = [&"mirror_moth", &"tide_loom_mother"]
const OFFSETS: Array[Vector2] = [Vector2(-520, -230), Vector2(540, -200)]
const CROWD := [&"drifter", &"paper_drifter", &"ram", &"drifter", &"paper_drifter", &"drifter"]


func _initialize() -> void:
	call_deferred("_record")


func _record() -> void:
	var profile := root.get_node("ProfileManager") as FoldlightProfileManager
	profile.persistence_enabled = false
	profile.profile["roguelite"]["prologue_complete"] = true
	change_scene_to_file("res://scenes/main.tscn")
	await _frames(3)
	var game := current_scene as FoldlightGame
	game.rogue_session.persist_profile = false
	game.rogue_session.presentation.endless_requested.emit()
	await _frames(3)
	var slice := current_scene as FoldlightEndlessSliceRuntime
	slice.player.set_debug_invincible(true)
	slice.player.fold_released.connect(func(count: int, charge: float) -> void: print("FOLD_RELEASED captured=%d charge=%.2f" % [count, charge]))
	await _frames(30)
	var ev := slice.controller.evolution
	ev.survival_seconds = 760.0
	ev.experience_level = 23
	ev.experience_claimed_levels = 22
	ev.experience_in_level = 410
	ev.experience_total = 14200
	ev.experience_changed.emit(ev.get_experience_snapshot())
	ev.enemy_evolution_changed.emit(ev.get_enemy_snapshot())
	slice.controller.defeated_total = 386
	var director := slice._boss_director
	director._wave = 4
	director._next_level = 28
	director._level = 23
	director._clock = 760.0
	director._last_clear = 760.0
	for weapon in FoldlightRogueContentCatalog.WEAPONS:
		slice.player.weapon_mount.equip(weapon, 5)
	var origin := slice.player.global_position
	var entries: Array[Dictionary] = []
	for index in BOSSES.size():
		var point := origin + OFFSETS[index]
		entries.append({
			"boss_id": BOSSES[index], "is_boss": true, "boss_wave": 4, "threat_cost": 12,
			"spawn_position": point, "position": point,
			"role": FoldlightRogueEnemyDefinition.EnemyRole.BOSS,
			"boss_options": {"health_scale": 1.4, "endless_roam": true, "arena_pressure": false,
				"intensity_tier": 3, "intro_delay": float(index) * 0.5,
				"local_arena": Rect2(point - Vector2(900, 700), Vector2(1800, 1400)).intersection(slice.controller.map_definition.bounds)},
		})
	slice.combat_runtime.spawn_directed_wave(entries)
	var crowd: Array[Dictionary] = []
	for index in 16:
		var angle := TAU * float(index) / 16.0
		crowd.append({"enemy_id": CROWD[index % CROWD.size()], "spawn_position": origin + Vector2.from_angle(angle) * (500.0 + 150.0 * float(index % 3))})
	slice.combat_runtime.spawn_directed_wave(crowd)
	# Let the bosses arrive and the first volleys fill the screen.
	await _play(slice, 75)
	print("CLIP_START %d" % Engine.get_process_frames())
	await _move(slice, &"move_right", 40)
	await _fold(slice, 42, &"move_up")
	await _play(slice, 24)
	await _move(slice, &"move_left", 36)
	await _fold(slice, 48, &"move_down")
	await _play(slice, 30)
	await _move(slice, &"move_up", 24)
	await _fold(slice, 40, StringName())
	await _play(slice, 30)
	print("CLIP_END %d" % Engine.get_process_frames())
	quit(0)


func _fold(slice: FoldlightEndlessSliceRuntime, hold_frames: int, drift: StringName) -> void:
	_send_action(&"fold", true)
	if drift != StringName():
		Input.action_press(drift, 0.35)
	await _play(slice, hold_frames)
	if drift != StringName():
		Input.action_release(drift)
	_send_action(&"fold", false)


func _move(slice: FoldlightEndlessSliceRuntime, action: StringName, frames: int) -> void:
	Input.action_press(action, 0.8)
	await _play(slice, frames)
	Input.action_release(action)


func _send_action(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


## Advance frames, claiming any level-up reward that would cover the screen.
func _play(slice: FoldlightEndlessSliceRuntime, frames: int) -> void:
	for i in frames:
		await process_frame
		var ui := slice.presentation
		if ui.screen_kind == &"reward" and not ui._reward_buttons.is_empty() and not ui._reward_buttons[0].disabled:
			ui._reward_buttons[0].pressed.emit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame
