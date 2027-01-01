extends SceneTree
## Run with --headless --fixed-fps 60 --script res://tools/playtest.gd
## Append -- --audit to exercise round endings, retries, and sprite checks.

var failures := 0
const ForestProp := preload("res://scenes/ForestProp.gd")
const Gear := preload("res://scripts/Gear.gd")
const Infantry := preload("res://scenes/enemies/ForestScout.gd")
const Tracer := preload("res://scenes/enemies/ForestShot.gd")
const Drone := preload("res://scenes/enemies/ForestDrone.gd")
const DawnRescue := preload("res://scenes/DawnRescue.gd")
const ForestRadio := preload("res://scenes/ForestRadio.gd")
const Banter := preload("res://scenes/Banter.gd")
const BridgeEpilogue := preload("res://scenes/BridgeEpilogue.gd")
const BusTrip := preload("res://scenes/BusTrip.gd")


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
	# Keep the simulated unlocks out of the player's real garage on every OS.
	Gear._loaded = true
	Gear._persistent = false
	seed(1)
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	if change_scene_to_file(main) != OK:
		quit(1)
		return
	await scene_changed
	var start := current_scene.find_child("StartButton") as Button
	_check(current_scene.find_child("SovaTuned", true, false) == null and start.has_focus(),
		"Start has focus and no equipment board is present on the title screen")
	_check(start != null and start.is_visible_in_tree(), "Start is visible in the main scene tree")
	if start == null:
		quit(1)
		return
	start.pressed.emit()
	await _frames(10)
	var intro := current_scene.find_child("StoryCutscene", true, false)
	_check(is_instance_valid(intro) and intro.stage.shot == "roof", "Start opens on the rooftop")
	_check(intro.stage.voice == "LVIV, UKRAINE", "The opening locates the rooftop in Ukraine")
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
	var radio := current_scene._radio as ForestRadio
	_check(radio.active and radio.sound.stream == radio.RADIO and radio.sound.bus == &"Effects"
		and not hud.is_visible_in_tree(), "Petro calls in the live forest before the HUD appears")
	if "--audit" in OS.get_cmdline_user_args():
		_inspect_frames(player.get_node("GFX/AnimatedSprite2D"))
		var tank_sprite := current_scene.get_node("SteamTankBoss/Sprite") as AnimatedSprite2D
		_inspect_frames(tank_sprite)
		var tank_frame := tank_sprite.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
		var art := Infantry.Art
		_check(tank_frame != null and tank_frame.atlas == art.PATROL_ART and tank_frame.region == Rect2(0, 0, 1536, 536)
			and tank_frame.atlas.resource_path.ends_with("field_army.png"),
			"Tank and riflemen use their distinct regions of the field army atlas")
		var scout_image := art.PATROL_ART.get_image()
		var poses_ok := art.WALK_FRAMES.size() == 4 and art.WALK_ANCHORS.size() == 4
		var prior_end := 0.0
		for index in art.WALK_FRAMES.size():
			var region: Rect2 = art.WALK_FRAMES[index]
			var anchor: Vector2 = art.WALK_ANCHORS[index]
			var bounds := scout_image.get_region(Rect2i(region)).get_used_rect()
			poses_ok = poses_ok and region.position.x >= prior_end and region.position.y > tank_frame.region.end.y
			poses_ok = poses_ok and region.has_point(anchor) and bounds.has_area()
			poses_ok = poses_ok and absf(float(bounds.end.y) + region.position.y - anchor.y) <= 6.0
			prior_end = region.end.x
		_check(poses_ok, "Four distinct rifleman walk poses contain art and share a grounded boot anchor")
		var sheet := Infantry.Art.SHEET.get_image()
		var occupied := true
		for row in 4:
			for pose in 4:
				var crop := Rect2i(Infantry.Art.region(row, pose))
				var mask := BitMap.new()
				mask.create_from_image_alpha(sheet.get_region(crop), 0.5)
				occupied = occupied and mask.get_true_bit_count() > 3000 and mask.get_true_bit_count() < crop.get_area() * 0.8
		_check(occupied, "All 16 specialist and drone frames have opaque art and transparent space")
		var gear := Weapon.GEAR.get_image()
		var regions := Weapon.MODULES.values() + [PlayerBase.GUARD_REGION, BridgeEpilogue.TRACTOR_REGION]
		for region: Rect2 in regions:
			var cutout := BitMap.new()
			cutout.create_from_image_alpha(gear.get_region(Rect2i(region)), 0.5)
			var coverage := cutout.get_true_bit_count() / region.get_area()
			_check(coverage > 0.3 and coverage < 0.96, "Equipment cutout has visible detail and transparency at %s" % region.position)
		_check(tank_sprite.transform.x.x < 0.0 and tank_sprite.flip_h, "New left-facing tank art keeps the existing facing convention")
	_check(player.is_on_floor(), "Start enters the arena and the player lands")
	Input.action_press("move_left")
	await _frames(5)
	Input.action_release("move_left")
	_check(player.position.x < spawn.x, "Move left")
	_check(radio.active, "The player can move during the call")
	_check(actor.animation == &"running", "Ground movement plays the run cycle")
	var control_key := InputEventKey.new()
	control_key.physical_keycode = KEY_CTRL
	control_key.pressed = true
	_check(not control_key.is_action("shoot"), "Control is not bound to fire")
	for fire_key: Key in [KEY_X, KEY_Z]:
		var move_event := InputEventKey.new()
		move_event.physical_keycode = KEY_RIGHT
		move_event.pressed = true
		var fire_event := InputEventKey.new()
		fire_event.physical_keycode = fire_key
		fire_event.pressed = true
		var volleys := [0]
		var count_volley := func(): volleys[0] += 1
		player._weapon.fired.connect(count_volley)
		var start_x: float = player.position.x
		Input.parse_input_event(move_event)
		Input.parse_input_event(fire_event)
		await _frames(20)
		_check(player.position.x > start_x and volleys[0] > 0,
			"Arrow movement and %s fire work together" % OS.get_keycode_string(fire_key))
		move_event.pressed = false
		fire_event.pressed = false
		Input.parse_input_event(move_event)
		Input.parse_input_event(fire_event)
		player._weapon.fired.disconnect(count_volley)
		await _frames(10)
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
	var ground_y := player.position.y
	Input.action_press("jump")
	await _frames(1)
	Input.action_release("jump")
	var tap_apex := ground_y
	for tick in 42:
		await physics_frame
		tap_apex = minf(tap_apex, player.position.y)
		if player.is_on_floor():
			break
	Input.action_press("jump")
	await _frames(2)
	var held_apex := ground_y
	for tick in 42:
		await physics_frame
		held_apex = minf(held_apex, player.position.y)
		if player.is_on_floor():
			break
	Input.action_release("jump")
	_check(ground_y - tap_apex > 20.0 and tap_apex - held_apex > 12.0,
		"A tap gives a useful short hop and holding jump rises higher (%.1f vs %.1f px)" % [ground_y - tap_apex, ground_y - held_apex])
	await _send_key(KEY_SPACE)
	await _frames(5)
	await _send_key(KEY_SPACE)
	await _frames(4)
	_check(player.velocity.y > -200.0, "A second airborne jump press cannot reuse consumed coyote time")
	for tick in 40:
		if player.velocity.y > 0.0 and player.position.y >= spawn.y - 22.0:
			break
		await physics_frame
	Input.action_press("jump")
	await _frames(9)
	Input.action_release("jump")
	_check(player.velocity.y < -150.0 and not player.is_on_floor(), "Jump pressed shortly before landing is buffered")
	for tick in 45:
		if player.velocity.y > 0.0 and player.position.y >= spawn.y - 22.0:
			break
		await physics_frame
	await _send_key(KEY_SHIFT)
	await _frames(7)
	_check(actor.animation == &"sliding" and player.is_on_floor(), "Slide pressed shortly before landing is buffered")
	await _frames(25)
	_check(not current_scene.duel_started and not current_scene.get_node("SteamTankBoss").is_physics_processing(), "Tank remains idle during the forest crossing")
	_check(not boss_hp.apply_damage(4), "Dormant tank cannot take damage")
	await _enter_duel_for_test()
	_check_health_labels(player as PlayerBase, hud)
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
	_check_health_labels(player as PlayerBase, hud)
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(current_scene != null and current_scene.scene_file_path == "res://ui/MainMenu.tscn",
			"Cancel returns to the menu")

	await _audit_opening_teamwork(false)
	await _audit_opening_teamwork(false, true)
	await _audit_two_hand_keys()
	await _audit_opening_teamwork(true)
	await _audit_claws()
	await _audit_precision()
	await _audit_environment()
	await _audit_banter()
	await _audit_gamepad()
	if "--audit" in OS.get_cmdline_user_args():
		await _audit_radio()
		await _audit_infantry()
		await _audit_crossing()
		await _audit_modules()
		await _audit_heroes()
		await _audit_signatures()
		await _audit_gear_powers()
		await _audit_reactions()
		await _audit_crossfire()
		await _audit_team_impact()
		await _audit_relay()
		await _audit_crouch()
		await _audit_high_routes()
		await _audit_fight()
		await _audit_garage()
		await _audit_campaign()
	unload_current_scene()
	# Give the dummy audio driver time to release streaming resources.
	OS.delay_msec(100)
	await _frames(3)
	print("PLAYTEST COMPLETE, %d failed assertions (engine errors checked separately)" % failures)
	quit(1 if failures else 0)


func _audit_garage() -> void:
	if not _at_menu():
		return
	_check(Gear.unlocked("wide") and Gear.unlocked("tuned") and Gear.unlocked("brakes")
		and not Gear.unlock("wide"), "All three mission rewards are banked exactly once")
	await _start_round(false)
	current_scene.player_health.apply_damage(999)
	await _frames(45)
	var ended := current_scene
	_check(ended.garage.is_visible_in_tree() and ended.retry_button.has_focus() and not ended.next_button.visible,
		"Forest defeat enters the garage automatically with Retry focused")
	_check(ended.garage.get_global_rect().encloses(ended.menu_button.get_global_rect()),
		"Garage actions fit inside the viewport")
	await _send_key(KEY_B)
	_check(current_scene == ended and not ended.duel_started, "Debug shortcut cannot skip the forest")
	await _send_key(KEY_DOWN)
	await _send_key(KEY_DOWN)
	await _send_key(KEY_ENTER)
	_check(Gear.equipped("Sova") == "wide", "Enter equips the wider catch")
	await _send_key(KEY_UP)
	await _send_key(KEY_ENTER)
	_check(Gear.equipped("Sova") == "standard" and Gear.unlocked("wide"),
		"Restoring Mirror Wing keeps the unlocked attachment")
	await _send_key(KEY_DOWN)
	await _send_key(KEY_DOWN)
	await _send_key(KEY_ENTER)
	await _send_key(KEY_RIGHT)
	await _send_key(KEY_ENTER)
	_check(Gear.equipped("Sova") == "tuned" and Gear.equipped("Rys") == "brakes",
		"Keyboard equips both follow-ups independently")
	await _send_key(KEY_ESCAPE)
	await _frames(3)
	_check(_at_menu(), "Escape leaves the garage for the title screen")

	await _frames(5)
	await _start_round()
	var game := current_scene
	_check(game.player.sova_gear == "tuned" and game.player.rys_gear == "brakes",
		"Garage changes apply to both heroes on Start")
	game.player.switch_hero("Rys")
	game.player._weapon.set_power("Freeze")
	game.player_health.apply_damage(999)
	await _frames(45)
	_check(not game.get_node("RoundResult/Garage/%GearRewards").visible, "Already owned gear is not announced again")
	await _send_key(KEY_B)
	await _frames(12)
	game = current_scene
	_check(game.player.sova_gear == "tuned" and game.player.rys_gear == "brakes"
		and game.player.hero_id == "Rys" and game.player._weapon.power == "Freeze",
		"Bridge rematch keeps hero, field weapon and both garage choices")
	game.player_health.apply_damage(999)
	await _frames(45)
	game.retry_button.pressed.emit()
	await _frames(12)
	game = current_scene
	_check(game.player.sova_gear == "tuned" and game.player.rys_gear == "brakes"
		and game.player.hero_id == "Sova" and game.player._weapon.power == "Rifle",
		"Mission retry keeps garage choices and resets field gear")


func _ride_input(key: Key, down: bool, pad: bool) -> void:
	if not pad:
		_key_state(key, down)
	elif key == KEY_X:
		_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0 if down else 0.0)
	else:
		var buttons := {KEY_A: JOY_BUTTON_DPAD_LEFT, KEY_D: JOY_BUTTON_DPAD_RIGHT,
			KEY_S: JOY_BUTTON_DPAD_DOWN, KEY_SPACE: JOY_BUTTON_A, KEY_E: JOY_BUTTON_Y,
			KEY_2: JOY_BUTTON_RIGHT_SHOULDER}
		_pad_button(buttons[key], down)


func _ride_to_kyiv(pad: bool) -> void:
	var game := current_scene
	var p := game.player as PlayerBase
	var camera := p.get_node("Camera2D") as Camera2D
	_check(game.ride != null and not game.rescue and p.health.current == 100
		and p.sova_gear == Gear.equipped("Sova") and p.rys_gear == Gear.equipped("Rys"),
		"The road opens with garage kits and fresh health")
	var presses := {10: KEY_E, 18: KEY_X, 50: KEY_A, 97: KEY_SPACE, 168: KEY_S,
		302: KEY_D, 338: KEY_SPACE, 450: KEY_S}
	var releases := {14: KEY_E, 140: KEY_SPACE, 163: KEY_A, 300: KEY_S,
		380: KEY_SPACE, 397: KEY_D, 440: KEY_X, 595: KEY_S}
	if pad:
		presses[75] = KEY_2
		releases[79] = KEY_2
	var safe_hp := 0
	for tick in 635:
		await physics_frame
		if presses.has(tick):
			_ride_input(presses[tick], true, pad)
		if releases.has(tick):
			_ride_input(releases[tick], false, pad)
		if tick == 40:
			_check(p.teamwork >= 20, "A roof assist earns Teamwork")
		if tick == 200:
			_check(not game._banter.visible, "Roof warnings get no chatter")
			safe_hp = p.health.current
			_check(game.ride.boarded and p.crouching and game.ride.warning()
				and (not pad or p.hero_id == "Rys"), "Jump left, tag the van and duck on cue")
		if tick == 299:
			_check(game.ride.passed == 1 and p.health.current == safe_hp,
				"First gantry clears the crouched hero on the van")
		if tick == 470:
			safe_hp = p.health.current
			_check(p.position.x > 0 and p.crouching and game.ride.defeated_scouts == 5
				and camera.get_screen_center_position().is_equal_approx(Vector2(0,-9)),
				"Both roofs stay framed through the return jump and second patrol")
		if tick == 610:
			_check(game._banter.visible and game._banter.lines == game._banter.BUS, "Rys waits for the last sign")
			_check(game.ride.departure > 0 and p.health.current == safe_hp,
				"Second sign clears Petro's roof and the van drops back")
	await _frames(65)
	_check(current_scene != game and current_scene.rescue != null and current_scene.ride == null,
		"The chase ends naturally in Kyiv")


func _ride_recovery() -> void:
	var game := current_scene
	var p := game.player as PlayerBase
	_key_state(KEY_X, true)
	await _frames(44)
	_key_state(KEY_A, true)
	await _frames(69)
	_key_state(KEY_A, false)
	_key_state(KEY_X, false)
	await _frames(25)
	_check(p.position.x > 0 and p.is_on_floor() and p.health.current < 100,
		"Missing the jump costs health and puts the crew back on the bus")
	var hits: Array[int] = []
	p.health.damaged.connect(func(amount: int): hits.append(amount))
	await _frames(180)
	_check(game.ride.passed == 1 and hits.count(25) == 1,
		"Staying upright takes one sign hit")
	p.health.apply_damage(999)
	await _frames(50)
	_check(game.retry_button.has_focus() and game.retry_button.text.contains("Rooftop")
		and not game.next_button.visible, "Defeat offers a rooftop retry without another stop")
	await _send_key(KEY_R)
	await _frames(8)
	_check(current_scene.ride != null and current_scene.ride.passed == 0
		and current_scene.player.teamwork == 0, "Retry resets both roofs without repeating travel")


