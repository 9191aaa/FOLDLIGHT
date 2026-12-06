extends SceneTree

## README captures for 3.19.1: the real endless scene with a staged late-game
## loadout (six Lv.5 weapons, three bosses including the mirror moth).
const OUTPUT := "res://captures/readme_3191"
const BOSSES: Array[StringName] = [&"mirror_moth", &"tide_loom_mother", &"eclipse_twin_bells"]
const OFFSETS: Array[Vector2] = [Vector2(-560, -260), Vector2(600, -220), Vector2(40, 400)]
const CROWD := [&"drifter", &"paper_drifter", &"ram", &"drifter", &"paper_drifter", &"drifter"]


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	var profile := root.get_node("ProfileManager") as FoldlightProfileManager
	profile.persistence_enabled = false
	profile.profile["roguelite"]["prologue_complete"] = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	change_scene_to_file("res://scenes/main.tscn")
	await _settle()
	var game := current_scene as FoldlightGame
	game.rogue_session.persist_profile = false
	game.rogue_session.presentation.endless_requested.emit()
	await _settle()
	var slice := current_scene as FoldlightEndlessSliceRuntime
	slice.player.set_debug_invincible(true)
	await create_timer(1.0).timeout
	# Late-run ledger: level 23 with every level-up already claimed, 12:40 sailed.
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
			"boss_options": {"health_scale": 1.2, "endless_roam": true, "arena_pressure": false,
				"intensity_tier": 3, "intro_delay": float(index) * 0.65,
				"local_arena": Rect2(point - Vector2(900, 700), Vector2(1800, 1400)).intersection(slice.controller.map_definition.bounds)},
		})
	var spawned := slice.combat_runtime.spawn_directed_wave(entries)
	print("BOSSES_SPAWNED %d" % spawned.size())
	var crowd: Array[Dictionary] = []
	for index in 18:
		var angle := TAU * float(index) / 18.0
		crowd.append({"enemy_id": CROWD[index % CROWD.size()], "spawn_position": origin + Vector2.from_angle(angle) * (520.0 + 160.0 * float(index % 3))})
	print("CROWD_SPAWNED %d" % slice.combat_runtime.spawn_directed_wave(crowd).size())
	for second in 6:
		await _wait(slice, 1.2)
		await _save("combat_%02d" % second)
	Input.action_press(&"fold")
	await _wait(slice, 1.6)
	await _save("fold_hold")
	Input.action_release(&"fold")
	await create_timer(0.12).timeout
	await _save("fold_release")
	await _wait(slice, 0.9)
	await _save("after_release")
	slice._navigation.call("_toggle_map")
	slice._refresh_hud()
	await _wait(slice, 0.4)
	await _save("map_expanded")
	print("FOLDLIGHT_README_CAPTURE: DONE")
	quit(0)


func _wait(slice: FoldlightEndlessSliceRuntime, seconds: float) -> void:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		var ui := slice.presentation
		if ui.screen_kind == &"reward" and not ui._reward_buttons.is_empty() and not ui._reward_buttons[0].disabled:
			print("AUTO_CLAIM reward")
			ui._reward_buttons[0].pressed.emit()


func _settle() -> void:
	for i in 3:
		await process_frame


func _save(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var destination := ProjectSettings.globalize_path(OUTPUT).path_join(name + ".png")
	var error := root.get_texture().get_image().save_png(destination)
	print(("CAPTURED " if error == OK else "FAILED ") + destination)
