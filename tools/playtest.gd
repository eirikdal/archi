extends SceneTree
## Run with --headless --fixed-fps 60 --script res://tools/playtest.gd
## Append -- --audit to exercise round endings, retries, and sprite checks.

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, description: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", description)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	seed(1)
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	if change_scene_to_file(main) != OK:
		quit(1)
		return
	await scene_changed
	var start := current_scene.find_child("StartButton") as Button
	_check(start != null and start.is_visible_in_tree(), "Start is visible in the main scene tree")
	if start == null:
		quit(1)
		return
	start.pressed.emit()
	await scene_changed
	await _frames(10)
	var player := current_scene.get_node("Player") as CharacterBody2D
	var boss_hp := current_scene.get_node("SteamTankBoss/Health")
	var player_hp := player.get_node("Health")
	var hud := current_scene.get_node("PlayerHealthBar/Control/Bar") as ProgressBar
	var spawn := player.position
	var view := player.get_node("Camera2D") as Camera2D
	var horizon := view.global_position.y
	var actor := player.get_node("GFX/AnimatedSprite2D") as AnimatedSprite2D
	if "--audit" in OS.get_cmdline_user_args():
		_inspect_frames(player.get_node("GFX/AnimatedSprite2D"))
		_inspect_frames(current_scene.get_node("SteamTankBoss/Sprite"))
	_check(player.is_on_floor(), "Start enters the arena and the player lands")
	Input.action_press("move_left")
	await _frames(5)
	Input.action_release("move_left")
	_check(player.position.x < spawn.x, "Move left")
	_check(actor.animation == &"running", "Ground movement plays the run cycle")
	Input.action_press("move_right")
	Input.action_press("jump")
	await _frames(5)
	Input.action_release("jump")
	Input.action_release("move_right")
	_check(player.position.y < spawn.y, "Jump")
	_check(actor.animation == &"jumping" and is_equal_approx(view.global_position.y, horizon),
			"Jump uses an airborne pose and keeps the horizon steady")
	await _frames(45)
	_check(player.is_on_floor(), "Land after jumping")
	_check(not current_scene.duel_started and not current_scene.get_node("SteamTankBoss").is_physics_processing(), "Tank remains idle during the forest crossing")
	_check(not boss_hp.apply_damage(4), "Dormant tank cannot take damage")
	await _enter_duel_for_test()
	var before: int = boss_hp.current
	Input.action_press("shoot")
	await _frames(2)
	Input.action_release("shoot")
	await _frames(15)
	_check(boss_hp.current < before, "Firing at the tank reduces its health")
	for tick in 360:
		if player_hp.current < player_hp.max_health:
			break
		await physics_frame
	_check(player_hp.current == player_hp.max_health - 25 and hud.value == player_hp.current,
			"A missed dodge costs exactly 25 HP and updates the HUD")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(current_scene != null and current_scene.scene_file_path == "res://ui/MainMenu.tscn",
			"Cancel returns to the menu")

	if "--audit" in OS.get_cmdline_user_args():
		await _audit_crossing()
		await _audit_fight()
	unload_current_scene()
	# Give the dummy audio driver time to release streaming resources.
	OS.delay_msec(100)
	await _frames(3)
	print("PLAYTEST COMPLETE, %d failed assertions (engine errors checked separately)" % failures)
	quit(1 if failures else 0)


func _inspect_frames(sprite: AnimatedSprite2D) -> void:
	var frames := sprite.sprite_frames
	for clip in frames.get_animation_names():
		var sizes: Array[String] = []
		var edge_frames: Array[int] = []
		for index in frames.get_frame_count(clip):
			var texture := frames.get_frame_texture(clip, index)
			var image := texture.get_image() if texture else null
			if image == null or not image.get_used_rect().has_area():
				_check(false, "%s/%s frame %d has visible pixels" % [sprite.name, clip, index])
				continue
			var rect := image.get_used_rect()
			var size := (Vector2(rect.size) * sprite.global_scale.abs()).round()
			sizes.append("%dx%d" % [size.x, size.y])
			if (rect.position.x == 0 or rect.position.y == 0
					or rect.end.x == image.get_width() or rect.end.y == image.get_height()):
				edge_frames.append(index)
		# Touching an edge can be intentional. Report it for visual review.
		print("ART %s/%s | visible size in world pixels %s | touches edge %s" % [
			sprite.name, clip, sizes, edge_frames])


func _result_title() -> Label:
	var result := current_scene.get_node_or_null("RoundResult")
	return result.find_child("ResultTitle", true, false) as Label if result else null