func _audit_campaign() -> void:
	const Pickup := preload("res://scenes/DawnEpilogue.gd")
	for roof in [false, true]:
		for lit in [false, true]:
			var lines := Pickup.pickup_lines(roof, lit)
			_check(lines[0][1].contains("SHORTCUT") == roof and lines[4][1].contains("SHELTER") == lit
				and lines[4][1].ends_with("WHO NEEDS A LIFT?") and lines[4][0] == "OLHA",
				"Olha initiates the call on roof=%s lights=%s" % [roof, lit])
	await _enter_duel_for_test()
	var game := current_scene
	game.tank.health.apply_damage(game.tank.health.current)
	for i in 420:
		if is_instance_valid(game._epilogue):
			break
		await physics_frame
	await _frames(5)
	await _send_key(KEY_ENTER)
	await _frames(15)
	var scene := game.find_child("StoryCutscene", true, false)
	_check(scene != null and scene.index == 0 and not game.result.visible, "Bridge skip opens the residence before rewards")
	_check(scene.stage.shot == "later" and scene.beats[0][3].contains("RUSSIA"), "The first palace visit opens on the Russia intertitle")
	var stage_clock: float = scene.stage.clock
	await _send_key(KEY_SPACE)
	_check(scene.index == 1 and scene.stage.action == "back" and scene.stage.clock > stage_clock,
		"Space advances the page gesture without resetting the animation clock")
	await _tap_pad(JOY_BUTTON_START)
	var frozen: float = scene.elapsed
	stage_clock = scene.stage.clock
	await _frames(15)
	_check(paused and scene.elapsed == frozen and scene.stage.clock == stage_clock, "Pause holds both palace dialogue and motion")
	await _tap_pad(JOY_BUTTON_START)
	await _tap_pad(JOY_BUTTON_A)
	await _frames(4)
	_check(game.next_button.has_focus() and game.next_button.text.contains("KYIV"),
		"Full victory offers the next trip alongside a replay")
	await _send_key(KEY_ENTER)
	await _frames(5)
	var trip := game.find_child("BusTrip", true, false)
	if not is_instance_valid(trip):
		_check(false, "Next Call starts the garage scene")
		return
	_check(trip.line == 0 and not trip.chart and not game.player.is_physics_processing(),
		"Boarding starts with Olha's call and combat stays stopped")
	for tick in 1400:
		if trip.chart:
			break
		await physics_frame
	await _frames(140)
	_check(trip.chart.distance > 0 and trip.chart.distance < trip.chart.road.get_baked_length(),
		"The bus travels partway across the map before arrival")
	var is_occupied := func(point: Vector2) -> bool:
		for area: PackedVector2Array in trip.chart.occupied:
			if Geometry2D.is_point_in_polygon(point, area):
				return true
		return false
	_check([Vector2(524, 133), Vector2(674, 89), Vector2(947, 309), Vector2(721, 445),
		Vector2(722, 552)].all(is_occupied), "The map marks the northern approaches, east, south and Crimea")
	var road: Curve2D = trip.chart.road
	_check(not [road.get_point_position(0), road.get_point_position(road.point_count - 1), Vector2(840, 493)].any(is_occupied),
		"Occupation shading clears both bus stops and the Sea of Azov")
	await _frames(300)
	_check(trip.chart.time >= trip.chart.CARD and trip.chart.time < trip.chart.DURATION
		and trip.chart.DURATION - trip.chart.CARD >= 3.0, "Kyiv gets a readable morning card inside the map transition")
	await _frames(160)
	await _ride_recovery()
	await _ride_to_kyiv(false)
	game = current_scene
	_check(game.mission_index == 1 and game._radio.active and game.player.rys_gear == "brakes"
		and game.player.sova_gear == "tuned" and game.player._weapon.power == "Rifle",
		"Arrival opens the dawn call with garage kit and fresh field gear")
	game.player.health.apply_damage(999)
	await _frames(45)
	_check(game.result.visible and not game.next_button.visible, "Failed rescue offers no onward trip")
	Gear.equip("Rys", "standard")
	Gear.equip("Sova", "standard")
	await _send_key(KEY_R)
	await _frames(8)
	_check(current_scene._mission_label.text.contains("OLHA"), "Kyiv retry names the station objective")
	_check(current_scene.mission_index == 1 and current_scene._radio == null,
		"Dawn retry skips travel and dialogue and stays in Kyiv")
	await _drive_rescue(true)
	await _send_key(KEY_ENTER)
	await _frames(5)
	var breakfast := current_scene.find_child("StoryCutscene", true, false)
	_check(breakfast != null and breakfast.stage.shot == "staff" and not current_scene.result.visible,
		"Kyiv cuts straight to the Secretary after boarding")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(5)
	_check(current_scene.result.visible and current_scene.next_button.has_focus() and current_scene.next_button.text.contains("POLTAVA"),
		"Kyiv victory offers Poltava after both skips")
	await _audit_dispatch()
	for step in 3:
		await _tap_pad(JOY_BUTTON_A)
		await _frames(8)
	_check(current_scene.mission_index == 2 and current_scene.convoy != null, "Kyiv garage departs to Poltava by controller")
	# Replay the pre-Kyiv profile to retain coverage of its incoming trip.
	Gear.last_cleared = 0
	await _send_key(KEY_ESCAPE)
	await _frames(6)
	if not _at_menu():
		return
	_check(current_scene.continue_button.has_focus(), "A returning crew can resume from the title")
	Gear.equip("Rys", "standard")
	Gear.equip("Sova", "standard")
	await _send_key(KEY_ENTER)
	await _frames(4)
	await _send_key(KEY_ENTER)
	await _frames(4)
	trip = current_scene.find_child("BusTrip", true, false)
	_check(is_instance_valid(trip) and trip.chart != null, "Skipping the call still shows the map")
	await _send_key(KEY_ENTER)
	await _frames(8)
	await _ride_to_kyiv(false)
	_check(current_scene.mission_index == 1 and current_scene._radio.active,
		"Skipping travel enters the same playable intro")
	await _drive_rescue(false)
	await _frames(2900)
	_check(current_scene.result.visible and current_scene.detail.text.contains("OLHA") and Gear.last_cleared == 1,
		"Natural completion brings Olha home and records the rescue")
	await _send_key(KEY_RIGHT)
	await _send_key(KEY_ENTER)
	await _frames(6)
	await _tap_pad(JOY_BUTTON_A)
	await _frames(5)
	await _send_key(KEY_R)
	await _frames(10)
	_check(current_scene.mission_index == 1 and not current_scene.rescue.checkpoint_reached
		and current_scene.rescue.retry_state.is_empty() and Gear.last_cleared == 1,
		"Retry Mission after radio Skip starts Kyiv fresh and retains both loads")
	await _send_key(KEY_ESCAPE)
	await _frames(8)
	_check(current_scene.continue_button.text.contains("CONTINUE") and current_scene.continue_button.text.contains("POLTAVA"), "Kyiv profile continues to Poltava")
	for step in 3:
		await _send_key(KEY_ENTER)
		await _frames(10)
	await _audit_poltava()


func _audit_dispatch() -> void:
	var game := current_scene
	await _tap_pad(JOY_BUTTON_DPAD_RIGHT)
	_check(game.garage.radio_button.has_focus(), "Radio sits between departure and Retry")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(14)
	var call := game.find_child("StoryCutscene", true, false)
	if call == null:
		_check(false, "South opens the optional call")
		return
	await _tap_pad(JOY_BUTTON_START)
	var frozen: float = call.elapsed
	await _frames(10)
	_check(paused and frozen == call.elapsed, "Pause holds the loose cover")
	await _tap_pad(JOY_BUTTON_START)
	await _tap_pad(JOY_BUTTON_DPAD_DOWN)
	_check(call.stage.wedged and call.stage.action == "loose", "Down wedges the lid without answering")
	await _tap_pad(JOY_BUTTON_X)
	_check(call.stage.voice == "OLHA" and call.stage.wedged, "West advances to Olha with the nut in place")
	await _send_key(KEY_ENTER)
	await _frames(5)
	_check(game.result.visible and game.next_button.has_focus() and game.detail.text.contains("43")
		and game.detail.text.contains("12") and game.next_button.visible, "Skip files the call without travel")
	await _send_key(KEY_RIGHT)
	await _send_key(KEY_ENTER)
	await _frames(290)
	call = game.find_child("StoryCutscene", true, false)
	_check(call != null and not call.stage.wedged and call.stage.action == "answer",
		"Silence on replay steadies the lid and Olha answers")
	await _frames(1360)
	_check(game.result.visible and game.detail.text.contains("NADIA") and Gear.last_cleared == 1
		and BusTrip.Campaign.STOPS.size() == 3, "Nadia calls drivers and leaves departure to the player")


func _audit_poltava() -> void:
	var game := current_scene
	_check(game.mission_index == 2 and game.convoy != null and not game.on_bus, "Poltava begins on foot")
	var route = game.convoy
	_ride_input(KEY_X,true,false)
	_ride_input(KEY_D,true,false)
	for i in 540:
		await physics_frame
		if route.inspecting:
			break
	_ride_input(KEY_X,false,false)
	_ride_input(KEY_D,false,false)
	await _frames(10)
	var story := game.find_child("StoryCutscene",true,false)
	_check(story != null and route.inspecting, "Reach the depot from the fields with standard kits")
	if not story:
		return
	await _send_key(KEY_ENTER)
	await _frames(7)
	story = game.find_child("StoryCutscene",true,false)
	_check(story.stage.action == "choose", "Depot Skip keeps the tool match")
	await _tap_pad(JOY_BUTTON_X)
	_check(story.pit.polished, "Wrong spanner comes back polished")
	await _frames(110)
	_check(story.stage.action == "shine" and story.stage.time > 1.6, "Polished ten returns before the next choice")
	await _frames(180)
	_check(story.stage.action == "choose" and story.pit.choice == 1, "Returned ten leaves thirteen selected")
	for i in 3:
		await _tap_pad(JOY_BUTTON_DPAD_RIGHT)
		await _tap_pad(JOY_BUTTON_X)
		for beat in 4:
			await _frames(17)
			await _send_key(KEY_SPACE)
		_check(story.pit.asked.size()==i+1 and story.stage.action=="choose" and story.pit.choice==1,
			"Inspection question %d returns to 13" % (i+1))
	await _send_key(KEY_SPACE)
	await _frames(10)
	_check(story.stage.voice=="TARAS", "13 introduces the mechanic")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(40)
	_check(route.rising > 0 and not route.rolling, "Skip keeps the lift")
	_check(not game._mission_progress.visible and game._mission_label.visible and game._mission_label.text.contains("TARAS"),
		"The lift retains the mechanic credit without the completed distance bar")
	await _frames(42)
	_check(not game._mission_label.visible and not game._mission_progress.visible, "Boarding clears the depot HUD")
	_check(game.player.anim.animation == "jumping" and game.player.position.y < 0 and not route.rolling,
		"The selected hero boards the roof during the lift after Skip")
	await _frames(50)
	_check(route.rolling and game.player.is_on_floor(), "First roof accepts the player")
	_check(game._mission_label.visible and game._mission_progress.visible and game._mission_progress.max_value == 4
		and game._mission_label.text.contains("WATCH FOR PETRO"), "Landing restores convoy guidance and progress")
	game.player_health.apply_damage(999)
	await _frames(45)
	_check(game.retry_button.text.contains("Convoy") and Gear.last_cleared == 1, "Defeat saves no tow arm")
	await _send_key(KEY_R)
	await _frames(12)
	game = current_scene
	route = game.convoy
	_check(route.rolling and route.leg == 0, "Convoy checkpoint bypasses pit")
	await _frames(110)
	_check(game._mission_label.text.contains("WAIT") and not route.level(), "Petro approaches before the jump cue")
	await _frames(60)
	_check(route.level() and game._mission_label.text == "→   JUMP NOW   •   01 PETRO",
		"The first active offer gives direction, timing and coach identity after Retry")
	await _frames(290)
	_check(route.pass_number == 1 and route.leg == 0, "Staying aboard gives Petro another pass")
	for i in 3:
		if i == 1:
			await _frames(460)
		if i == 2:
			await _transfer(false)
			_check(route.leg == 2 and route.driver == 1 and route.offer() == 3, "Lida circles back for Nadia without advancing the last leg")
		await _transfer(i%2==0)
		_check(route.leg == i+1 and route.driver == [0,2,3][i], "Transfer %d lands on the signalling roof" % (i+1))
		if route.leg != i+1:
			return
	await _tap_pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _frames(90)
	_check(Gear.last_cleared == 2 and game.player.hero_id == "Rys", "Partner handoff banks the tow arm")
	await _send_key(KEY_ENTER)
	await _frames(10)
	_check(game.find_child("StoryCutscene",true,false).beats == game.Poltava.EXPRESS, "Skip routes keeps express service")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(10)
	_check(game.result.visible and not game.next_button.visible and game.detail.text.contains("FOUR BUSES"), "No fourth stop after both skips")
	await _send_key(KEY_R)
	await _frames(10)
	_check(not current_scene.convoy.rolling and current_scene.player.position.x < 10, "Victory Retry Mission starts in the fields")
	await _send_key(KEY_ESCAPE)
	await _frames(10)
	_check(current_scene.continue_button.text.contains("REPLAY") and current_scene.continue_button.text.contains("POLTAVA"), "Title replays Poltava")


func _transfer(pad: bool) -> void:
	var route = current_scene.convoy
	var p: PlayerBase = current_scene.player
	for tick in 480:
		if route.level():
			break
		await physics_frame
	var key := KEY_D if route.side == -1 else KEY_A
	_ride_input(key,true,pad)
	for tick in 110:
		if absf(p.position.x) <= 34:
			break
		await physics_frame
	_ride_input(KEY_SPACE,true,pad)
	await _frames(45)
	_ride_input(KEY_SPACE,false,pad)
	_ride_input(key,false,pad)
	await _frames(10)


func _drive_rescue(rooftop: bool) -> void:
	var game := current_scene
	var player := game.player as PlayerBase
	var route: Node = game.rescue
	_check(route.collected_modules.is_empty() and route.spread_guards == 3 and not route.freeze_relay.powered,
		"Kyiv starts with a guarded case and an unpowered relay")
	var heard_dawn := false
	var lit := false
	var solved := false
	var retried := false
	var retried_extraction := false
	_check(player.sova_gear == "standard" and player.rys_gear == "standard",
		"Kyiv playthrough uses both standard garage kits")
	var saw_marksman_shot := false
	var dropped_shield := false
	var step := 0
	var start := Engine.get_physics_frames()
	Input.action_press("shoot")
	for tick in 6200:
		await physics_frame
		if is_instance_valid(game._epilogue) or game.result.visible or player.health.current <= 0:
			break
		if is_instance_valid(route.helicopter) and not route.helicopter_defeated:
			if not rooftop and not retried_extraction:
				Input.action_release("move_left")
				Input.action_release("shoot")
				player.health.apply_damage(999)
				await _frames(45)
				_check(game.result.visible and game.retry_button.text.contains("Extraction"),
					"Extraction defeat offers a local retry")
				await _send_key(KEY_R)
				await _frames(8)
				game = current_scene
				route = game.rescue
				player = game.player
				_check(route.defense_complete and is_instance_valid(route.helicopter)
					and route.helicopter.hull == route.helicopter.MAX_HULL and route.helicopter.phase == 1
					and player.health.current == player.health.max_health and player.teamwork == 0
					and route.shortcut == rooftop and player._weapon.power == "PermaFrostFan",
					"Extraction retry preserves the route and field gear and resets the fight")
				_check(route.help_stop.helped, "Extraction retry remembers the lit shelter")
				retried_extraction = true
				Input.action_press("shoot")
				continue
			Input.action_release("move_left")
			await _audit_extraction(route, player, rooftop)
			Input.action_press("move_left")
			continue
		var x := -player.position.x
		if game._banter.visible and game._banter.lines == game._banter.DAWN:
			heard_dawn = true
		if not rooftop and not lit and x >= 3730:
			_check(heard_dawn, "Westbound Kyiv pays off the forest exchange")
			Input.action_release("move_left")
			Input.action_release("shoot")
			_key_state(KEY_S, true)
			await _frames(40)
			_key_state(KEY_S, false)
			_check(route.help_stop.helped, "Holding S restores the shelter lights")
			lit = true
			Input.action_press("shoot")
		if not rooftop and not solved and x > 4000:
			solved = true
			await _solve_kyiv_relay(game)
			continue
		if not rooftop and not retried and route.defense_wave == 1:
			Input.action_release("move_left")
			Input.action_release("shoot")
			player.health.apply_damage(999)
			await _frames(45)
			_check(game.result.visible and game.retry_button.text.contains("Signal"), "Station defeat offers a signal retry")
			await _send_key(KEY_R)
			await _frames(8)
			game = current_scene
			route = game.rescue
			player = game.player
			_check(absf(player.position.x - route.CHECKPOINT_X) < 1 and route.checkpoint_reached
				and player._weapon.power == "PermaFrostFan" and route.freeze_relay.released
				and route.defense_wave == 0 and not route.defense_complete,
				"Retry restores fused gear at the rail signal with a fresh defense")
			_check(route.help_stop.helped, "Signal retry remembers the lit shelter")
			retried = true
			Input.action_press("shoot")
			continue
		var hold := false
		var danger := false
		var heavy := false
		var turn := false
		var defending: bool = route.defense_wave > 0 and not route.defense_complete
		var nearest := INF
		var shield: Infantry
		for child in route.get_children():
			if child is Infantry and not child.is_queued_for_deletion():
				var dx: float = child.position.x - player.position.x
				if not (route.shortcut and x < 2220) and dx < 0 and dx > -136 and child.role in ["heavy", "operator"]:
					hold = true
					heavy = heavy or child.role == "heavy"
				if defending and child.role == "shield" and child.collision_layer != 0:
					shield = child
				if defending and absf(dx) < nearest:
					nearest = absf(dx)
					turn = dx > 0
			elif child is Tracer and not child.reflected and not child.overhead:
				var gap: float = (player.position.x - child.position.x) * child.direction.x
				danger = danger or (gap > 0 and gap < 55 and absf(child.position.y - player.position.y) < 30.0)
				if defending and child.shooter is Infantry and child.shooter.role == "marksman":
					saw_marksman_shot = saw_marksman_shot or (child.speed == 520.0 and child.damage == 18)
		for action in ["move_right", "move_left", "slide", "signature"]:
			Input.action_release(action)
		if player.velocity.y >= 0:
			Input.action_release("jump")
		if rooftop and x > 1490 and step < 5:
			Input.action_press("move_left")
			if step == 0:
				player.switch_hero("Rys")
				Input.action_release("shoot")
				Input.action_press("jump")
				await physics_frame
				step = 1
			elif step == 1 and x > 1555:
				Input.action_release("jump")
				step = 2
			elif step == 2 and x > 1670:
				Input.action_press("jump")
				await physics_frame
				step = 3
			elif step == 3 and x > 1745:
				Input.action_release("jump")
				step = 4
			elif step == 4 and x > 1800:
				Input.action_press("signature")
				await physics_frame
				step = 5
			continue
		if step == 5 and x > 1910:
			player.switch_hero("Sova")
			Input.action_press("shoot")
			step = 6
		if is_instance_valid(shield) and shield._armored():
			if player.hero_id != "Sova":
				player.switch_hero("Sova")
			elif player.tag_time > 0.0 and (player.global_position + Vector2(0, -16)).distance_to(shield.global_position) < 220.0:
				var blocked := not shield.apply_damage(1)
				player.switch_hero("Rys")
				_check(blocked and not shield._armored() and shield.frost_remaining > 1.0,
					"Rys Crossfire drops the carrier's frontal shield")
				dropped_shield = true
		if defending:
			if nearest < INF and (signf(player.gfx.scale.x) > 0) != turn:
				Input.action_press("move_right" if turn else "move_left")
		elif not hold:
			Input.action_press("move_left")
		if player.is_on_floor():
			var obstacle := false
			for barrier: Rect2 in route.BARRIERS:
				var gap := player.position.x - barrier.end.x
				obstacle = obstacle or (gap > 0 and gap < 41)
			if obstacle:
				Input.action_press("jump")
				await physics_frame
			elif danger and heavy and player.signature_ready():
				Input.action_press("signature")
				await physics_frame
			elif danger and not player.mirror_active():
				Input.action_press("jump")
				await physics_frame
	for action in ["move_left", "move_right", "shoot", "signature", "jump", "slide"]:
		Input.action_release(action)
	await _frames(5)
	_check(saw_marksman_shot and dropped_shield,
		"The final defense tests the marksman's fast shot and a Crossfire shield break")
	_check(route.defense_complete and route.defense_wave == 3 and route.spread_guards == 0,
		"Extraction follows all three defense waves and the squad cache unlock")
	print("KYIV rooftop=%s HP=%d frames=%d" % [rooftop, player.health.current, Engine.get_physics_frames() - start])
	_check(is_instance_valid(game._epilogue) and game._epilogue.dialogue[4][1].contains("SHELTER") == not rooftop,
		"Olha reports the lights only after the optional stop")
	_check(is_instance_valid(game._epilogue) and route.shortcut == rooftop
		and game._epilogue.dialogue[0][1].contains("SHORTCUT") == rooftop,
		"Rooftop strike opens the shortcut and changes the ending" if rooftop else "Street victory gets its own epilogue")


func _audit_extraction(route: DawnRescue, hero: PlayerBase, rooftop: bool) -> void:
	var aircraft := route.helicopter
	var start_health := hero.health.current
	var start_frame := Engine.get_physics_frames()
	var phases := {}
	var saw_missile := false
	var saw_second_missile := false
	var saw_missile_warning_close := false
	var saw_crash := false
	var exposure_capped := false
	var saw_open_vent := false
	var saw_closed_vent := false
	var saw_low := false
	var reflected := false
	var health_after_armor := aircraft.hull
	_check(not aircraft.apply_damage(99) and aircraft.hull == health_after_armor,
		"Extraction armor stops shots before the first opening")
	_check(not route.helicopter_defeated and not route._extraction_gate.disabled,
		"Olha's extraction stays closed until the aircraft is defeated")
	hero._weapon.set_power("Rifle")
	hero.switch_hero("Rys" if rooftop else "Sova")
	Input.action_press("move_left")
	for tick in 1800:
		await physics_frame
		if route.helicopter_defeated or hero.health.current <= 0:
			break
		phases[aircraft.phase] = true
		if aircraft.state == DawnRescue.Helicopter.State.CRASH:
			saw_crash = true
			_check(not route._extraction_gate.disabled and not route._olha.visible,
				"The crash holds the gate closed and Olha in cover")
			await _frames(ceili(aircraft.CRASH_DURATION * 60))
			break
		exposure_capped = exposure_capped or (aircraft.state == DawnRescue.Helicopter.State.RECOVER and aircraft.impact_armored())
		saw_open_vent = saw_open_vent or (aircraft.state == DawnRescue.Helicopter.State.RECOVER and not aircraft.impact_armored() and aircraft._vent_open > 0.0)
		saw_closed_vent = saw_closed_vent or (saw_open_vent and aircraft.impact_armored() and aircraft._vent_open < 0.05)
		if hero.position.x < -7333:
			Input.action_release("move_left")
		Input.action_release("signature")
		var released_jump := hero.velocity.y >= 0 and Input.is_action_pressed("jump")
		if released_jump:
			Input.action_release("jump")
		var low_due := false
		var high_due := false
		for child in route.get_children():
			if not child is Tracer or child.shooter != aircraft:
				continue
			reflected = reflected or child.reflected
			if child.reflected:
				continue
			var gap: float = hero.position.x - child.position.x
			saw_low = saw_low or is_equal_approx(child.position.y, aircraft.LOW_Y)
			low_due = low_due or (gap > 0 and gap < 50 and is_equal_approx(child.position.y, aircraft.LOW_Y))
			high_due = high_due or (gap > -12 and gap < 75 and is_equal_approx(child.position.y, aircraft.HIGH_Y))
		var missile_due := aircraft.phase == 2 and aircraft.state == DawnRescue.Helicopter.State.AIM
		saw_missile = saw_missile or (missile_due and aircraft._missiles_left == 2)
		saw_second_missile = saw_second_missile or (missile_due and aircraft._missiles_left == 1)
		saw_missile_warning_close = saw_missile_warning_close or (missile_due and aircraft.remaining < 0.2 and aircraft._missile_warning_progress() > 0.7)
		var reflect_now := not rooftop and aircraft.phase == 1 and high_due and hero.signature_ready()
		if reflect_now:
			Input.action_press("signature")
		var duck := high_due and not low_due and not reflect_now
		if duck and not Input.is_action_pressed("crouch"):
			Input.action_press("crouch")
		elif not duck and Input.is_action_pressed("crouch"):
			Input.action_release("crouch")
		if not released_jump and hero.is_on_floor() and (low_due or (missile_due and aircraft.remaining < 0.16)
				or (aircraft.phase == 2 and aircraft.state == DawnRescue.Helicopter.State.RECOVER)):
			Input.action_press("jump")
	for action in ["move_left", "crouch", "jump", "signature"]:
		Input.action_release(action)
	await _frames(2)
	_check(route._extraction_gate.disabled and route._extraction_rear.disabled
		and route.get_children().all(func(child): return not child is Tracer or child.shooter != aircraft),
		"Victory opens the extraction lane and clears remaining aircraft fire")
	_check(route.helicopter_defeated and aircraft.hull == 0 and phases.size() == 3,
		"Standard controls defeat all three helicopter phases")
	_check(saw_missile and saw_second_missile and saw_low and (rooftop or reflected),
		"Extraction plays both marked missiles and the low burst, and Sova can reflect the strafe")
	_check(saw_missile_warning_close, "Missile warning brackets converge before impact")
	_check(saw_open_vent and saw_closed_vent, "Aircraft shutters open during a damage window and close again")
	_check(saw_crash and aircraft.state == DawnRescue.Helicopter.State.WRECK and exposure_capped,
		"Full bursts exhaust an opening and the downed aircraft settles as a wreck")
	_check(hero.health.current > 0, "Extraction leaves the crew alive on the %s route" % ("rooftop" if rooftop else "street"))
	print("EXTRACTION rooftop=%s | %.1fs | phase %d | hull %d | HP %d -> %d" %
		[rooftop, (Engine.get_physics_frames() - start_frame) / 60.0,
			aircraft.phase, aircraft.hull, start_health, hero.health.current])


func _solve_kyiv_relay(game: Node) -> void:
	var hero := game.player as PlayerBase
	var relay: Node = game.rescue.freeze_relay
	Input.action_release("move_left")
	Input.action_release("shoot")
	_check(hero._weapon.power == "Spread" and not relay.lynx_strike(),
		"The squad releases Spread but the unpowered winch cannot release Freeze")
	await _frames(85)
	_check(game._banter.visible and game._banter.lines == game._banter.LIGHTS
		and game.rescue.help_stop.reply_finished(), "The crew waits for the shelter reply")
	await _frames(110)
	for i in 250:
		if relay.pulse_active and relay.pulse_position.x > -4050 and hero.signature_ready():
			break
		await physics_frame
	Input.action_press("signature")
	await _frames(3)
	Input.action_release("signature")
	await _frames(65)
	_check(relay.powered and not relay.released, "A missed yard pulse repeats and Mirror Wing powers the lift")
	hero.switch_hero("Rys")
	Input.action_press("move_left")
	for i in 90:
		if hero.position.x <= -4085:
			break
		await physics_frame
	for jump in 2:
		Input.action_press("jump")
		await _frames(12)
		Input.action_release("jump")
		await _frames(3)
	for i in 25:
		if hero.position.x <= -4140:
			break
		await physics_frame
	Input.action_release("move_left")
	await _frames(45)
	_check(absf(hero.position.y - relay.STEP.y) < 2, "Rys lands on the powered yard step")
	Input.action_press("crouch")
	Input.action_press("jump")
	await _frames(3)
	Input.action_release("jump")
	Input.action_release("crouch")
	await _frames(28)
	_check(hero.is_on_floor() and hero.position.y > 30, "Down and jump drops through the powered Kyiv step")
	await _hold_jump(28)
	await _frames(30)
	_check(absf(hero.position.y - relay.STEP.y) < 2, "The same step supports the next landing")
	Input.action_press("move_left")
	for jump in 2:
		Input.action_press("jump")
		await _frames(12)
		Input.action_release("jump")
		await _frames(3)
	Input.action_release("move_left")
	await _frames(265)
	_check(absf(hero.position.y - relay.ROOF.y) < 2 and hero.signature_ready(),
		"The winch roof is reachable and stays powered through shared recharge")
	Input.action_press("signature")
	await _frames(3)
	Input.action_release("signature")
	await _frames(34)
	_check(relay.released and hero._weapon.power == "Spread", "Lynx Strike drops a separate collectible")
	hero.switch_hero("Sova")
	Input.action_press("move_right")
	for i in 70:
		if hero.position.x > relay.ROOF.x + 173:
			break
		await physics_frame
	Input.action_release("move_right")
	await _frames(32)
	Input.action_press("move_left")
	for i in 42:
		if hero.position.x < relay.CASE_X - 4:
			break
		await physics_frame
	_check(hero._weapon.power == "PermaFrostFan" and game.rescue.collected_modules == ["Spread", "Freeze"],
		"The earned rail yard cases fuse on collection")
	Input.action_press("shoot")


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


func _check_health_labels(player: PlayerBase, bar: ProgressBar) -> void:
	var hero_name := bar.get_node("../Name") as Label
	var hp_label := bar.get_node("../HP") as Label
	for hero: String in ["Sova", "Rys"]:
		player.switch_hero(hero)
		var name_rect := hero_name.get_global_rect()
		var hp_rect := hp_label.get_global_rect()
		var bar_rect := bar.get_global_rect()
		var expected_name := "S O V A" if hero == "Sova" else "R Y S"
		_check(hero_name.is_visible_in_tree() and hp_label.is_visible_in_tree()
			and hero_name.text == expected_name and hp_label.text == str(player.health.current)
			and name_rect.position.x == bar_rect.position.x and hp_rect.end.x == bar_rect.end.x
			and name_rect.end.x + 8.0 <= hp_rect.position.x
			and maxf(name_rect.end.y, hp_rect.end.y) <= bar_rect.position.y,
			"%s and %d HP have separate space above the health bar" % [hero, player.health.current])
	player.switch_hero("Sova")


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
	await _frames(3)
	await _send_key(KEY_ENTER)
	await _frames(10)
	if enter_duel:
		await _enter_duel_for_test()


func _enter_duel_for_test() -> void:
	var player := current_scene.get_node("Player") as PlayerBase
	player.position.x = current_scene.crossing.BRIDGE_X
	await _frames(10)