func _projectile_count() -> int:
	var count := 0
	for child in current_scene.get_children():
		if child is Bullet or child is TankShell:
			count += 1
	return count


func _check_fresh_round(description: String) -> void:
	var player := current_scene.get_node_or_null("Player") as CharacterBody2D
	var boss := current_scene.get_node_or_null("SteamTankBoss") as SteamTankBoss
	_check(player != null and boss != null, description + ": both combatants exist")
	if not player or not boss:
		return
	var hp := player.get_node("Health") as Health
	var camera := player.get_node("Camera2D") as Camera2D
	var hud := current_scene.get_node("PlayerHealthBar/Control/Bar") as ProgressBar
	_check(hp.current == hp.max_health and boss.health.current == boss.health.max_health
			and hud.value == hp.current, description + ": both combatants and HUD at full health")
	_check(player.is_in_group("player") and get_nodes_in_group("player").size() == 1,
			description + ": exactly one player target")
	var tank_count := 0
	for child in current_scene.get_children():
		if child is SteamTankBoss:
			tank_count += 1
	_check(tank_count == 1 and _projectile_count() == 0, description + ": one tank and no old projectiles")
	_check(is_equal_approx(Engine.time_scale, 1.0) and camera.is_current()
			and camera.zoom.is_equal_approx(Vector2(2.25, 2.25))
			and camera.offset.is_zero_approx(), description + ": camera and time scale reset")
	var title := _result_title()
	_check(title != null and not title.is_visible_in_tree(), description + ": result hidden")


func _start_round(enter_duel := true) -> void:
	seed(1)
	current_scene.find_child("StartButton").pressed.emit()
	await process_frame
	await _frames(10)
	if enter_duel:
		await _enter_duel_for_test()


func _enter_duel_for_test() -> void:
	var player := current_scene.get_node("Player") as PlayerBase
	player.position.x = current_scene.crossing.BRIDGE_X
	await _frames(10)


func _audit_crossing() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var player := game.get_node("Player") as PlayerBase
	var boss := game.get_node("SteamTankBoss") as SteamTankBoss
	_check(not game.duel_started and player.position.x < 10.0, "Mission opens on the forest trail")
	_check(game.get_node("Music") is AudioStreamPlayer, "Music stays audible away from the start")
	var first_scout: StaticBody2D
	for child in game.crossing.get_children():
		if child.get_script() == game.crossing.ScoutScript:
			first_scout = child
			break
	_check(first_scout != null and first_scout.collision_layer == 0,
			"Scouts beyond the camera cannot be cleared before they appear")
	Input.action_press("move_right")
	await _frames(180)
	_check(player.position.x < 210.0 and player.position.x > 170.0, "The first log blocks walking and teaches jumping")
	var elapsed := 180
	Input.action_press("jump")
	await _frames(1)
	Input.action_release("jump")
	for tick in 360:
		await physics_frame
		elapsed += 1
		if player.health.current < player.health.max_health:
			break
	_check(player.health.current == 90, "Scout contact deals 10 damage")
	_check(first_scout != null and first_scout.collision_layer == 2, "Visible scout becomes a target")
	Input.action_press("shoot")
	var next_log := 1
	for tick in 3800:
		await physics_frame
		elapsed += 1
		if next_log < game.crossing.LOGS.size():
			var x: float = game.crossing.LOGS[next_log]
			if player.position.x > x - 48.0 and player.is_on_floor():
				Input.action_press("jump")
				await _frames(1)
				Input.action_release("jump")
				next_log += 1
		if game.duel_started:
			break
	Input.action_release("move_right")
	Input.action_release("shoot")
	print("MISSION approach %.1fs | HP %d | scouts defeated %d" % [elapsed / 60.0, player.health.current, game.crossing.defeated_scouts])
	_check(game.crossing.pickup_collected and game.crossing.healed_amount == 10, "First aid reports the actual 10 HP restored")
	_check(player.health.current == player.health.max_health, "First aid restores the scout damage and updates health")
	_check(game.crossing.defeated_scouts > 0, "Player bullets defeat forest scouts")
	_check(game.duel_started and boss.is_physics_processing() and boss.health.current == boss.health.max_health,
			"Walking onto the bridge activates a full-health tank")
	if game.duel_started:
		var mission_finish := Engine.get_physics_frames()
		await _finish_round(true, true)
		print("MISSION complete in %.1fs simulated (including result checks)" % [(elapsed + Engine.get_physics_frames() - mission_finish) / 60.0])
	var prior := game.get_instance_id()
	await _send_key(KEY_R)
	await _frames(10)
	_check(current_scene.get_instance_id() != prior and not current_scene.duel_started
		and not current_scene.crossing.pickup_collected and current_scene.crossing.defeated_scouts == 0,
		"R creates a new mission and resets the forest, pickup and scouts")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _send_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame


func _at_menu() -> bool:
	return current_scene != null and current_scene.scene_file_path == "res://ui/MainMenu.tscn"


func _audit_fight() -> void:
	var isolated_health := Health.new()
	root.add_child(isolated_health)
	var isolated_deaths := [0]
	isolated_health.died.connect(func(): isolated_deaths[0] += 1)
	isolated_health.apply_damage(isolated_health.max_health)
	isolated_health.apply_damage(1)
	_check(isolated_deaths[0] == 1, "Health emits died once even outside a round")
	isolated_health.queue_free()

	if not _at_menu():
		return
	await _start_round()
	_check_fresh_round("Slide trial")
	var player := current_scene.get_node("Player") as CharacterBody2D
	var tank := current_scene.get_node("SteamTankBoss") as SteamTankBoss
	var slide_hp := player.get_node("Health") as Health
	var spawn := player.position
	var dip := 0.0
	Input.action_press("slide")
	await _frames(2)
	Input.action_release("slide")
	_check(player.get_node("GFX/AnimatedSprite2D").animation == &"sliding", "Slide has its own low pose")
	var hit_accepted := slide_hp.apply_damage(12)
	_check(not hit_accepted and slide_hp.current == slide_hp.max_health,
			"Slide temporarily protects against damage")
	for tick in 35:
		await physics_frame
		dip = maxf(dip, player.position.y - spawn.y)
	_check(dip <= 0.5 and player.is_on_floor(),
			"Slide stays on the floor (max dip %.2f px)" % dip)
	_check(player.position.x - spawn.x > 50.0 and player.position.x > tank.position.x,
			"Slide travels past the tank (%.1f px)" % (player.position.x - spawn.x))
	_check(not tank.sprite.flip_h, "Tank faces right after the player slides behind it")
	for tick in 230:
		if slide_hp.current < slide_hp.max_health:
			break
		await physics_frame
	_check(slide_hp.current == slide_hp.max_health - 25,
			"A tank shell costs the same 25 HP from the right")
	# Move through the tank on the right-side warning. Its direction is locked.
	for tick in 200:
		await physics_frame
		if tank._state == "windup":
			break
	_check(tank._state == "windup" and tank._shot_dir.x > 0.0
		and tank._remaining > 0.6, "Right-side warning locks an early ray")
	var locked_origin := tank._shot_origin
	var locked_dir := tank._shot_dir
	var prior_hp := slide_hp.current
	for tick in 110:
		await physics_frame
		if tank._urgent:
			break
	Input.action_press("move_left")
	await _frames(1)
	await _send_key(KEY_SHIFT)
	Input.action_release("move_left")
	for tick in 90:
		await physics_frame
		if tank._state == "counter":
			break
	_check(tank._state == "counter" and slide_hp.current == prior_hp
		and player.position.x < tank.position.x, "Timed Shift dodges the right-side lane")
	_check(tank._shot_origin == locked_origin and tank._shot_dir == locked_dir,
		"Crossing the tank leaves the committed ray unchanged")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(_at_menu(), "Esc during gameplay returns to menu")
	if not _at_menu():
		return
	await _start_round()

	# Natural loss, natural victory, and another loss on successive fresh lives.
	for round_index in 3:
		_check_fresh_round("Round %d" % (round_index + 1))
		if not await _finish_round(round_index == 1, round_index != 2):
			return
		var prior := current_scene.get_instance_id()
		if round_index == 1:
			await _send_key(KEY_R)
		else:
			current_scene.find_child("RetryButton", true, false).pressed.emit()
			await process_frame
		await _frames(10)
		_check(current_scene.get_instance_id() != prior and current_scene.scene_file_path == "res://scenes/Game.tscn",
				"Retry %d creates a new arena" % (round_index + 1))
		if current_scene.get_instance_id() == prior or _at_menu():
			return
		seed(1)
		await _enter_duel_for_test()
	_check_fresh_round("Round after third consecutive retry")

	# Trigger a lethal hit to exercise the narrow window during the tank finale.
	var boss := current_scene.get_node("SteamTankBoss") as SteamTankBoss
	boss.health.apply_damage(boss.health.current)
	for tick in 240:
		await process_frame
		if Engine.time_scale <= 0.5:
			break
	_check(Engine.time_scale <= 0.5, "Tank death enters slow motion")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(_at_menu() and is_equal_approx(Engine.time_scale, 1.0),
			"Esc during the tank finale restores normal menu speed")
	if not _at_menu():
		return
	await _start_round()
	_check_fresh_round("Start after interrupted finale")
	current_scene.get_node("Player/Health").apply_damage(10000)
	await _frames(5)
	var falling_title := _result_title()
	_check(falling_title != null and not falling_title.is_visible_in_tree(),
			"Player fall is in progress before results")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(_at_menu() and is_equal_approx(Engine.time_scale, 1.0),
			"Esc during the player fall restores normal menu speed")
	if not _at_menu():
		return
	await _start_round()
	_check_fresh_round("Start after interrupted player fall")
	current_scene.get_node("Player/Health").apply_damage(10000)
	await _frames(30)
	var title := _result_title()
	var menu := current_scene.find_child("MenuButton", true, false) as Button
	_check(title != null and title.is_visible_in_tree() and menu != null
			and menu.is_visible_in_tree(), "Defeat exposes a Menu button")
	if menu != null:
		menu.pressed.emit()
		await _frames(5)
		_check(_at_menu() and is_equal_approx(Engine.time_scale, 1.0),
				"Result Menu button returns to menu")