func _audit_radio() -> void:
	const Story := preload("res://scenes/StoryCutscene.gd")
	var trip_call: Array = BusTrip.Campaign.STOPS[1].call
	_check(ForestRadio.CALLERS.get_size() == Vector2(96, 96)
		and ForestRadio.portrait_region(ForestRadio.LINES[2], 3.4) == Rect2(0, 0, 48, 48)
		and ForestRadio.portrait_region(ForestRadio.LINES[2], 1.5) == Rect2(48, 0, 48, 48),
		"Petro reacts once on Seven in the two-row radio atlas")
	_check(ForestRadio.portrait_region(trip_call[2], 1.0) == Rect2(48, 48, 48, 48)
		and ForestRadio.portrait_region(DawnRescue.INTRO[1], 0.1) == Rect2(0, 48, 48, 48),
		"Olha rolls her eyes in the garage and stays serious on the siren call")
	_check(not ForestRadio.has_portrait(trip_call[3]) and not ForestRadio.has_portrait(trip_call[1])
		and not ForestRadio.has_portrait(DawnRescue.INTRO[2]),
		"Local replies never show the remote caller panel")
	var fits := true
	_check(Story.Stage.Rooftop.get_size() == Vector2(320, 160)
		and Story.PROLOGUE[5][4] == "promise", "The promise uses the rooftop poses")
	_check(Story.hold_seconds(Story.TABLE[4]) > 5.0 and Story.hold_seconds(Story.TABLE[3]) == 6.5
		and Story.hold_seconds(Story.PROLOGUE[4]) >= 3.0, "Long lines breathe, short lines hold and the pan keeps its timing")
	const Third := preload("res://scenes/PoltavaStory.gd")
	_check(Third.Depot.direction(false,true) == "LEFT" and Third.Depot.direction(true,true) == "RIGHT",
		"Poltava web guidance spells out both directions without system arrows")
	var web_fits := true
	for cue in ["LEFT / RIGHT  CHOOSE    SPACE  USE    ENTER  SKIP", "LEFT / RIGHT  CHOOSE    WEST  USE    SOUTH  SKIP", "RIGHT   JUMP NOW   •   03 LEVKO"]:
		var face := ForestRadio.LETTERS if cue.contains("CHOOSE") else ForestRadio.DISPLAY
		for code in cue.to_utf32_buffer().to_int32_array():
			web_fits = web_fits and face.has_char(code)
		web_fits = web_fits and face.get_string_size(cue,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x <= (730 if cue.contains("CHOOSE") else 396)
	_check(web_fits,"Web tool and jump prompts fit with bundled Owl Radio glyphs")
	var cards := [BusTrip.Campaign.STOPS[1].arrival, BusTrip.Campaign.STOPS[2].arrival, Third.EXPRESS[0][3]]
	for beat in Story.TABLE:
		if beat[0] == "later":
			cards.append(beat[3])
	for card in cards:
		var bounds := ForestRadio.DISPLAY.get_multiline_string_size(card, HORIZONTAL_ALIGNMENT_CENTER, -1, 44)
		_check(bounds.x <= 1056 and card.count("\n") <= 1, "Intertitle fits the stage at display size")
	for line in Story.PROLOGUE + Story.TABLE + Story.BREAKFAST + Story.DISPATCH + Third.DEPOT + Third.REPAIR + Third.ROUTES + Third.EXPRESS + Third.QUESTIONS[0] + Third.QUESTIONS[1] + Third.QUESTIONS[2]:
		var words: String = line[3]
		var bounds := ForestRadio.LETTERS.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 36)
		fits = fits and bounds.x <= 1056 and words.count("\n") <= 1
		for i in words.length():
			fits = fits and (words[i] == "\n" or ForestRadio.LETTERS.has_char(words.unicode_at(i)))
	_check(fits, "Every rooftop and table line fits the two-line Owl Radio caption")
	await _start_round(false)
	var radio := current_scene._radio as ForestRadio
	for beat in radio.LINES + DawnRescue.INTRO + trip_call:
		var words: String = beat[1]
		var size := radio.LETTERS.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, radio.TEXT_SIZE)
		var covered := true
		for i in words.length():
			if words[i] != "\n" and not radio.LETTERS.has_char(words.unicode_at(i)):
				covered = false
		_check(words == words.to_upper() and covered,
			"%s’s uppercase dialogue uses only bundled glyphs" % beat[0])
		_check(size.x <= 568 and size.y <= 106, "%s’s lines fit the speech bubble" % beat[0])
	var hud := current_scene.get_node("PlayerHealthBar") as CanvasLayer
	var camera := current_scene.get_node("Player/Camera2D") as Camera2D
	await _frames(90)
	_check(radio.partner.position.y == 19 and radio.partner.animation == &"breathe_idle",
		"Rys lands beside Sova after jumping from the lookout")
	for tick in 1900:
		if not radio.active:
			break
		await physics_frame
	_check(not radio.active and radio.line == radio.LINES.size() and hud.visible
		and camera.zoom.is_equal_approx(Vector2(2.25, 2.25)), "The call hands control of the view back to the trail")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	await _start_round(false)
	await _send_key(KEY_2)
	await _frames(3)
	_check(current_scene.player.hero_id == "Rys" and not current_scene._radio.active
		and not is_instance_valid(current_scene._radio.partner), "Switching during the call leaves one Rys")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_infantry() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var player := game.player as PlayerBase
	var crossing := game.crossing as Node2D
	var next_log := 0
	Input.action_press("move_right")
	Input.action_press("shoot")
	for tick in 3300:
		await physics_frame
		if game.duel_started or player.health.current == 0:
			break
		if player.velocity.y >= 0.0:
			Input.action_release("jump")
		if next_log < game.crossing.LOGS.size() and player.is_on_floor() \
				and player.position.x >= game.crossing.LOGS[next_log] - 48.0:
			Input.action_press("jump")
			await physics_frame
			next_log += 1
	Input.action_release("jump")
	Input.action_release("move_right")
	Input.action_release("shoot")
	print("HELD FIRE | x %d | HP %d | kills %d" % [player.position.x, player.health.current, game.crossing.defeated_scouts])
	_check(player.health.current == 0 and not game.duel_started and game.crossing.pickup_collected,
		"Running, holding fire and jumping only logs loses in the forest even with first aid")
	await _frames(30)
	_check(crossing.get_children().all(func(n): return not n is Tracer), "Forest defeat clears incoming fire")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	await _start_round(false)
	game = current_scene
	player = game.player
	crossing = game.crossing
	var specialists := {}
	for child in crossing.get_children():
		if child is Infantry and not child.elevated and not specialists.has(child.role):
			specialists[child.role] = child
	var heavy: Infantry = specialists.heavy
	var runner: Infantry = specialists.assault
	var pilot: Infantry = specialists.operator
	# Isolate each attack from neighboring riflemen in these stationary drills.
	for child in crossing.get_children():
		if child is Infantry and child not in [heavy, runner, pilot]:
			child.queue_free()
	await _frames(2)
	player.position.x = runner.position.x - 228.0
	Input.action_press("shoot")
	await _frames(17)
	Input.action_release("shoot")
	_check(is_instance_valid(runner) and runner._hp == 9, "A distant rifle hit chips the charging soldier")
	await _frames(6)
	_check(runner.state == "windup" and player.health.current == 100, "Red beret warns before rushing")
	_check(runner._body_angle() < 0.0, "The rusher leans into the charge while preparing")
	await _frames(58)
	_check(runner.state == "recover" and player.health.current == 81, "Full-distance rush connects once beyond the old travel limit")
	var contact_x := runner.position.x
	await _frames(10)
	_check(runner.position.x > contact_x and runner._walking, "Rusher backs off after contact")
	runner.queue_free()
	player.position.x = heavy.position.x - 145.0
	await _frames(5)
	_check(heavy._body_angle() > 0.0, "The heavy braces while preparing a burst")
	var armor_hp := heavy._hp
	heavy.freeze()
	_check(not heavy.apply_damage(4) and heavy._hp == armor_hp and heavy.frost_remaining == 0,
		"Heavy frontal armor rejects both bullets and ice during windup")
	await _frames(26)
	var rounds := crossing.get_children().filter(func(n): return n is Tracer and n.shooter == heavy)
	_check(not rounds.is_empty() and rounds[0].position.y == heavy.position.y - 22.0
		and rounds[0].direction.y == 0.0, "Heavy rounds stay at shoulder height")
	await _frames(38)
	_check(heavy.state == "recover" and heavy.apply_damage(4) and heavy._hp == armor_hp - 4,
		"Heavy is vulnerable after the burst")
	heavy.queue_free()
	player.health.heal(100)
	player.position.x = pilot.position.x - 115.0
	await _frames(30)
	var drones := crossing.get_children().filter(func(n): return n is Drone)
	_check(drones.size() == 1, "Operator launches a drone")
	if not drones.is_empty():
		var drone: Drone = drones.front()
		drone.freeze()
		var frozen_at := drone.position
		await _frames(12)
		_check(drone.position == frozen_at and drone.frost_remaining > 0, "Freeze stops a drone in flight")
		await _frames(200)
		drones = crossing.get_children().filter(func(n): return n is Drone)
		_check(drones.size() == 2, "Operator maintains at most two active drones after three launches")
		pilot.apply_damage(100)
		drone.apply_damage(8)
		await _frames(110)
		_check(crossing.get_children().filter(func(n): return n is Drone).size() == 1,
			"Defeating the operator prevents replacement of a destroyed drone")
	await _enter_duel_for_test()
	_check(game.duel_started and crossing.get_children().all(func(n): return not (n is Infantry or n is Tracer or n is Drone)),
		"Reaching the bridge removes all forest threats")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_crossing() -> void:
	if not _at_menu():
		return
	seed(1)
	await _tap_pad(JOY_BUTTON_A)
	await _tap_pad(JOY_BUTTON_A)
	await _frames(10)
	var game := current_scene
	var player := game.get_node("Player") as PlayerBase
	_check(player.sova_gear == "standard" and player.rys_gear == "standard",
		"Controller Lviv playthrough uses both standard garage kits")
	var boss := game.get_node("SteamTankBoss") as SteamTankBoss
	_check(not game.duel_started and player.position.x < 10.0, "Mission opens on the forest trail")
	_check(game.get_node("Music") is AudioStreamPlayer, "Music stays audible away from the start")
	_check(game.music.bus == &"Music" and game.music.stream.get_length() >= 95.9
		and game.music.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Long forest score loops on the Music bus")
	var first_scout: StaticBody2D
	for child in game.crossing.get_children():
		if child.get_script() == game.crossing.ScoutScript:
			first_scout = child
			break
	_check(first_scout != null and first_scout.collision_layer == 0,
			"Scouts beyond the camera cannot be cleared before they appear")
	_mission_action("move_right", true, true)
	await _frames(180)
	_check(player.position.x < 210.0 and player.position.x > 170.0, "The first log blocks walking and teaches jumping")
	_check(not game._radio.active and game._mission_label.is_visible_in_tree(),
		"Running ahead ends the radio exchange before the first log")
	_check(game._mission_label.text.contains("CLEAR BRIDGE"), "Skipping Petro keeps the bus objective visible")
	var elapsed := 180
	_mission_action("jump", true, true)
	await _frames(1)
	_mission_action("jump", false, true)
	await _frames(30)
	elapsed += 30
	_check(player.position.x > game.crossing.LOGS[0] + 16.0,
		"A short hop clears the first log from its edge")
	for tick in 360:
		await physics_frame
		elapsed += 1
		if player.health.current < player.health.max_health:
			break
	_check(player.health.current == 88, "First rifle hit deals 12 damage")
	_check(first_scout != null and first_scout.collision_layer == 2, "Visible scout becomes a target")
	_mission_action("shoot", true, true)
	var next_log := 1
	var spread_seen := false
	var spread_volley_seen := false
	var stopped := false
	var heard_bear := false
	var village_entered := false
	var approach_hp := 0
	for tick in 4700:
		await physics_frame
		elapsed += 1
		if game.duel_started or player.health.current == 0:
			break
		if player.velocity.y >= 0.0:
			_mission_action("jump", false, true)
		if approach_hp == 0 and player.position.x > game.crossing.BRIDGE_X - 30:
			# Exercise carry-over even on a clean run after first aid.
			if player.health.current == player.health.max_health:
				player.health.apply_damage(12)
			approach_hp = player.health.current
		if not stopped and player.position.x >= 6070:
			stopped = true
			_mission_action("move_right", false, true)
			_mission_action("shoot", false, true)
			_pad_button(JOY_BUTTON_DPAD_DOWN, true)
			await _frames(12)
			_pad_button(JOY_BUTTON_DPAD_DOWN, false)
			await _frames(4)
			_check(not game.crossing.help_stop.helped, "A quick duck leaves the teddy in place")
			_pad_button(JOY_BUTTON_DPAD_DOWN, true)
			await _frames(42)
			_pad_button(JOY_BUTTON_DPAD_DOWN, false)
			_check(game.crossing.help_stop.helped, "Holding D-pad down returns the teddy")
			_mission_action("move_right", true, true)
			_mission_action("shoot", true, true)
		heard_bear = heard_bear or (game._banter.visible and game._banter.lines == game._banter.BEAR)
		if player.position.x >= game.crossing.VILLAGE_X and not game.duel_started:
			village_entered = true
		# Hold our ground at a gunner. Jump incoming shots and fire through recovery.
		var hold := false
		var evade := false
		var split := false
		var heavy_burst := false
		for child in game.crossing.get_children():
			if child is Infantry:
				var distance: float = child.position.x - player.position.x
				if child.role == "heavy":
					hold = hold or (distance > 0.0 and distance < 155.0)
					split = split or (child.split_burst and distance > 0.0 and distance < 210.0)
				if child._home_x == game.crossing.OUTPOST_OPERATOR_X:
					hold = hold or (distance > 0.0 and distance < 125.0)
			if child is Tracer and not child.reflected:
				var gap: float = (player.position.x - child.position.x) * child.direction.x
				if not child.overhead and gap > 0.0 and gap < 55.0:
					evade = true
					var shooter := child.shooter as Infantry
					heavy_burst = heavy_burst or (shooter != null and shooter.role == "heavy" and child.direction.x < 0.0)
		if hold:
			_mission_action("move_right", false, true)
		else:
			_mission_action("move_right", true, true)
		if player._weapon.power == "Spread":
			spread_seen = true
			var spread_pellets: Array[Node] = game.get_children().filter(
				func(node): return node is Bullet and node.power == "Spread")
			spread_volley_seen = spread_volley_seen or spread_pellets.size() >= 3
		var log_ahead: bool = next_log < game.crossing.LOGS.size() and player.position.x >= game.crossing.LOGS[next_log] - 48.0
		if player.is_on_floor() and heavy_burst and player.signature_ready() and not player._is_sliding and not log_ahead:
			await _tap_pad(JOY_BUTTON_X)
		elif player.is_on_floor() and not player._is_sliding and split and evade and not log_ahead:
			await _tap_pad(JOY_BUTTON_B)
		elif player.is_on_floor() and (log_ahead or (evade and not player.mirror_active())):
			_mission_action("jump", true, true)
			await physics_frame
			elapsed += 1
			if log_ahead:
				next_log += 1
	_mission_action("jump", false, true)
	_mission_action("move_right", false, true)
	_mission_action("shoot", false, true)
	print("MISSION approach %.1fs | HP %d | scouts defeated %d" % [elapsed / 60.0, player.health.current, game.crossing.defeated_scouts])
	_check(game.crossing.pickup_collected and game.crossing.healed_amount >= 12 and game.crossing.healed_amount <= 25, "First aid restores damage from the opening encounter")
	_check(approach_hp > 0 and approach_hp < player.health.max_health and player.health.current == approach_hp,
		"The bridge preserves the exact health remaining on approach")
	_check(game.crossing.defeated_scouts > 0, "Player bullets defeat forest scouts")
	_check(not player.health.shielded and game.crossing.shield_pickups.all(func(pickup): return pickup.visible),
		"Ground mission skips all three elevated shield caches")
	_check(heard_bear and not game._banter.visible, "Returning the teddy changes the exchange before the bridge")
	_check(village_entered and not game.crossing.cat_approved, "The ground route passes through the village without climbing the roofs")
	_check(not game.crossing.relay.powered and not game.crossing.relay.is_physics_processing(),
		"Skipping the workshop leaves no active pulse encounter during the duel")
	_check(spread_seen and spread_volley_seen, "Spread alone produces three-way fire during the natural mission")
	_check(game.crossing.outpost_defeated.size() == 2 and game.crossing.collected_modules == ["Spread"]
		and player._weapon.power == "Spread" and game._weapon_label.text.begins_with("Spread"),
		"The natural mission clears the outpost and takes earned Spread onto the bridge")
	_check(game.duel_started and boss.is_physics_processing() and boss.health.current == boss.health.max_health,
			"Walking onto the bridge activates a full-health tank")
	if game.duel_started:
		_check(game.music.stream == game.BRIDGE_SCORE and game.music.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD,
			"Bridge activates the separate looping combat score")
		var mission_finish := Engine.get_physics_frames()
		await _finish_round(true, true, true, true)
		print("MISSION complete in %.1fs simulated (including result checks)" % [(elapsed + Engine.get_physics_frames() - mission_finish) / 60.0])
		var previous_game := game.get_instance_id()
		await _send_key(KEY_B)
		await _frames(10)
		game = current_scene
		_check(game.get_instance_id() != previous_game and game.duel_started
			and game.player.position.x >= game.crossing.BRIDGE_X
			and game.player._weapon.power == "Spread",
			"Victory rematch opens directly at bridge with earned Spread")
		_check_fresh_round("Victory rematch")
		game.player.health.apply_damage(10000)
		await _frames(30)
		previous_game = game.get_instance_id()
		await _send_key(KEY_B)
		await _frames(10)
		game = current_scene
		_check(game.get_instance_id() != previous_game and game.duel_started
			and game.player._weapon.power == "Spread",
			"Defeat rematch keeps Spread and starts another fresh bridge fight")
		_check_fresh_round("Defeat rematch")
		game.player.health.apply_damage(10000)
		await _frames(30)
	var prior := game.get_instance_id()
	await _send_key(KEY_R)
	await _frames(10)
	_check(current_scene.get_instance_id() != prior and not current_scene.duel_started
		and not current_scene.crossing.pickup_collected and current_scene.crossing.defeated_scouts == 0,
		"R creates a new mission and resets the forest, pickup and scouts")
	_check(not current_scene.crossing.help_stop.helped and not current_scene.crossing.cat_approved and current_scene.crossing.cat_notice == 0.0, "Retry clears the village story beat")
	_check(not current_scene.crossing.relay.powered and not current_scene.crossing.relay.collected,
		"A fresh mission starts with the workshop locked and supplies intact")
	_check(current_scene.player._weapon.power == "Rifle" and current_scene.crossing.collected_modules.is_empty()
		and current_scene.crossing.outpost_defeated.is_empty()
		and current_scene.crossing.get_children().all(func(node): return node.get_script() != current_scene.crossing.CapsuleScript),
		"Retry starts with the rifle and locks the outpost cache again")
	current_scene.player.health.apply_damage(10000)
	await _frames(30)
	var early_rematch := current_scene.find_child("RematchButton", true, false) as Button
	_check(early_rematch == null and not current_scene._debug_rematch_allowed(),
		"Defeat before reaching the bridge cannot skip the forest")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_modules() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var player := game.player as PlayerBase
	var crossing: Node2D = game.crossing
	var guards: Dictionary = {}
	var riflemen: Array[Node] = []
	for unit in crossing.get_children():
		if unit is Infantry and unit._home_x in crossing.OUTPOST_GUARDS:
			guards[unit._home_x] = unit
		elif unit is Infantry and riflemen.size() < 3 and unit.role == "rifle":
			riflemen.append(unit)
		elif unit is Infantry:
			unit.queue_free()
	_check(crossing.get_children().all(func(node): return node.get_script() != crossing.CapsuleScript),
		"Mission 1 starts without any free weapon modules")
	player.position = Vector2(crossing.OUTPOST_X, 28)
	await _frames(6)
	_check(player._weapon.power == "Rifle" and crossing.collected_modules.is_empty(),
		"The player can pass through the locked forest outpost with the rifle")
	riflemen.pop_back().apply_damage(100)
	guards[crossing.OUTPOST_OPERATOR_X].apply_damage(100)
	await _frames(3)
	_check(crossing.outpost_defeated == [crossing.OUTPOST_OPERATOR_X]
		and crossing.get_children().all(func(node): return node.get_script() != crossing.CapsuleScript),
		"Defeating an unrelated scout and one outpost guard leaves the cache locked")
	player.position = Vector2(crossing.OUTPOST_X, -60)
	player.velocity = Vector2.ZERO
	await _frames(2)
	guards[crossing.OUTPOST_HEAVY_X].apply_damage(100, true)
	await _frames(5)
	_check(player._weapon.power == "Rifle" and crossing.collected_modules.is_empty()
		and crossing.get_children().filter(func(node): return node.get_script() == crossing.CapsuleScript).size() == 1,
		"Defeating both guards releases exactly one capsule that can be jumped over")
	player.position = Vector2(crossing.OUTPOST_X, 28)
	player.velocity = Vector2.ZERO
	await _frames(6)
	_check(player._weapon.power == "Spread" and crossing.collected_modules == ["Spread"],
		"Backtracking to the released cache collects Spread")
	# Use test capsules to exercise Freeze and reverse fusion without adding more field rewards.
	const FREEZE_TEST_X := 3200.0
	const SPREAD_TEST_X := 3110.0
	player._weapon.set_power("Rifle")
	crossing._add_module("Freeze", FREEZE_TEST_X)
	crossing._add_module("Spread", SPREAD_TEST_X)
	player.position = Vector2(FREEZE_TEST_X, 28)
	player.velocity = Vector2.ZERO
	await _frames(6)
	_check(player._weapon.power == "Freeze" and game._weapon_label.text.begins_with("Freeze"),
		"Freeze can be collected alone with matching HUD")
	# Arrange two nearby scouts along the actual weapon's firing lane.
	var first := riflemen[0] as Infantry
	var second := riflemen[1] as Infantry
	first.position.x = player.position.x + 65
	second.position.x = player.position.x + 125
	first._home_x = first.position.x
	second._home_x = second.position.x
	await _frames(3)
	Input.action_press("shoot")
	await _frames(1)
	Input.action_release("shoot")
	await _frames(13)
	_check(first.frost_remaining > 0.0 and first._hp == 6 and second.frost_remaining == 0.0,
		"A single Freeze hit leaves a visibly frozen living scout and stops at that scout")
	player.position.x = SPREAD_TEST_X
	await _frames(6)
	_check(player._weapon.power == "PermaFrostFan" and crossing.collected_modules == ["Spread", "Freeze", "Spread"],
		"Picking up Spread after Freeze fuses the modules in reverse order")
	player.position.x = FREEZE_TEST_X
	await _frames(65)
	Input.action_press("shoot")
	await _frames(1)
	Input.action_release("shoot")
	var pellets: Array[Node] = game.get_children().filter(func(node): return node is Bullet)
	_check(pellets.size() == 3, "Fusion fires a three-projectile volley")
	await _frames(18)
	_check(first.frost_remaining > 0.0 and second.frost_remaining > 0.0
		and first._hp == 4 and second._hp == 6,
		"Fusion pierces and freezes two scouts with one hit per volley per target")
	player._weapon.set_power("Rifle")
	player.switch_hero("Rys")
	first._hp = 8
	second._hp = 8
	Input.action_press("shoot")
	await _frames(1)
	Input.action_release("shoot")
	player.switch_hero("Sova")
	await _frames(15)
	_check(first._hp == 1 and second._hp == 1,
		"Rys's carbine hits two lined-up scouts even after switching back to Sova")
	await _enter_duel_for_test()
	await _finish_round(false, true)
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_heroes() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var player := game.player as PlayerBase
	var weapon := player._weapon
	var actor := player.anim
	var original_frames := actor.sprite_frames
	var hp := player.health
	var health_hud := game.get_node("PlayerHealthBar/Control")
	_check(player.hero_id == "Sova" and weapon.fire_rate == 7.0, "A new mission starts with Sova's rapid fire")
	for hero in ["Sova", "Rys"]:
		player.switch_hero(hero)
		await _frames(2)
		var muzzle := weapon.to_global(weapon.visual_offset + Vector2(weapon.spawn_forward_px, 0))
		weapon._fire_volley("Rifle", [0.0])
		var shot := game.get_child(-1) as Bullet
		var aligned := shot != null and shot.global_position.is_equal_approx(muzzle)
		await _frames(6)
		_check(aligned and is_instance_valid(shot) and is_equal_approx(shot.global_position.y, muzzle.y)
			and absf(shot.global_position.x - muzzle.x) > 60, "%s fires level from the painted barrel" % hero)
	player.switch_hero("Sova")
	hp.apply_damage(10)
	weapon.set_power("PermaFrostFan")
	Input.action_press("move_left")
	await _frames(3)
	Input.action_release("move_left")
	Input.action_press("shoot")
	await _frames(1)
	var cooldown := weapon._cooldown
	var location := player.position
	var velocity := player.velocity
	player.switch_hero("Rys")
	_check(player.position == location and player.velocity == velocity and player.gfx.scale.x < 0.0
		and player.health == hp and hp.current == hp.max_health - 10 and player._weapon == weapon
		and weapon.power == "PermaFrostFan" and weapon._cooldown == cooldown and weapon._trigger_held
		and get_nodes_in_group("player").size() == 1, "Switching heroes preserves the shared player and live firing state")
	Input.action_release("shoot")
	await _frames(2)
	_check(health_hud.get_node("Name").text == "R Y S" and game._rys_hint.text.contains("ready"),
		"Rys changes the active badge and shows the air jump status")
	var rys_frames := actor.sprite_frames
	var atlas_ok := true
	var regions: Array[Rect2] = []
	for clip in original_frames.get_animation_names():
		if clip == &"crouching":
			continue
		atlas_ok = atlas_ok and rys_frames.get_frame_count(clip) == 8
		atlas_ok = atlas_ok and rys_frames.get_animation_speed(clip) == original_frames.get_animation_speed(clip)
		for index in rys_frames.get_frame_count(clip):
			var pose := rys_frames.get_frame_texture(clip, index) as AtlasTexture
			var original := original_frames.get_frame_texture(clip, index) as AtlasTexture
			atlas_ok = atlas_ok and pose.region == original.region and pose.margin == original.margin \
				and pose.atlas.resource_path.ends_with("rys.png") and original.atlas.resource_path.ends_with("sova.png")
			if not regions.has(pose.region):
				regions.append(pose.region)
	_check(atlas_ok and rys_frames != original_frames and regions.size() == 16,
		"Both heroes share 16 aligned poses across 32 animation steps")
	_check(actor.scale * actor.sprite_frames.get_frame_texture(&"running", 0).get_size() == Vector2(48, 44)
		and weapon.position == Vector2(11, -13) and weapon.visual_offset.y < -6.0,
		"Rys's compact carbine sits above the original shot path at gameplay scale")
	var muzzle_alignment_ok := true
	for clip in original_frames.get_animation_names():
		if clip == &"crouching":
			continue
		actor.play(clip)
		for index in actor.sprite_frames.get_frame_count(clip):
			actor.frame = index
			player._sync_weapon_visual()
			var muzzle_position := weapon.position + weapon.visual_offset + Vector2(weapon.spawn_forward_px, 0)
			muzzle_alignment_ok = muzzle_alignment_ok and muzzle_position.x > 8.0 and muzzle_position.x < 23.0 \
				and muzzle_position.y < -9.0 and muzzle_position.y > -26.0
	_check(muzzle_alignment_ok, "Rys's muzzle follows the rifle across all animation poses")
	_inspect_frames(actor)
	await _send_key(KEY_1)
	await _frames(2)
	_check(player.hero_id == "Sova" and actor.sprite_frames == original_frames
		and health_hud.get_node("Name").text == "S O V A", "Key 1 restores Sova and the original animations")
	await _send_key(KEY_SPACE)
	await _frames(8)
	await _send_key(KEY_2)
	await _frames(2)
	_check(player.hero_id == "Rys" and actor.animation == &"jumping" and player.air_jump_available(),
		"Key 2 switches to Rys in the air with an available air jump")
	Input.action_press("jump")
	await _frames(4)
	_check(player.velocity.y < -280.0 and not player.air_jump_available() and player._air_jump_effect > 0.0
		and game._rys_hint.text.contains("used"), "Rys executes a second jump and shows the spent charge")
	Input.action_release("jump")
	await _send_key(KEY_1)
	await _send_key(KEY_2)
	await _frames(5)
	var before := player.velocity.y
	await _send_key(KEY_SPACE)
	await _frames(3)
	_check(player.velocity.y > before and not player.air_jump_available(),
		"Switching twice in midair cannot grant a third jump")
	await _frames(60)
	_check(player.is_on_floor() and player.air_jump_available(), "Landing recharges Rys's air jump")
	var volleys := [0]
	weapon.fired.connect(func(): volleys[0] += 1)
	for tick in 12:
		Input.action_press("shoot")
		await _frames(1)
		Input.action_release("shoot")
		await _frames(1)
	_check(volleys[0] == 2, "Rapid taps obey Rys's four-volley-per-second firing cooldown")
	await _frames(20)
	volleys[0] = 0
	Input.action_press("shoot")
	await _frames(72)
	Input.action_release("shoot")
	await _frames(2)
	var rys_volleys: int = volleys[0]
	# Let the shared pause finish before comparing a fresh Sova burst.
	await _frames(25)
	await _send_key(KEY_1)
	volleys[0] = 0
	Input.action_press("shoot")
	await _frames(69)
	var burst_count: int = volleys[0]
	var sova_volleys: int = burst_count
	await _frames(8)
	_check(weapon.burst_pause_remaining() > 0.0 and volleys[0] == burst_count,
		"Held fire pauses between bursts with a visible recharge cue")
	Input.action_release("shoot")
	await _frames(1)
	Input.action_press("shoot")
	await _send_key(KEY_2)
	await _frames(3)
	_check(weapon.burst_pause_remaining() > 0.0 and volleys[0] == burst_count,
		"Releasing fire and switching heroes cannot skip the burst pause")
	await _frames(25)
	_check(volleys[0] > burst_count, "Holding fire resumes once the burst pause expires")
	Input.action_release("shoot")
	await _frames(25)
	await _send_key(KEY_1)
	_check(rys_volleys >= 4 and sova_volleys > rys_volleys and weapon.fire_rate == 7.0,
		"Actual held fire delivers fewer volleys as Rys (%d) than as Sova (%d)" % [rys_volleys, sova_volleys])
	Input.action_press("shoot")
	await _frames(30)
	Input.action_release("shoot")
	await _frames(1)
	_check(weapon._burst_phase > 0.3, "A brief release preserves accumulated burst heat")
	await _frames(25)
	_check(is_zero_approx(weapon._burst_phase), "Releasing fire long enough restores a full burst")
	await _send_key(KEY_SHIFT)
	await _frames(2)
	await _send_key(KEY_2)
	_check(player._is_sliding and actor.animation == &"sliding" and actor.sprite_frames == rys_frames,
		"Changing heroes during a slide keeps the slide and swaps the animation art")
	await _frames(30)
	await _enter_duel_for_test()
	_check(game.duel_started and player.hero_id == "Rys" and weapon.power == "PermaFrostFan",
		"The bridge keeps the selected hero and weapon")
	hp.apply_damage(10000)
	await _send_key(KEY_1)
	await _frames(30)
	_check(player.hero_id == "Rys", "The defeated round locks further hero swapping")
	await _send_key(KEY_B)
	await _frames(10)
	game = current_scene
	_check(game.duel_started and game.player.hero_id == "Rys" and game.player.air_jump_available()
		and game.player._weapon.power == "PermaFrostFan", "Bridge rematch keeps Rys and fusion with a fresh jump")
	_check_fresh_round("Rys rematch")
	await _finish_round(true, true, false)
	_check(game.player.hero_id == "Rys" and game.title.text == "Victory", "Rys can win solo by reading each pattern")
	await _send_key(KEY_1)
	_check(game.player.hero_id == "Rys", "The victorious round locks further hero swapping")
	await _send_key(KEY_R)
	await _frames(10)
	_check(not current_scene.duel_started and current_scene.player.hero_id == "Sova"
		and current_scene.player._weapon.power == "Rifle", "Full retry restores Sova and the rifle")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _has_feedback(kind: String) -> bool:
	return get_nodes_in_group("combat_feedback").any(func(effect): return effect.kind == kind)


func _audit_signatures() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	_check(InputMap.has_action("signature") and p.signature_ready(), "New mission starts with a ready signature")
	_check(game._assist_hint.text == "L/E  •  Rys · No target" and game._assist_hint.modulate == Color("#a6b5c2"),
		"Sova sees that Rys has no target")
	await _send_key(KEY_Q)
	await _frames(2)
	_check(p.mirror_active() and p._guard.is_visible_in_tree() and not p._weapon.visible and p._guard.get_parent() == p.gfx
		and game._signature_hint.text.contains("GUARDING"), "Q raises the carried shield on Sova's facing side")
	var behind := p.body_shape.global_position - Vector2(32, 0)
	_check(p.mirror_intercept(behind, behind + Vector2(28, 0)) == 0, "Mirror Wing leaves the rear open")
	var front := p.body_shape.global_position
	_check(p.mirror_intercept(front + Vector2(30, 0), front + Vector2(20, 0)) == 0
		and p.mirror_intercept(front + Vector2(20, -46), front + Vector2(10, -46)) == 0,
		"Shots outside the carried shield or above Sova keep travelling")
	var source := Infantry.new()
	source.player = p
	source.role = "heavy"
	source.position = p.position + Vector2(100, 0)
	game.crossing.add_child(source)
	source.set_physics_process(false)
	source.collision_layer = 2
	var incoming := Tracer.new()
	incoming.player = p
	incoming.shooter = source
	incoming.position = p.body_shape.global_position + Vector2(32, 0)
	game.crossing.add_child(incoming)
	await _frames(5)
	_check(p.tag_time > 0.0
		and p.teamwork == PlayerBase.TEAMWORK_REFLECTION
		and p.health.current == p.health.max_health, "A perfect combat catch opens Crossfire and earns charge")
	p.perfect_combat_reflection()
	_check(p.teamwork == PlayerBase.TEAMWORK_REFLECTION, "One guard earns a single reflection reward")
	p.earn_teamwork(PlayerBase.TEAMWORK_MAX)
	p.clear_tag()
	await process_frame
	await process_frame
	_check(game._assist_hint.text == "L/E  •  Spend all · Switch to Rys · Death From Above"
		and game._assist_hint.modulate == Color("#ffce64"), "Sova sees the cost and switch to Rys in gold")
	await _send_key(KEY_E)
	_check(is_instance_valid(source) and source._hp == 14 and source.frost_remaining > 1.0
		and p.tag_time == 0.0 and p.teamwork == 0 and p.hero_id == "Rys",
		"Death From Above breaks through armor, spends the meter and switches to Rys")
	var camera := p.get_node("Camera2D") as Camera2D
	_check(p._finishing and camera.offset.y > 0 and is_zero_approx(camera.offset.x),
		"Rys lands a vertical impact while Sova covers the handoff")
	await _send_key(KEY_Q)
	_check(not p.mirror_active() and not p._guard.visible and p._weapon.visible and not p.signature_ready() and p._dash_remaining <= 0.0 and p.signature_cooldown > 5.5,
		"Switching to Rys cannot bypass the shared six-second cooldown")
	await _frames(22)
	_check(not is_instance_valid(source) or source._hp < 24, "Rys's Crossfire preserves the reflected shot against armor")
	if is_instance_valid(source):
		source.queue_free()
	await _frames(365)
	_check(p.signature_ready() and get_nodes_in_group("combat_feedback").is_empty(),
		"Cooldown expires and transient effects clean up")
	_check(game._assist_hint.text == "L/E  •  Sova · No target" and game._assist_hint.modulate == Color("#a6b5c2"),
		"Rys sees that Sova has no target")
	var attack := {}
	p.forest_dodge({"hit": true})
	p.forest_dodge(attack)
	p.forest_dodge(attack)
	_check(get_nodes_in_group("combat_feedback").size() == 1 and _has_feedback("dodge"),
		"Only a clean dodge gets feedback and repeated pellets cannot repeat the cue")
	await _send_key(KEY_SPACE)
	await _frames(5)
	var launch_x := p.position.x
	var squad: Array[Node2D] = []
	for i in 2:
		var target: Node2D = Infantry.new() if i == 0 else Drone.new()
		target.player = p
		target.position = p.position + Vector2(36 + i * 38, -14 * i)
		game.crossing.add_child(target)
		target.set_physics_process(false)
		target.collision_layer = 2
		squad.append(target)
	await _send_key(KEY_Q)
	_check(p._dash_remaining > 0.0 and _has_feedback("claw") and not p.health.apply_damage(10),
		"Air dash has a claw trail and protects Rys while active")
	await _frames(14)
	_check(not is_instance_valid(squad[0]) and not is_instance_valid(squad[1]), "One Lynx Strike clears infantry and a drone in its path")
	_check(p.position.x > launch_x + 20.0 and p.air_jump_available(), "Dash travels forward and keeps the second jump")
	await _send_key(KEY_SPACE)
	await _frames(2)
	_check(p.velocity.y < 0.0 and not p.air_jump_available(), "Rys can double jump after an air dash")
	_check(p.tag_time > 0.0,
		"Connecting with Lynx Strike opens Crossfire")
	var follow_up := Infantry.new()
	follow_up.player = p
	follow_up.role = "heavy"
	follow_up.position = p.position + Vector2(55, 0)
	game.crossing.add_child(follow_up)
	follow_up.set_physics_process(false)
	follow_up.collision_layer = 2
	p.earn_teamwork(PlayerBase.TEAMWORK_MAX)
	p.clear_tag()
	await process_frame
	await process_frame
	_check(game._assist_hint.text == "L/E  •  Spend all · Switch to Sova · The Alley-Oop"
		and game._assist_hint.modulate == Color("#ffce64"), "Rys sees the cost and switch to Sova in gold")
	await _send_key(KEY_E)
	_check(not is_instance_valid(follow_up) and p.tag_time == 0.0 and p.teamwork == 0 and p.hero_id == "Sova",
		"The Alley-Oop hits one armored target, spends the meter and switches to Sova")
	_check(p._finishing and camera.offset.x < 0 and is_zero_approx(camera.offset.y),
		"Sova recoils from the shot while Rys vaults forward")
	await _send_key(KEY_2)
	await _frames(370)
	_check(not p._finishing and camera.offset.is_zero_approx() and Engine.time_scale == 1.0,
		"A subsequent switch clears the finisher and camera kick")
	p.position = Vector2(170, 34.7)
	await _frames(3)
	await _send_key(KEY_Q)
	await _frames(24)
	_check(p.position.x > 175 and p.position.x < 201 and p.health.apply_damage(10),
		"Ground dash stops at a log and immunity expires")
	var scout: Infantry
	for child in game.crossing.get_children():
		if child is Infantry and child.role == "heavy":
			scout = child
			break
	scout.apply_damage(4)
	_check(_has_feedback("armor"), "Armor gives distinct impact feedback")
	scout.state = "recover"
	scout.apply_damage(4)
	_check(_has_feedback("hit"), "Vulnerable target gives hit feedback")
	scout.apply_damage(100)
	await _frames(2)
	_check(not is_instance_valid(scout) and _has_feedback("death"), "Debris outlives the defeated enemy")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(get_nodes_in_group("combat_feedback").is_empty(), "Leaving the mission clears combat effects")
	for perfect in [false, true]:
		await _start_round()
		var duel := current_scene
		var boss := duel.tank as SteamTankBoss
		var guardian := duel.player as PlayerBase
		for tick in 200:
			if boss._state == "windup" and boss._remaining < (0.06 if perfect else 0.38):
				break
			await physics_frame
		await _send_key(KEY_Q)
		await _frames(49)
		_check(guardian.health.current == guardian.health.max_health, "Mirror Wing protects against a frontal shell")
		_check((boss.health.current < boss.max_hp and boss._state == "counter") if perfect else
			(boss.health.current == boss.max_hp and boss._state != "counter"),
			"Only a perfect shell return damages and exposes the tank (perfect=%s)" % perfect)
		guardian.tag_time = 0.0
		guardian.switch_hero("Rys")
		guardian.signature_cooldown = 0.0
		var before_strike := boss.health.current
		await _send_key(KEY_Q)
		await _frames(14)
		_check((boss.health.current < before_strike) if perfect else (boss.health.current == before_strike),
			"Lynx Strike needs exposed armor (exposed=%s)" % perfect)
		await _send_key(KEY_ESCAPE)
		await _frames(5)


func _audit_gear_powers() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	p.sova_gear = "wide"
	await _send_key(KEY_Q)
	_check(p.mirror_active() and p._mirror_remaining <= 0.9 and p._mirror_remaining > 0.8,
		"Wide wing starts with the shorter guard")
	var center := p.body_shape.global_position
	_check(p.mirror_intercept(center + Vector2(30, -30), center + Vector2(10, -30)) == 2
		and p.mirror_intercept(center + Vector2(30, 10), center + Vector2(10, 10)) > 0
		and p.mirror_intercept(center - Vector2(30, 0), center - Vector2(10, 0)) == 0,
		"Wide wing catches higher and lower frontal shots while leaving the rear open")
	p._restore_impact_pause()
	await _frames(57)
	_check(not p.mirror_active() and not p.signature_ready(), "Wide wing expires before standard duration")
	p.sova_gear = "tuned"
	p.signature_cooldown = 0.0
	p.tag_time = 0.0
	await _send_key(KEY_Q)
	await _frames(18)
	center = p.body_shape.global_position
	_check(p._mirror_remaining < 0.6 and p._mirror_remaining > 0.4
		and p.mirror_intercept(center + Vector2(30, 0), center + Vector2(10, 0)) == 2,
		"Tuned mirror rewards a catch after the standard perfect timing")
	p._restore_impact_pause()
	await _frames(8)
	center = p.body_shape.global_position
	_check(p.mirror_intercept(center + Vector2(30, 0), center + Vector2(10, 0)) == 1,
		"Tuned mirror still has a late catch window")
	_check(p.can_fold_mirror() and "Drop guard" in game._signature_hint.text,
		"A perfect catch offers early aim while the tuned guard lasts")
	var charge := p.teamwork
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _frames(3)
	_check(p._focusing and not p.mirror_active() and p.tag_time > 0 and p.teamwork == charge
		and not p.signature_ready(), "LT trades guard for normal aim without buying charge or resetting Q")
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _frames(3)
	p.signature_cooldown = 0.0
	await _send_key(KEY_Q)
	await _send_key(KEY_C)
	_check(p.mirror_active() and not p._focusing, "A previous perfect catch cannot fold a new guard")
	await _frames(51)
	_check(not p.mirror_active(), "Tuned mirror loses guard before standard duration")
	p.tag_time = 0.0
	p.switch_hero("Rys")
	p.rys_gear = "brakes"
	p.signature_cooldown = 0.0
	var heavy := Infantry.new()
	heavy.player = p
	heavy.role = "heavy"
	heavy.position = p.position + Vector2(23, 0)
	game.crossing.add_child(heavy)
	heavy.set_physics_process(false)
	var launch := p.position.x
	await _send_key(KEY_Q)
	await _frames(3)
	_check(p.can_brake_dash() and not p.health.apply_damage(10) and heavy._hp == 8,
		"Braking claws still protect Rys and strike during the dash")
	var drone := Drone.new()
	drone.player = p
	drone.position = p.body_shape.global_position + Vector2(0, -46)
	game.crossing.add_child(drone)
	drone.set_physics_process(false)
	await _send_key(KEY_Q)
	await _frames(3)
	_check(not p.is_evading() and p.position.x < launch + 65.0 and not p.signature_ready()
		and not is_instance_valid(drone) and heavy._hp == 8 and _has_feedback("brake"),
		"A second Q stops short, hits an off-path drone, and cannot strike the same heavy twice")
	_check(p.health.apply_damage(10), "Braking ends dash protection")
	await _frames(24)
	p.signature_cooldown = 0.0
	heavy.position = p.position + Vector2(28, 0)
	await _tap_pad(JOY_BUTTON_X)
	await _frames(2)
	_check(p.can_brake_tag() and "LB" in game._signature_hint.text, "A dash hit offers a stop on LB")
	var stop := p.position.x
	await _tap_pad(JOY_BUTTON_LEFT_SHOULDER)
	_check(p.hero_id == "Sova" and not p.is_evading() and is_equal_approx(p.position.x, stop)
		and not _has_feedback("brake") and p.tag_time == 0 and not p.signature_ready(),
		"LB plants Sova for Crossfire without a shockwave or a fresh dash")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _pad_button(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _pad_axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap_pad(button: JoyButton) -> void:
	_pad_button(button, true)
	await _frames(2)
	_pad_button(button, false)
	await _frames(2)


func _audit_gamepad() -> void:
	if not _at_menu():
		return
	_pad_axis(JOY_AXIS_LEFT_Y, 0.16)
	await _frames(2)
	_check(current_scene.start_button.has_focus(), "Stick drift keeps the title selection")
	await process_frame
	_pad_axis(JOY_AXIS_LEFT_Y, 1.0)
	await _frames(2)
	_pad_axis(JOY_AXIS_LEFT_Y, 0.0)
	_check(current_scene.options_button.has_focus(), "Left stick navigates the title")
	await _tap_pad(JOY_BUTTON_A)
	var options := current_scene
	if not _at_menu():
		return
	_check(options.options_panel.visible and options.get_node("%PadControls").text.contains("release on gold"),
		"South opens Options with the controller guide")
	_check(root.get_visible_rect().encloses(options.options_panel.get_global_rect()),
		"Both controller and keyboard guides fit inside Options")
	await _tap_pad(JOY_BUTTON_B)
	_check(options.start_button.has_focus(), "East returns from Options to Start")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(12)
	var opening := current_scene.find_child("StoryCutscene", true, false)
	_check(opening != null and opening.index == 0, "Selecting Start does not skip the prologue")
	await _tap_pad(JOY_BUTTON_X)
	_check(opening.index == 1, "West advances a single line")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(10)
	var game := current_scene
	_check(game.scene_file_path == "res://scenes/Game.tscn", "South starts the live forest mission")
	if game.scene_file_path != "res://scenes/Game.tscn":
		return
	var p := game.player as PlayerBase
	var start := p.position
	var bursts := [0]
	var count_burst := func(): bursts[0] += 1
	p._weapon.fired.connect(count_burst)
	_pad_axis(JOY_AXIS_LEFT_X, 0.15)
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.15)
	await _frames(4)
	_check(p.position.is_equal_approx(start) and bursts[0] == 0, "Stick and trigger drift do not move or fire")
	_pad_axis(JOY_AXIS_LEFT_X, 1.0)
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.9)
	await _tap_pad(JOY_BUTTON_A)
	await _frames(6)
	_check(p.position.x > start.x and p.position.y < start.y and bursts[0] > 0,
		"Stick, South and RT run, jump and fire together (%s to %s, %d volleys)" % [start, p.position, bursts[0]])
	_pad_axis(JOY_AXIS_LEFT_X, 0.0)
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _frames(32)
	await _tap_pad(JOY_BUTTON_B)
	_check(p._is_sliding, "East slides during play")
	await _frames(38)
	_pad_button(JOY_BUTTON_DPAD_DOWN, true)
	await _frames(2)
	_check(p.crouching, "D-pad down crouches")
	_pad_button(JOY_BUTTON_DPAD_DOWN, false)

	game._radio.finish()
	var target := Infantry.new()
	target.player = p
	target.position = p.position + Vector2(31, 0)
	game.crossing.add_child(target)
	await _frames(4)
	target.set_physics_process(false)
	target._hp = 100
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.18)
	await _frames(22)
	_check(not p._focusing, "LT drift does not start the technique")
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _frames(26)
	_check(_gold_aim(p) and game._sova_hint.text.begins_with("LB"),
		"LT reaches gold and HUD switches to controller prompts")
	var fired: int = bursts[0]
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _frames(4)
	_check(target._hp == 88 and p.tag_time > 0.0 and bursts[0] == fired + 1,
		"Deliberate gold LT release fires exactly once and opens Crossfire")
	await _tap_pad(JOY_BUTTON_RIGHT_SHOULDER)
	_check(p.hero_id == "Rys" and target.frost_remaining > 0.0 and p.tag_time == 0.0,
		"RB switches to Rys and follows precision with Crossfire")
	await _frames(25)
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _frames(10)
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.84)
	await _frames(26)
	_check(target._hp == 80, "Rys uses LT once through a held and varying trigger")
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	p.clear_tag()
	await _tap_pad(JOY_BUTTON_LEFT_SHOULDER)

	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _frames(26)
	_check(_gold_aim(p), "The disconnect trial begins with gold aim")
	fired = bursts[0]
	Input.joy_connection_changed.emit(0, false)
	Input.joy_connection_changed.emit(0, true)
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.9)
	await _frames(26)
	_check(not p._focusing, "Reconnect with LT still held requires fresh input")
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _frames(2)
	_check(target._hp == 80 and p.tag_time == 0.0 and bursts[0] == fired, "Disconnect cancels gold without damage or Crossfire")

	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _frames(26)
	_check(_gold_aim(p), "Neutral then a fresh LT press restores gold aim")
	root.focus_exited.emit()
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _frames(2)
	root.focus_entered.emit()
	await _frames(2)
	_check(target._hp == 80 and p.tag_time == 0.0 and bursts[0] == fired and not p._focusing,
		"Window focus loss cancels a gold charge and consumes the stale release")

	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _frames(26)
	_check(_gold_aim(p), "Fresh LT works after regaining focus")
	await _tap_pad(JOY_BUTTON_START)
	_check(paused and game.pause_menu.resume.has_focus(), "Start pauses and focuses Resume")
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _tap_pad(JOY_BUTTON_A)
	_check(not paused and p.is_on_floor() and target._hp == 80 and p.tag_time == 0.0 and bursts[0] == fired,
		"South resumes without releasing the paused aim or jumping")

	await _tap_pad(JOY_BUTTON_X)
	_check(p.mirror_active(), "West uses the active hero's signature")
	await _tap_pad(JOY_BUTTON_Y)
	_check(p.hero_id == "Sova" and target.frost_remaining > 0.0 and p.assist_cooldown > 0.0,
		"North calls Rys without switching")
	await _tap_pad(JOY_BUTTON_RIGHT_SHOULDER)
	p.assist_cooldown = 0.0
	var before := target._hp
	await _tap_pad(JOY_BUTTON_Y)
	_check(p.hero_id == "Rys" and target._hp == before - 6, "North calls Sova without switching")
	for hero in ["Sova", "Rys"]:
		if p.hero_id != hero:
			await _tap_pad(JOY_BUTTON_LEFT_SHOULDER if hero == "Sova" else JOY_BUTTON_RIGHT_SHOULDER)
		p.earn_teamwork(PlayerBase.TEAMWORK_MAX)
		await _frames(2)
		_check(game._assist_hint.text.begins_with("North  •  Spend all"), "Full Teamwork names the pad finisher input")
		before = target._hp
		await _tap_pad(JOY_BUTTON_Y)
		_check(p.hero_id != hero and p.teamwork == 0 and target._hp < before, "North spends Teamwork and switches from %s" % hero)

	var old_game := game.get_instance_id()
	_pad_button(JOY_BUTTON_A, true)
	p.health.apply_damage(10000)
	await _frames(32)
	_check(not game._result_input_ready, "Holding South into defeat cannot retry automatically")
	_pad_button(JOY_BUTTON_A, false)
	await _frames(3)
	_check(game.retry_button.has_focus(), "Releasing South focuses Retry in the garage")
	await _tap_pad(JOY_BUTTON_DPAD_UP)
	var gear_button := root.gui_get_focus_owner() as Button
	_check(gear_button != null and gear_button.name == &"SovaTuned", "D-pad moves from Retry to Sova attachments")
	await _tap_pad(JOY_BUTTON_A)
	_check(Gear.equipped("Sova") == "standard" and "Unlock" in game.garage._details.Sova.text
		and "LT" in game.garage._details.Sova.text, "Locked Tuned Mirror previews the move without equipping")
	await _tap_pad(JOY_BUTTON_DPAD_RIGHT)
	_check(root.gui_get_focus_owner().name == &"RysBrakes", "D-pad can reach Rys attachments")
	await _tap_pad(JOY_BUTTON_A)
	_check(Gear.equipped("Rys") == "standard", "South leaves a locked attachment unequipped")
	var saved_unlocks := Gear._found.duplicate()
	Gear.unlock("brakes")
	await _tap_pad(JOY_BUTTON_A)
	_check(Gear.equipped("Rys") == "brakes", "South equips an unlocked attachment")
	await _tap_pad(JOY_BUTTON_DPAD_UP)
	await _tap_pad(JOY_BUTTON_A)
	_check(Gear.equipped("Rys") == "standard", "South can restore standard gear")
	Gear._found = saved_unlocks
	await _tap_pad(JOY_BUTTON_DPAD_UP)
	await _tap_pad(JOY_BUTTON_DPAD_LEFT)
	_check(game.retry_button.has_focus(), "D-pad moves from Rys gear via Menu to Retry")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(8)
	_check(current_scene.get_instance_id() != old_game and current_scene.player.health.current == 100,
		"South retries from the garage with full health")
	await _tap_pad(JOY_BUTTON_START)
	await _tap_pad(JOY_BUTTON_DPAD_DOWN)
	await _tap_pad(JOY_BUTTON_A)
	_check(_at_menu() and not paused, "Pause menu returns to title with controller only")
	if not _at_menu():
		return
	await _tap_pad(JOY_BUTTON_A)
	await _tap_pad(JOY_BUTTON_A)
	await _frames(8)
	current_scene._show_result(true)
	await _frames(2)
	_check(current_scene.next_button.has_focus(), "Victory focuses Next Call")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(8)
	var trip := current_scene.find_child("BusTrip", true, false) as BusTrip
	_check(trip != null, "South takes the next call from victory")
	if trip == null:
		return
	await _tap_pad(JOY_BUTTON_A)
	_check(trip.chart != null, "South skips the call to the campaign map")
	await _tap_pad(JOY_BUTTON_A)
	await _frames(8)
	await _ride_to_kyiv(true)
	await _tap_pad(JOY_BUTTON_START)
	await _tap_pad(JOY_BUTTON_DPAD_DOWN)
	await _tap_pad(JOY_BUTTON_A)


func _gold_aim(player: PlayerBase) -> bool:
	return player._focusing and player._sighted != null and player._focus_time >= PlayerBase.FOCUS_TIME and player._focus_time <= PlayerBase.FOCUS_END


func _audit_banter() -> void:
	_check(ForestRadio.PARTNERS.get_size() == Vector2(96, 48)
		and ForestRadio.hero_region("RYS") == Rect2(48, 0, 48, 48)
		and ForestRadio.hero_region("SOVA") == Rect2(0, 0, 48, 48), "Two distinct helmet portraits share the hero atlas")
	_check(Banter.safe_left(0, 160, 280, 1152) == 330 and Banter.safe_left(0, 300, 280, 1152) == 12
		and Banter.safe_left(1152, 300, 280, 1152) == 860, "Portrait and reply clear the HUD and both viewport edges")
	await _start_round(false)
	var game := current_scene
	var talk := game._banter as Banter
	var hero := game.player as PlayerBase
	_check(not talk.visible and game._radio.active, "The opening call has the floor")
	game._radio.finish()
	for unit in get_nodes_in_group("infantry"):
		unit.queue_free()
	await _frames(2)
	game._team_feedback("No target", 0.25)
	hero.position.x = 1800
	await _frames(4)
	_check(game._team_cue.visible and not talk.visible, "Partner feedback delays conversation")
	await _frames(20)
	_check(talk.is_visible_in_tree() and talk.lines == talk.BOOTS, "A quiet stretch opens one exchange")
	_check(talk.speaker == "RYS" and talk.words == talk.BOOTS[1] and talk.on_radio,
		"Only absent Rys speaks first, with a radio badge")
	game.pause_menu.open()
	var left: float = talk.remaining
	await _frames(8)
	_check(talk.remaining == left, "Pause preserves reading time")
	game.pause_menu.resume.pressed.emit()
	_key_state(KEY_A, true)
	await _frames(12)
	_key_state(KEY_A, false)
	_check(hero.position.x < 1790 and talk.visible, "Reading leaves movement live")
	await _send_key(KEY_M)
	await _frames(5)
	var feet := hero.get_global_transform_with_canvas().origin
	_check(hero.hero_id == "Rys" and talk.speaker == "RYS" and not talk.on_radio
		and absf(talk.position.x + talk._tip - feet.x) < 2 and talk.position.y < feet.y - 120,
		"Switching to the speaker puts the pointer over his head without advancing")
	await _send_key(KEY_M)
	await _frames(8)
	feet = hero.get_global_transform_with_canvas().origin
	_check(hero.hero_id == "Sova" and not talk.on_radio
		and absf(talk.position.x + talk._tip - feet.x) > 10, "The pointer follows outgoing Rys")
	await _frames(24)
	_check(talk.speaker == "RYS" and talk.on_radio, "The pointer leaves with the outgoing partner")
	await _frames(27)
	_check(talk.visible and talk.speaker.is_empty() and talk.words.is_empty(), "The partners leave a silent beat")
	await _frames(16)
	_check(talk.speaker == "SOVA" and talk.words == talk.BOOTS[3] and not talk.on_radio,
		"Only Sova's reply follows the gap")
	await _frames(95)
	_check(not talk.visible, "The exchange expires in just over three seconds")
	hero.position.x = 1820
	await _frames(4)
	_check(not talk.visible, "Revisiting the lookout does not repeat it")
	hero.position.x = 6390
	await _frames(5)
	_check(talk.visible and talk.lines == talk.ROOFS, "Skipping the bear gets a rooftop observation")
	game.player_health.apply_damage(10000)
	_check(not talk.visible, "Defeat clears the caption immediately")
	await _frames(40)
	await _send_key(KEY_R)
	await _frames(8)
	game = current_scene
	game.player.position.x = 6390
	await _frames(5)
	_check(game._radio == null and not game._banter.visible, "Retry remembers heard exchanges")
	await _send_key(KEY_ESCAPE)
	await _frames(5)

	await _start_round(false)
	game = current_scene
	game._radio.finish()
	talk = game._banter
	game.player.position.x = 6300
	await _frames(86)
	_check(talk.visible and talk.speaker.is_empty(), "Fresh Start reopens the village exchange")
	game._team_feedback("No target", 0.25)
	await _frames(3)
	_check(not talk.visible and game._team_cue.visible, "Team feedback takes priority during the gap")
	await _frames(40)
	_check(not talk.visible, "An interrupted reply never arrives on its own")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_environment() -> void:
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	game._radio.finish()
	var props: Array = game.crossing.find_children("*", "StaticBody2D", false, false).filter(
		func(body): return body is ForestProp)
	_check(props.size() == 3, "The forest has three optional combat props")
	var cargo := props[0] as ForestProp
	var power := props[1] as ForestProp
	var cover := props[2] as ForestProp
	var heavy: Infantry
	var guards: Array[Infantry] = []
	for unit in get_nodes_in_group("infantry"):
		if unit.position.x == cargo.position.x:
			heavy = unit
		if unit.position.x in game.crossing.OUTPOST_GUARDS:
			guards.append(unit)
	p.position.x = 2330
	await _frames(4)
	_key_state(KEY_C, true)
	await _frames(22)
	_check(p._sighted == cargo, "Sova sights the hoist above frontal armor")
	_key_state(KEY_C, false)
	await _frames(4)
	_check(cargo._fall > 0 and heavy._hp == 24 and p.tag_time > 0, "Gold cuts the cable before impact and opens Crossfire")
	await _tap_pad(JOY_BUTTON_RIGHT_SHOULDER)
	_check(p.hero_id == "Rys" and heavy.frost_remaining > 1, "RB intercepts the burst before the load lands")
	await _frames(16)
	_check(heavy._hp == 8 and heavy.weak_point_open() and heavy.frost_remaining > 1,
		"Falling cargo breaks armor once and preserves the longer Crossfire freeze")
	p.position.x = 3703
	await _frames(5)
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1)
	await _frames(3)
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0)
	_check(power.collision_layer == 0 and guards.size() == 2 and guards[0].frost_remaining > 1
		and guards[1].frost_remaining > 1 and p.tag_time > 0, "LT shorts the box and stalls both cache guards")
	await _send_key(KEY_1)
	await _frames(4)
	_check(game.crossing.outpost_defeated.size() == 1 and p.hero_id == "Sova", "Sova follows the arc with piercing Crossfire and earns a guard defeat")
	p.position.x = 4060
	var hp := p.health.current
	await _frames(36)
	_check(cover.integrity in [1, 2] and p.health.current == hp, "Timber takes incoming rifle fire")
	_key_state(KEY_X, true)
	await _frames(18)
	_key_state(KEY_X, false)
	_check(cover.collision_layer == 0, "Player fire breaks the remaining boards")
	p.health.apply_damage(10000)
	await _frames(30)
	await _send_key(KEY_R)
	await _frames(10)
	var restored := get_nodes_in_group("claw_target").filter(
		func(body): return body is ForestProp and body.collision_layer != 0 and body.integrity == 3)
	_check(restored.size() == 3 and not is_instance_valid(game), "Garage retry restores all three props")
	p = current_scene.player
	p.position.x = 4060
	await _frames(4)
	_key_state(KEY_C, true)
	await _frames(20)
	_check(p._sighted is ForestProp, "Boards screen the rifleman from precision fire")
	_key_state(KEY_C, false)
	await _frames(3)
	_check(p.tag_time > 0 and p._find_weak_point() is Infantry,
		"Gold opens a clear shot and a partner follow-up before the burst arrives")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_opening_teamwork(pad: bool, two_hand := false) -> void:
	# Same 60 Hz run from the focused title button on either input device.
	var buttons := {KEY_ENTER: JOY_BUTTON_A, KEY_D: JOY_BUTTON_DPAD_RIGHT,
		KEY_SPACE: JOY_BUTTON_A, KEY_E: JOY_BUTTON_Y, KEY_2: JOY_BUTTON_RIGHT_SHOULDER}
	if pad:
		await _tap_pad(JOY_BUTTON_A)
		await _frames(3)
		await _tap_pad(JOY_BUTTON_A)
	else:
		await _send_key(KEY_ENTER)
		await _frames(3)
		await _send_key(KEY_ENTER)
	await _frames(6)
	var game := current_scene
	var p := game.player as PlayerBase
	_check(p.sova_gear == "standard" and p.rys_gear == "standard" and p.teamwork == 0,
		"Opening patrol starts empty with both standard kits")
	var presses := {10: KEY_D, 80: KEY_SPACE, 132: KEY_E, 143: KEY_C, 338: KEY_SPACE,
		349: KEY_E, 363: KEY_C, 409: KEY_2, 438: KEY_E}
	var alternate := {KEY_E: KEY_L, KEY_C: KEY_K, KEY_2: KEY_M}
	var releases := {100: KEY_SPACE, 136: KEY_E, 170: KEY_C, 353: KEY_E, 358: KEY_SPACE,
		388: KEY_C, 394: KEY_D, 413: KEY_2, 442: KEY_E}
	for tick in 455:
		await physics_frame
		if presses.has(tick) or releases.has(tick):
			var down := presses.has(tick)
			var key: Key = presses[tick] if down else releases[tick]
			if not pad:
				_key_state(alternate.get(key, key) if two_hand else key, down)
			elif key == KEY_C:
				_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0 if down else 0.0)
			else:
				_pad_button(buttons[key], down)
		match tick:
			130:
				_check(game._team_cue.text.begins_with("North" if pad else "L/E"), "Approach shows the partner button")
			140:
				_check(p.teamwork == 20 and "+20" in game._team_cue.text, "Freeze shows earned charge")
			180:
				_check(p.teamwork == 40 and game.crossing.defeated_scouts == 1, "Gold shot rewards the first kill")
			400:
				var crossfire_key := "RB" if pad else "M"
				_check(p.teamwork >= 80 and game._team_cue.text == crossfire_key + "  Crossfire",
					"Second patrol shows the timed switch input")
			425:
				_check(p.hero_id == "Rys" and p.teamwork == 100 and "Finish" in game._team_cue.text,
					"Crossfire fills Teamwork before eight seconds and signals the handoff")
	_check(p.hero_id == "Sova" and p.teamwork == 0 and game.crossing.defeated_scouts == 3 and p.health.current == 100,
		"The Alley-Oop clears the rush and hands control back at full health")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_two_hand_keys() -> void:
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	game._radio.finish()
	var volleys := [0]
	p._weapon.fired.connect(func(): volleys[0] += 1)
	var start := p.position
	_key_state(KEY_D, true)
	_key_state(KEY_J, true)
	await _frames(16)
	_check(p.position.x > start.x and volleys[0] > 0, "D and J move and fire together as Sova")
	_key_state(KEY_M, true)
	await _frames(3)
	start = p.position
	var echo := InputEventKey.new()
	echo.physical_keycode = KEY_M
	echo.pressed = true
	echo.echo = true
	for tick in 3:
		Input.parse_input_event(echo)
		await _frames(8)
	_check(p.hero_id == "Rys" and p.position.x > start.x and volleys[0] > 1,
		"Held M switches once while movement and fire continue as Rys")
	_key_state(KEY_J, false)
	_key_state(KEY_D, false)
	_key_state(KEY_M, false)
	await _frames(2)

	var target := Infantry.new()
	target.player = p
	target.role = "shield"
	target.position = p.position + Vector2(-39, 0)
	game.crossing.add_child(target)
	await _frames(3)
	target.set_physics_process(false)
	target._facing = -1
	_key_state(KEY_A, true)
	_key_state(KEY_K, true)
	await _frames(5)
	_check(p.tag_time > 0 and "M/1" in game._tag_hint.text, "Moving left with K opens Rys's Crossfire")
	await _send_key(KEY_M)
	_check(p.hero_id == "Sova" and p.tag_time == 0
		and p.teamwork == PlayerBase.TEAMWORK_TECHNIQUE + PlayerBase.TEAMWORK_CROSSFIRE,
		"M consumes the Rys opening through ordinary Crossfire")
	_key_state(KEY_K, false)
	_key_state(KEY_A, false)
	await _send_key(KEY_M)
	_check(p.hero_id == "Rys", "A fresh M press switches after release")
	await _send_key(KEY_M)
	_check(p.hero_id == "Sova", "A rapid second tap switches back once")

	_key_state(KEY_D, true)
	await _send_key(KEY_I)
	_check(p.mirror_active() and p.velocity.x > 0, "D and I move while Sova guards")
	_key_state(KEY_D, false)
	await _frames(80)
	_key_state(KEY_K, true)
	await _frames(2)
	await _send_key(KEY_C)
	_check(p._focusing and p._technique_source != null, "A C tap cannot release a K charge")
	InputControls.current._set_focus(false)
	InputControls.current._set_focus(true)
	await _frames(2)
	_check(not p._focusing and not Input.is_action_pressed("switch_partner"),
		"Focus loss clears keyboard combat input")
	_key_state(KEY_K, false)
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_precision() -> void:
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	game._radio.finish()
	var carrier := Infantry.new()
	carrier.player = p
	carrier.role = "shield"
	carrier.position = p.position + Vector2(55, 0)
	game.crossing.add_child(carrier)
	var drone := Drone.new()
	drone.player = p
	drone.position = p.position + Vector2(88, -14)
	game.crossing.add_child(drone)
	drone.set_physics_process(false)
	await _frames(4)
	carrier.set_physics_process(false)
	carrier._facing = -1
	_key_state(KEY_C, true)
	await _frames(22)
	_check(p._sighted == null, "A raised shield screens the drone behind it")
	await _send_key(KEY_E)
	await _frames(6)
	_check(p._sighted == carrier and p.teamwork == 30, "Rys assist reveals the carrier weak point")
	_key_state(KEY_C, false)
	await _frames(2)
	_check(carrier._hp == 20 and p.tag_time == 0, "Early release cancels without a shot")
	_key_state(KEY_C, true)
	await _frames(2)
	Input.action_press("shoot")
	await _frames(56)
	Input.action_release("shoot")
	_key_state(KEY_C, false)
	await _frames(2)
	_check(carrier._hp == 16 and p.tag_time == 0, "Aim suppresses X and late release only deals rifle damage")
	Input.action_press("jump")
	await _frames(14)
	_key_state(KEY_C, true)
	await _frames(24)
	_check(p._glide > 0 and p.velocity.y == PlayerBase.GLIDE_SPEED and p.air_jump_available(),
		"Glide slows descent without consuming the air jump")
	_key_state(KEY_C, false)
	Input.action_release("jump")
	await _frames(2)
	_check(p._glide == 0 and p.velocity.y > PlayerBase.GLIDE_SPEED and carrier._hp == 4 and drone._hp == 8,
		"Gold release drops Sova and hits just the exposed carrier for 12")
	_check(p.tag_time > 1 and p.signature_ready() and p.teamwork == 50 and p.assist_cooldown > 0,
		"Precision opens Crossfire without using Q or changing assist costs")
	await _send_key(KEY_2)
	_check(p.hero_id == "Rys" and p.teamwork == 70 and p.tag_time == 0 and drone.frost_remaining > 0,
		"Rys follows precision with ordinary freezing Crossfire")
	await _frames(35)
	await _send_key(KEY_1)
	carrier.queue_free()
	_key_state(KEY_C, true)
	await _frames(22)
	_check(p._sighted == drone, "Drone core can be sighted directly")
	var wall := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(8, 60)
	collision.shape = box
	wall.add_child(collision)
	wall.position = p.position + Vector2(40, -20)
	game.crossing.add_child(wall)
	await _frames(3)
	_check(p._sighted == null and p._focus_time == 0, "Solid cover breaks an existing sight line")
	wall.queue_free()
	await _frames(5)
	_check(p._sighted == drone and p._focus_time < PlayerBase.FOCUS_TIME, "Reacquiring starts a fresh lock")
	await _send_key(KEY_2)
	_key_state(KEY_C, false)
	await _frames(2)
	_check(not p._focusing and drone._hp == 8 and p._claw_cooldown == 0,
		"Switching cancels focus without firing or starting a claw")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_claws() -> void:
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	game._radio.finish()
	var target := Infantry.new()
	target.player = p
	target.role = "shield"
	target.position = p.position + Vector2(30, 0)
	game.crossing.add_child(target)
	await _frames(3)
	target.set_physics_process(false)
	target._facing = -1
	await _send_key(KEY_C)
	_check(target._hp == 20 and p._claw_cooldown == 0, "Tapping C as Sova leaves claws ready")
	await _send_key(KEY_2)
	await _send_key(KEY_C)
	_check(target._hp == 20 and target._guard_flash > 0 and p.tag_time == 0,
		"Frontal armor blocks claws and denies Crossfire")
	await _send_key(KEY_E)
	_check(p.teamwork == 0 and p.assist_cooldown == 0 and "Armor" in game._team_cue.text,
		"Blocked Sova volley explains armor and costs nothing")
	await _frames(24)
	target._facing = 1
	_key_state(KEY_C, true)
	await _frames(27)
	_key_state(KEY_C, false)
	_check(target._hp == 12 and p.tag_time > 0 and p.signature_ready() and not p.is_evading(),
		"Holding C lands one unprotected flank hit and saves Q")
	await _frames(3)
	await _send_key(KEY_C)
	await _frames(3)
	_check(target._hp == 4 and p.teamwork == PlayerBase.TEAMWORK_TECHNIQUE, "Repeated claws on one target cannot farm charge")
	await _send_key(KEY_1)
	_check(not is_instance_valid(target) and p.teamwork == PlayerBase.TEAMWORK_TECHNIQUE + PlayerBase.TEAMWORK_CROSSFIRE,
		"Sova follows the claw with ordinary Crossfire")
	await _send_key(KEY_2)
	var drone := Drone.new()
	drone.player = p
	drone.position = p.position + Vector2(74, -14)
	game.crossing.add_child(drone)
	drone.set_physics_process(false)
	Input.action_press("jump")
	await _frames(16)
	Input.action_release("jump")
	var launch := p.position
	await _send_key(KEY_C)
	_check(p.position.x > launch.x and p.velocity.y > 0 and not p.is_evading(), "Pounce dives forward without immunity")
	await _frames(11)
	_check(not is_instance_valid(drone) and p.velocity.y < 0 and p.tag_time > 0 and p.air_jump_available(),
		"Pouncing on a drone rebounds and preserves the air jump")
	await _send_key(KEY_SPACE)
	_check(not p.air_jump_available() and p.velocity.y < -200, "Rys chains the rebound into his second jump")
	await _frames(12)
	await _send_key(KEY_C)
	_check(p._claw_cooldown == 0 and p._claw_left == 0, "No second pounce before landing")
	await _frames(40)
	await _send_key(KEY_C)
	_check(p.is_on_floor() and p._claw_left > 0, "Landing restores grounded claws")
	await _send_key(KEY_1)
	_check(p._claw_left == 0 and p.hero_id == "Sova", "Switching cancels a missed swipe")
	await _send_key(KEY_2)
	await _frames(23)
	p.position = Vector2(169, 35)
	Input.action_press("jump")
	await _frames(4)
	Input.action_release("jump")
	await _send_key(KEY_C)
	await _frames(15)
	_check(p.is_on_floor() and p.position.x > 169 and p.position.x < 199 and p._claw_left == 0,
		"A low missed pounce stops at the first log after landing resets the move")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_reactions() -> void:
	for role in ["rifle", "assault"]:
		await _start_round(false)
		var game := current_scene
		var p := game.player as PlayerBase
		var target: Infantry
		for child in game.crossing.get_children():
			if child is Infantry and not child.elevated and child.role == role and target == null:
				target = child
			elif child is Infantry:
				child.queue_free()
		game._radio.finish()
		var start := target.position
		p.position.x = start.x - 115.0
		await _frames(6)
		var hp := target._hp
		await _send_key(KEY_E)
		await _frames(10)
		_check(target.position.y < start.y - 8 and target._hp == hp and p.hero_id == "Sova"
			and p.teamwork == PlayerBase.TEAMWORK_CROSSFIRE, role + " lifts on a regular Rys assist")
		Input.action_press("shoot")
		await _frames(2)
		Input.action_release("shoot")
		await _frames(8)
		_check(target.position.y < start.y - 8 and target._hp == hp - 4 and target._body_angle() > 0.20,
			role + " takes one standard standing rifle hit in midair")
		await _frames(22)
		_check(target.position == start and target.frost_remaining > 0.0, role + " lands before thaw")
		var paused_timer := target._timer
		await _frames(60)
		_check(target.frost_remaining == 0.0 and target._timer < paused_timer,
			role + " resumes its attack on the original freeze schedule")
		await _send_key(KEY_ESCAPE)
		await _frames(5)