func _finish_round(win: bool, shooting: bool) -> bool:
	var player := current_scene.get_node("Player") as CharacterBody2D
	var hp := player.get_node("Health") as Health
	var boss := current_scene.get_node("SteamTankBoss") as SteamTankBoss
	var boss_hp := boss.health
	# Arrays allow signal callbacks to update counters shared with the audit.
	var deaths := [0, 0, 0]
	hp.died.connect(func(): deaths[0] += 1)
	boss_hp.died.connect(func(): deaths[1] += 1)
	boss.defeated.connect(func(): deaths[2] += 1)
	if shooting:
		Input.action_press("shoot")
	var clean_dodges := 0
	var jumped := false
	var previous_state := ""
	var armored_hp := boss_hp.current
	for tick in 2400:
		await physics_frame
		if win and is_instance_valid(boss):
			if boss._state == "windup" and boss._remaining <= 0.18 and not jumped:
				jumped = true
				await _send_key(KEY_SPACE)
			if boss._state == "counter" and previous_state != "counter":
				clean_dodges += 1
				jumped = false
			previous_state = boss._state
		var title := _result_title()
		if title != null and title.is_visible_in_tree():
			break
	Input.action_release("shoot")
	if win:
		_check(clean_dodges > 0 and hp.current == hp.max_health, "Timed jump opens counterattack without damage")
	elif shooting:
		_check(boss_hp.current > 0 and boss_hp.current < armored_hp, "Holding fire from spawn loses against the armor")
	var result := _result_title()
	print("ROUND outcome | player HP %d | deaths %s" % [hp.current, deaths])
	var expected := "Victory" if win else "Defeat"
	var correct := result != null and result.is_visible_in_tree() and result.text.to_lower() == expected.to_lower()
	_check(correct, "Natural " + expected.to_lower() + " displays " + expected)
	_check(deaths == ([0, 1, 1] if win else [1, 0, 0]),
			expected + ": one death signal and victory follows tank defeated")
	if not correct:
		return false
	await _frames(5)
	var camera := player.get_node("Camera2D") as Camera2D
	_check(camera.zoom.is_equal_approx(Vector2(2.25, 2.25)), expected + ": normal framing after round")
	var old_position := player.position
	var old_hp := hp.current
	var old_boss_hp := boss_hp.current if is_instance_valid(boss_hp) else -1
	var spawned := [0]
	var observe_projectiles := func(node: Node):
		if node is Bullet or node is TankShell:
			spawned[0] += 1
	node_added.connect(observe_projectiles)
	hp.apply_damage(10000)
	if is_instance_valid(boss_hp):
		boss_hp.apply_damage(10000)
	Input.action_press("move_left")
	Input.action_press("jump")
	Input.action_press("shoot")
	await _frames(120)
	Input.action_release("move_left")
	Input.action_release("jump")
	Input.action_release("shoot")
	node_added.disconnect(observe_projectiles)
	_check(player.position.is_equal_approx(old_position), expected + ": player cannot move after outcome")
	_check(spawned[0] == 0, expected + ": neither combatant fires after outcome")
	_check(hp.current == old_hp and (not is_instance_valid(boss_hp) or boss_hp.current == old_boss_hp),
			expected + ": damage disabled after outcome")
	_check(deaths == ([0, 1, 1] if win else [1, 0, 0]),
			expected + ": repeated damage cannot emit another death")
	var retry := current_scene.find_child("RetryButton", true, false) as Button
	_check(retry != null and retry.is_visible_in_tree() and not retry.disabled,
			expected + ": Retry button available")
	return retry != null