func _audit_team_impact() -> void:
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	game._radio.finish()
	var drone := Drone.new()
	drone.player = p
	drone.position = p.position + Vector2(64, -16)
	game.crossing.add_child(drone)
	drone.set_physics_process(false)
	drone.freeze()
	await _frames(2)
	_check("No target" in game._assist_hint.text, "A fully frozen drone cannot light E")
	drone.frost_remaining = 0
	await _frames(2)
	_check("Rys Assist" in game._assist_hint.text and game._assist_hint.modulate == Color.WHITE,
		"A thawed drone enables the regular call")
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	wall.add_child(shape)
	wall.position = p.position + Vector2(32, -16)
	game.add_child(wall)
	await _frames(3)
	_check("No target" in game._assist_hint.text, "Cover hides the drone from the assist cue")
	p.teamwork = 100
	await _frames(2)
	_check("No target" in game._assist_hint.text and not "Finish" in game._team_cue.text,
		"Gold without line of sight never prompts a spend")
	await _send_key(KEY_E)
	_check(p.teamwork == 100 and p.hero_id == "Sova", "Cover prevents a gold spend")
	wall.queue_free()
	drone.queue_free()
	for direction in [1, -1]:
		var group: Array[Infantry] = []
		for offset in [Vector2(55, 0), Vector2(116, 0), Vector2(112, -46), Vector2(-125, 0)]:
			var unit := Infantry.new()
			unit.role = "heavy"
			unit.player = p
			unit.position = p.position + offset * Vector2(direction, 1)
			game.crossing.add_child(unit)
			unit.set_physics_process(false)
			unit.collision_layer = 2
			group.append(unit)
		p.teamwork = 100
		await _frames(3)
		_check("Spend all" in game._assist_hint.text, "Valid squad immediately clears a prior miss")
		await _send_key(KEY_E)
		var primary_hit := group[0]._hp == 14 if direction == 1 else not is_instance_valid(group[0])
		_check(primary_hit and p.gfx.visible and p.hero_id == ("Rys" if direction == 1 else "Sova"),
			"Gold hits the primary on input with the live incoming hero visible")
		_check(group[1]._hp == 24 and p.teamwork == 0, "Spend and switch precede the second beat")
		await _frames(18)
		if direction == 1:
			_check(group[0]._hp == 14 and group[1]._hp == 16 and group[2]._hp == 16
				and group[3]._hp == 24 and group[3].frost_remaining > 0,
				"Frost hits nearby ground and roof once and preserves distant freeze")
		else:
			_check(not is_instance_valid(group[0]) and group[1]._hp == 12 and group[2]._hp == 24
				and group[3]._hp == 24, "Leftward volley pierces only the lane behind the primary")
		for unit in group:
			if is_instance_valid(unit):
				unit.queue_free()
		await _frames(20)
		_check(not p._finishing and p.gfx.visible, "Short handoff releases the banter gate and keeps the hero visible")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_crossfire() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var p := game.player as PlayerBase
	var gunner: Infantry
	for child in game.crossing.get_children():
		if child is Infantry and child.split_burst:
			gunner = child
			break
	_check(gunner != null, "Late squads cover both jump and ground lanes")
	if gunner == null:
		return
	await _send_key(KEY_E)
	_check(p.assist_cooldown == 0.0 and p.teamwork == 0 and game._missed_call > 0.0,
		"An empty assist call gives feedback without charging or starting cooldown")
	p.position.x = gunner.position.x - 143.0
	for child in game.crossing.get_children():
		if child is Infantry and child != gunner:
			child.queue_free()
	await _frames(34)
	await _send_key(KEY_SHIFT)
	await _frames(9)
	_check(p.tag_time > 0.0 and game._tag_hint.visible, "Sliding through a burst offers a timed partner attack")
	await _send_key(KEY_2)
	_check(gunner.frost_remaining > 1.0 and p.tag_time == 0.0 and game.crossing.get_children().all(func(n): return not n is Tracer),
		"Tagging Rys freezes armored infantry and clears tracers")
	_check(p.teamwork == PlayerBase.TEAMWORK_DODGE + PlayerBase.TEAMWORK_CROSSFIRE,
		"A clean dodge and useful Crossfire earn separate rewards")
	_check(p._swap_time > 0.8 and p._swap_pose != null, "Crossfire keeps the outgoing partner visible")
	var prior := gunner._hp
	await _send_key(KEY_1)
	_check(p._swap_time > 0.25 and p._swap_time < 0.4, "Ordinary swaps have a shorter handoff")
	_check(gunner._hp == prior, "Repeated switching cannot reuse a dodge")
	await _send_key(KEY_2)
	p.celebrate_dodge()
	await _send_key(KEY_1)
	_check(gunner._hp == prior - 18 and p.teamwork < PlayerBase.TEAMWORK_MAX,
		"A dodge still fires ordinary armor-piercing Crossfire")
	p.celebrate_dodge()
	await _frames(85)
	_check(p._swap_time == 0.0 and p.tag_time == 0.0 and not game._tag_hint.visible,
		"An unused team opening expires without priming the next dodge")
	gunner.frost_remaining = 0.0
	p.signature_cooldown = 3.0
	await _send_key(KEY_E)
	_check(gunner.frost_remaining > 1.0 and p.hero_id == "Sova" and p.assist_cooldown > 2.5 and p.signature_cooldown > 2.5,
		"E calls Rys without switching or waiting for Q")
	var charge := p.teamwork
	await _send_key(KEY_E)
	_check(p.teamwork == charge and game._call_result == "Recharging", "Assist cooldown blocks repeated calls")
	p.switch_hero("Rys")
	p.assist_cooldown = 0.0
	var shot := Tracer.new()
	shot.player = p
	shot.position = p.position + Vector2(64, -16)
	game.crossing.add_child(shot)
	shot.set_physics_process(false)
	await _frames(2)
	_check("Intercept" in game._assist_hint.text, "A hostile round enables Sova despite armor")
	await _send_key(KEY_E)
	_check(not is_instance_valid(shot) and p.hero_id == "Rys" and p.assist_cooldown > 2.5,
		"Sova intercepts hostile fire without taking control")
	p.switch_hero("Sova")
	gunner.queue_free()
	await _frames(2)
	p.earn_teamwork(PlayerBase.TEAMWORK_MAX)
	p.perfect_combat_reflection()
	await _send_key(KEY_2)
	await _send_key(KEY_E)
	_check(p.hero_id == "Rys" and p.teamwork == PlayerBase.TEAMWORK_MAX and p.tag_time == 0.0,
		"An opening without any target keeps the full meter")
	game._begin_duel()
	p.position.x = game.tank.position.x - 450.0
	var boss_health: int = game.tank.health.current
	var saved_teamwork: int = p.teamwork
	p.tag_time = 1.0
	p.switch_hero("Sova")
	_check(game.tank.health.current == boss_health and game.tank._state != "counter" and p.teamwork == saved_teamwork,
		"Crossfire cannot hit, interrupt, or reward teamwork for an out-of-range tank")
	p.position.x = game.tank.position.x - 150.0
	p.clear_tag()
	p.assist_cooldown = 4.0
	await _send_key(KEY_E)
	_check(p.hero_id == "Rys" and game.tank.health.current < boss_health and game.tank._state == "counter" and p.teamwork == 0,
		"Full Teamwork bypasses assist cooldown and opens the tank without a tag window")

	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_relay() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var player := game.player as PlayerBase
	var relay: Node2D = game.crossing.relay
	player.position = Vector2(relay.REFLECT_X, 35)
	player.health.apply_damage(35)
	await _frames(190)
	_check(not relay.powered and player.health.current == 65 and not player.health.shielded,
		"Missing a workshop pulse is harmless and leaves the winch locked")
	for tick in 150:
		if relay.pulse_active and relay.pulse_position.x > player.position.x + 55:
			break
		await physics_frame
	await _send_key(KEY_Q)
	await _frames(70)
	_check(relay.powered and not relay.released and player.tag_time == 0,
		"An ordinary Mirror Wing reflection powers the relay without spending Crossfire")
	await _send_key(KEY_2)
	Input.action_press("move_right")
	await _hold_jump(14)
	Input.action_release("move_right")
	await _frames(24)
	_check(player.is_on_floor() and absf(player.position.y - relay.LADDER_SURFACE.y) < 2,
		"The deployed ladder supports Rys while the shared charge recovers")
	await _frames(265)
	_check(player.signature_ready() and relay.powered, "The winch stays powered through the cooldown")
	Input.action_press("move_right")
	await _hold_jump(16)
	await _frames(1)
	await _hold_jump(23)
	Input.action_release("move_right")
	await _frames(26)
	_check(absf(player.position.y - game.crossing.VILLAGE_ROOFS[0].y) < 2 and not relay.released,
		"Landing on the workshop leaves the crate secured")
	await _send_key(KEY_Q)
	await _frames(65)
	_check(relay.released and not relay.collected and relay._crate.visible, "Lynx Strike releases the crate to street level")
	Input.action_press("move_left")
	for tick in 60:
		if player.position.x <= relay.CRATE_GROUND.x:
			break
		await physics_frame
	Input.action_release("move_left")
	await _frames(5)
	_check(relay.collected and not relay._crate.visible and player.health.current > 65 and player.health.shielded,
		"Collecting workshop supplies restores health and armor")
	_check(Gear.unlocked("brakes") and game._new_gear.has("Braking Claws"),
		"The workshop banks Braking Claws before the mission ends")
	player.health.apply_damage(10)
	await _frames(10)
	_check(not player.health.shielded, "The workshop crate cannot be collected twice")
	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_crouch() -> void:
	await _start_round(false)
	var hero := current_scene.player as PlayerBase
	var crossing = current_scene.crossing
	Input.action_press("crouch")
	Input.action_press("move_left")
	await _frames(4)
	_check(hero.crouching and hero.velocity.x == 0 and hero.gfx.scale.x < 0 and not hero.is_evading(),
		"Crouch plants the feet and allows turning without slide immunity")
	for name in ["Sova", "Rys"]:
		hero.switch_hero(name)
		await _frames(16)
		var pose := hero.anim.sprite_frames.get_frame_texture(hero.anim.animation, hero.anim.frame) as AtlasTexture
		_check(hero.anim.animation == &"crouching" and pose.atlas.resource_path.ends_with(name.to_lower() + "_crouch.png"),
			"%s uses a dedicated crouch sprite after switching" % name)
		var tip := hero._weapon.to_global(hero._weapon.barrel_tip())
		Input.action_press("shoot")
		await _frames(1)
		Input.action_release("shoot")
		var shot := current_scene.get_child(-1) as Bullet
		_check(shot != null and shot.velocity.x < 0 and is_equal_approx(shot.global_position.y, tip.y)
			and tip.y > hero.global_position.y - 17, "%s fires low from crouch" % name)
	Input.action_release("move_left")
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	_check(hero.velocity.y < 0 and not hero.crouching, "Down and jump on solid ground still jumps")
	await _frames(45)
	Input.action_press("slide")
	await _frames(22)
	Input.action_release("slide")
	_check(hero.crouching and not hero.is_evading(), "Holding down settles a slide into crouch")
	var deck: Vector2 = crossing.HIGH_ROUTES[0][0] + Vector2(48, 0)
	hero.position = deck - Vector2(0, 3)
	hero.velocity = Vector2.ZERO
	await _frames(10)
	_check(hero.is_on_floor() and hero.crouching, "Crouch alone stays on the lookout")
	Input.action_press("jump")
	await _frames(4)
	Input.action_release("jump")
	Input.action_release("crouch")
	_check(hero.position.y > deck.y and not hero.is_on_floor() and hero.air_jump_available(),
		"Drop clears the platform without consuming Rys's air jump")
	await _frames(32)
	_check(hero.is_on_floor() and hero.position.y > 30 and hero._drop_floor == null,
		"Dropping restores platform collision and lands on solid ground")
	await _audit_firing_lanes(hero, crossing)

	await _send_key(KEY_ESCAPE)
	await _frames(5)


func _audit_firing_lanes(hero: PlayerBase, crossing: Node2D) -> void:
	# Isolate these hits from the live patrol under the lookout.
	for child in crossing.get_children():
		if child is Infantry or child is Tracer or child is Drone:
			child.queue_free()
	hero.position = Vector2(0, 30)
	hero.velocity = Vector2.ZERO
	await _frames(18)
	var gunner := Infantry.new()
	gunner.player = hero
	gunner.position = hero.position + Vector2(85, 0)
	gunner.firing_lane = Infantry.FiringLane.ALTERNATING
	crossing.add_child(gunner)
	gunner.set_physics_process(false)
	gunner.state = "burst"
	gunner._facing = -1.0

	var health_before := hero.health.current
	Input.action_press("crouch")
	await _frames(2)
	gunner._burst_left = 3
	gunner._fire()
	var high := crossing.get_child(-2) as Tracer
	_check(high != null and high.direction == Vector2.LEFT and high.position.y == gunner.position.y + Infantry.HIGH_LANE_Y,
		"The mixed burst opens high and spawns on its telegraphed lane")
	await _frames(16)
	_check(hero.health.current == health_before, "Crouching avoids the high shot")

	gunner._burst_left = 2
	gunner._fire()
	var low := crossing.get_child(-2) as Tracer
	_check(low != null and low.position.y == gunner.position.y + Infantry.LOW_LANE_Y,
		"The mixed burst switches to a low shot")
	await _frames(18)
	_check(hero.health.current == health_before - 12, "Staying crouched takes the low shot")

	Input.action_release("crouch")
	await _frames(16)
	gunner._burst_left = 2
	gunner._fire()
	await _hold_jump(16)
	_check(hero.health.current == health_before - 12, "Jumping clears the low shot")
	await _frames(45)
	gunner._burst_left = 1
	gunner._fire()
	await _frames(18)
	_check(hero.health.current == health_before - 24, "The final high shot hits a standing hero")
	gunner.firing_lane = Infantry.FiringLane.STANDARD
	gunner.role = "heavy"
	gunner.split_burst = true
	gunner._burst_left = 4
	gunner._fire()
	var raised := crossing.get_child(-2) as Tracer
	var launch := raised.position
	var barrel := gunner._shot_tip(-13.0, true)
	_check(launch.is_equal_approx(gunner.position + barrel) and raised.report == Tracer.Report.HEAVY,
		"The heavy gunner's raised shot starts at the barrel and uses its own report")
	await _frames(6)
	var travel := raised.position - launch
	_check(travel.length() > 20.0 and travel.normalized().is_equal_approx(Infantry.HIGH_BURST_DIRECTION),
		"The raised shot follows one straight trajectory after firing")
	gunner.queue_free()


func _audit_high_routes() -> void:
	if not _at_menu():
		return
	await _start_round(false)
	var game := current_scene
	var player := game.player as PlayerBase
	var crossing = game.crossing
	var upper_scout: StaticBody2D
	for child in crossing.get_children():
		if child.get_script() == crossing.ScoutScript and child.elevated:
			upper_scout = child
			break
	_check(upper_scout != null, "Upper scouts are present on the alternate route")
	if upper_scout:
		player.position = Vector2(upper_scout.position.x - 180, 35)
		await _frames(6)
		_check(upper_scout._walking and upper_scout.position.x != upper_scout._home_x, "Lookouts patrol before pursuit")
		player.position = upper_scout.position + Vector2(0, 8)
		await _frames(12)
		_check(player.health.current == player.health.max_health and player.position.y > upper_scout.position.y + 8,
			"An upper scout cannot hit or obstruct a player falling below its walkway")
		player.position = upper_scout.position - Vector2(0, 0.5)
		player.velocity = Vector2.ZERO
		await _frames(3)
		_check(player.health.current == player.health.max_health - 10,
			"The same upper scout deals contact damage at walkway height")
		player.health.heal(100)
	# Start shortly before each route; all climbing, traversal and combat use controls.
	for route_index in crossing.HIGH_ROUTES.size():
		var route: Array = crossing.HIGH_ROUTES[route_index]
		var entry: Vector2 = route[0]
		player.position = Vector2(entry.x - 40, 35)
		player.velocity = Vector2.ZERO
		await _frames(4)
		if route_index == 0:
			Input.action_press("shoot")
			Input.action_press("move_right")
			await _hold_jump(38)
			Input.action_release("move_right")
			Input.action_release("shoot")
			_check(player.position.y > 30 and player.is_on_floor(), "Sova's single jump cannot reach the first elevated entry")
			player.position = Vector2(entry.x - 40, 35)
			player.velocity = Vector2.ZERO
			await _frames(4)
		player.health.heal(100)
		_check(not game._mission_label.text.contains("Rys") and not game._mission_label.text.contains("Jump"), "Rooftop approach leaves the route to discover")
		Input.action_press("move_right")
		Input.action_press("shoot")
		await _send_key(KEY_2)
		await _hold_jump(16)
		await _frames(1)
		await _hold_jump(29)
		for tick in 20:
			if player.is_on_floor():
				break
			await physics_frame
		_check(player.is_on_floor() and absf(player.position.y - entry.y) < 2,
			"Rys lands on elevated route %d using two jumps" % (route_index + 1))
		await _send_key(KEY_1)
		var before: int = crossing.defeated_scouts
		for index in 2:
			var current: Vector2 = route[index]
			for tick in 100:
				if player.position.x >= current.x + crossing.PLATFORM_WIDTH - 16:
					break
				await physics_frame
			await _hold_jump(42)
			var next: Vector2 = route[index + 1]
			_check(player.is_on_floor() and absf(player.position.y - next.y) < 2,
				"Sova crosses gap %d on route %d" % [index + 1, route_index + 1])
		for tick in 100:
			if player.health.shielded:
				break
			await physics_frame
		Input.action_release("move_right")
		Input.action_release("shoot")
		_check(crossing.defeated_scouts >= before + 2,
			"Sova defeats both elevated scouts on route %d" % (route_index + 1))
		_check(player.health.shielded and not crossing.shield_pickups[route_index].visible and game._shield_hint.visible
			and player.health.current > 0,
			"Route %d grants a visible shield to the surviving player" % (route_index + 1))
		if route_index == 0:
			player.health.apply_damage(10)
			_check(not player.health.shielded and player.health.current == player.health.max_health and not game._shield_hint.visible,
				"Shield absorbs exactly one hit and the HUD clears")
			await _frames(60)
			player.health.apply_damage(10)
			_check(player.health.current == player.health.max_health - 10, "The next hit damages health normally")
	player.health.apply_damage(10)
	await _frames(60)
	player.health.heal(100)
	# Approach the village roof from the ground, then leap between the houses.
	var roof: Vector2 = crossing.VILLAGE_ROOFS[0]
	var second: Vector2 = crossing.VILLAGE_ROOFS[1]
	player.position = Vector2(roof.x - 40, 35)
	player.velocity = Vector2.ZERO
	await _frames(4)
	_check(not game.duel_started and not game.tank.is_physics_processing(),
		"The bridge stays dormant beyond the original trail end")
	_check(not game._mission_label.text.contains("Rys") and not game._mission_label.text.contains("Jump"), "Rooftop approach leaves the route to discover")
	Input.action_press("move_right")
	await _send_key(KEY_2)
	await _hold_jump(16)
	await _frames(1)
	await _hold_jump(29)
	for tick in 20:
		if player.is_on_floor():
			break
		await physics_frame
	_check(player.is_on_floor() and absf(player.position.y - roof.y) < 2,
		"Rys reaches the first village roof with a double jump")
	await _send_key(KEY_1)
	for tick in 100:
		if player.position.x >= roof.x + crossing.PLATFORM_WIDTH - 9:
			break
		await physics_frame
	await _hold_jump(42)
	_check(player.is_on_floor() and absf(player.position.y - second.y) < 2,
		"Sova crosses the gap between village roofs with one jump")
	for tick in 80:
		if crossing.cat_approved and player.health.shielded:
			break
		await physics_frame
	Input.action_release("move_right")
	_check(crossing.cat_approved and crossing.cat_notice > 0 and game._mission_label.text.contains("CAT INSPECTION"),
		"Walking to the rooftop cat displays its approval in the HUD")
	_check(player.health.shielded and not crossing.shield_pickups[2].visible,
		"The optional rooftop cache grants a shield")
	await _frames(250)
	_check(crossing.cat_notice == 0.0 and crossing.cat_approved, "The cat approval expires")
	Input.action_press("move_left")
	for tick in 40:
		if player.position.x <= crossing.CAT_X:
			break
		await physics_frame
	Input.action_release("move_left")
	await _frames(5)
	_check(crossing.cat_notice == 0.0 and crossing.cat_approved, "Returning to the approved cat does not replay its notice")
	player.position.x = crossing.CAT_X - 19
	Input.action_press("crouch")
	await _frames(15)
	_check(not crossing.village.crowned, "Brief crouches leave the inspection alone")
	Input.action_release("crouch")
	await _frames(8)
	Input.action_press("crouch")
	await _frames(40)
	Input.action_release("crouch")
	_check(crossing.village.crowned and game._mission_label.text.contains("MAJESTY"), "A deliberate bow crowns the cat")
	await _frames(155)
	_check(crossing.village.crowned and crossing.cat_notice == 0, "The crown stays after the notice expires")
	await _enter_duel_for_test()
	for tick in 360:
		if not player.health.shielded:
			break
		await physics_frame
	_check(game.duel_started and not player.health.shielded and player.health.current == player.health.max_health
		and game.tank._state != "counter", "Shield carries onto the bridge and a blocked shell is still a missed dodge")
	# The rooftop flag survives the duel and skips only on a fresh Enter press.
	var held_enter := InputEventKey.new()
	held_enter.keycode = KEY_ENTER
	held_enter.physical_keycode = KEY_ENTER
	held_enter.pressed = true
	Input.parse_input_event(held_enter)
	game.tank.health.apply_damage(game.tank.health.current)
	for tick in 420:
		if is_instance_valid(game._epilogue):
			break
		await physics_frame
	var epilogue := game._epilogue as BridgeEpilogue
	_check(is_instance_valid(epilogue) and epilogue.cat_rides and not epilogue.teddy_rides and not game.result.visible,
		"Winning after the rooftop visit brings the cat on Petro's bus")
	if is_instance_valid(epilogue):
		Input.action_press("shoot")
		await _frames(140)
		_check(epilogue.active and epilogue.elapsed > 2.0 and not player.is_physics_processing(),
			"Held Enter and fire leave the bridge epilogue running with combat stopped")
		Input.action_release("shoot")
		held_enter = held_enter.duplicate()
		held_enter.pressed = false
		Input.parse_input_event(held_enter)
		await _frames(3)
		await _send_key(KEY_ENTER)
		await _frames(5)
		await _send_key(KEY_ENTER)
		await _frames(5)
		_check(game.result.visible and game.title.text == "Victory" and game._result_input_ready
			and game.detail.text.contains("DYAKUYU") and game.detail.text.contains("TRAILERS"),
			"Fresh Enter skips to the normal victory rewards and enables the results buttons")
	else:
		held_enter.pressed = false
		Input.parse_input_event(held_enter)
	await _send_key(KEY_R)
	await _frames(10)
	_check(not current_scene.player.health.shielded and current_scene.crossing.shield_pickups.all(func(pickup): return pickup.visible),
		"Retry restores all three shield caches and starts without a shield")
	_check(not current_scene.crossing.cat_approved and current_scene.crossing.cat_notice == 0.0, "Retry resets the completed rooftop cat event")
	_check(not current_scene.crossing.village.crowned and current_scene._mission_label.text.contains("BRIDGE"), "Retry restores the objective and clears the crown")
	_check(current_scene._radio == null, "Retry starts directly on the trail without replaying the call")
	await _send_key(KEY_ESCAPE)
	await _frames(5)

func _key_state(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _send_key(key: Key) -> void:
	_key_state(key, true)
	await process_frame
	_key_state(key, false)
	await process_frame


func _hold_jump(frames: int) -> void:
	Input.action_press("jump")
	await _frames(frames)
	Input.action_release("jump")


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
	var sweep_boss := current_scene.tank as SteamTankBoss
	Input.action_press("shoot")
	_check(sweep_boss._sweep_tracks_player(), "Sweep sights a raised weapon on the ground")
	Input.action_press("crouch")
	await _frames(2)
	_check(not sweep_boss._sweep_tracks_player(), "Crouch fire stays below the high sweep")
	Input.action_release("crouch")
	Input.action_release("shoot")
	await _frames(2)
	_check(not sweep_boss._sweep_tracks_player(), "Lowering the weapon clears the sweep sight")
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
	_check(player.get_node("GFX").scale.x < 0.0, "Releasing movement during a crossing slide faces the tank for return fire")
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
	await _frames(4)
	_check(tank._vent_open > 0.0 and tank._vent_layer.z_index > tank.sprite.z_index,
		"Tank engine vents open visibly above the hull during a counter")
	var counter_hp := tank.health.current
	tank.apply_damage(1)
	_check(tank.health.current == counter_hp - tank.opening_damage and not tank._first_counter_hit,
		"First counter volley earns the opening damage bonus")
	tank.apply_damage(1)
	_check(tank.health.current == counter_hp - tank.opening_damage - tank.counter_damage,
		"Follow-up counter volleys use normal counter damage")
	tank.apply_damage(1)
	await _frames(10)
	_check(tank.impact_armored() and tank._vent_open < 0.05,
		"Tank engine vents close once the counter budget is spent")
	_check(tank._shot_origin == locked_origin and tank._shot_dir == locked_dir,
		"Crossing the tank leaves the committed ray unchanged")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
	_check(_at_menu(), "Esc during gameplay returns to menu")
	if not _at_menu():
		return
	await _start_round()
	var distant_player := current_scene.player as PlayerBase
	var distant_tank := current_scene.tank as SteamTankBoss
	distant_player.position.x = distant_tank.position.x - 250.0
	for tick in 200:
		if distant_tank._urgent:
			break
		await physics_frame
	_check(distant_tank._state == "flight" and distant_tank._urgent,
		"A distant shot gives its urgent cue during flight")
	var barrel_tip := distant_tank.to_global(Vector2(-distant_tank.VISUAL_MUZZLE.x, distant_tank.VISUAL_MUZZLE.y))
	_check(distant_tank._shot_origin.is_equal_approx(barrel_tip), "The tank launches its distant shot from the visible barrel")
	await _frames(9)
	await _hold_jump(18)
	for tick in 90:
		if distant_tank._state == "counter":
			break
		await physics_frame
	_check(distant_tank._state == "counter" and distant_player.health.current == distant_player.health.max_health,
		"Jump responding to the distant urgent cue avoids damage")
	await _send_key(KEY_ESCAPE)
	await _frames(5)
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


func _mission_action(action: StringName, pressed: bool, gamepad: bool) -> void:
	if not gamepad:
		if pressed:
			Input.action_press(action)
		else:
			Input.action_release(action)
		return
	if Input.is_action_pressed(action) == pressed:
		return
	match action:
		&"move_right": _pad_button(JOY_BUTTON_DPAD_RIGHT, pressed)
		&"jump": _pad_button(JOY_BUTTON_A, pressed)
		&"shoot": _pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0 if pressed else 0.0)


func _finish_round(win: bool, shooting: bool, allow_tag := true, gamepad := false) -> bool:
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
		_mission_action("shoot", true, gamepad)
	var clean_dodges := 0
	var jumped := false
	var previous_state := ""
	var armored_hp := boss_hp.current
	var entry_hp := hp.current
	var boss_height := 0.0
	var patterns := {}
	var epilogue_elapsed := 0.0
	var is_rematch: bool = current_scene._is_rematch
	var saw_chef := false
	for tick in 10600:
		await physics_frame
		if player.velocity.y >= 0.0:
			_mission_action("jump", false, gamepad)
		if is_instance_valid(current_scene._epilogue):
			if gamepad and epilogue_elapsed == 0.0 and current_scene._epilogue.elapsed > 0.0:
				_check(current_scene._epilogue.teddy_rides, "The child brings the teddy aboard")
			epilogue_elapsed = current_scene._epilogue.elapsed
		elif epilogue_elapsed > 0 and not saw_chef:
			var story := current_scene.find_child("StoryCutscene", true, false)
			saw_chef = story != null and story.stage.shot == "answer"
		if tick > 20 and is_instance_valid(boss) and boss._state != "dead":
			boss_height = maxf(boss_height, 11.0 - boss.position.y)
		if win and is_instance_valid(boss):
			patterns[boss._attack] = true
			if boss._state == "drone":
				if player.tag_time > 0.0 and allow_tag:
					if gamepad:
						await _tap_pad(JOY_BUTTON_RIGHT_SHOULDER if player.hero_id == "Sova" else JOY_BUTTON_LEFT_SHOULDER)
					else:
						await _send_key(KEY_2 if player.hero_id == "Sova" else KEY_1)
				elif is_instance_valid(boss._drone) and boss._drone.state == "windup" and boss._drone._timer < 0.12 and player.is_on_floor():
					_mission_action("jump", true, gamepad)
					await physics_frame
			if boss._attack == "sweep" and boss._state in ["windup", "sweep"]:
				_mission_action("shoot", false, gamepad)
			elif shooting and not Input.is_action_pressed("shoot"):
				_mission_action("shoot", true, gamepad)
			if boss._attack in ["cannon", "explosive"] and boss._state in ["windup", "flight"] and boss._urgent and not jumped:
				jumped = true
				await _frames(9 if boss._attack == "cannon" else 1)
				_mission_action("jump", true, gamepad)
				await physics_frame
			if boss._state == "counter" and previous_state != "counter":
				clean_dodges += 1
				jumped = false
			if boss._state == "idle":
				jumped = false
			previous_state = boss._state
		var title := _result_title()
		if title != null and title.is_visible_in_tree():
			break
	_mission_action("jump", false, gamepad)
	_mission_action("shoot", false, gamepad)
	if shooting:
		_check(boss_height < 0.75, "Tank stays on the bridge during volleys (rise %.2f px)" % boss_height)
	if win:
		_check(saw_chef != is_rematch, "Only full Lviv victories reach the Chef’s phone call")
		_check(clean_dodges > 0 and hp.current == entry_hp, "Reading each pattern opens counterattacks without further damage")
		_check(patterns.size() == 4, "Victory encounters cannon, sweep, drone and explosive attacks")
		_check(epilogue_elapsed == 0.0 if is_rematch else epilogue_elapsed >= 11.8,
			"Bridge rematch goes straight to results" if is_rematch else "Full mission victory plays the complete 12-second bus epilogue")
	else:
		_check(epilogue_elapsed == 0.0, "Defeat goes straight to results")
		if shooting:
			_check(boss_hp.current > 0 and boss_hp.current < armored_hp, "Holding fire from spawn loses against the armor")
	var result := _result_title()
	print("ROUND outcome | player HP %d | deaths %s" % [hp.current, deaths])
	var expected := "Victory" if win else "Defeat"
	if win:
		_check(current_scene.detail.text.contains("PETRO") and current_scene.detail.text.contains("TRAILERS"),
			"Petro confirms the safe crossing and reports back on the tank")
		if current_scene._new_gear.has("Wide Wing"):
			var rewards := current_scene.get_node("RoundResult/Garage/%GearRewards") as Label
			_check(not is_rematch and rewards.is_visible_in_tree() and rewards.text.contains("Wide Wing"),
				"First full rescue announces Wide Wing on the results screen")
	var cue: AudioStreamWAV = current_scene.WIN_SCORE if win else current_scene.LOSS_SCORE
	_check(current_scene.music.stream == cue and cue.loop_mode == AudioStreamWAV.LOOP_DISABLED,
		"Result plays the matching one-shot music cue")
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
	var rematch := current_scene.find_child("RematchButton", true, false) as Button
	_check(rematch == null and current_scene.find_child("GarageButton", true, false) == null and current_scene.garage.is_visible_in_tree(),
			expected + ": Direct garage outcome with no entry buttons")
	return retry != null
