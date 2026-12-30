extends StaticBody2D
## Ground infantry and isolated lookout sentries.

signal defeated

const WAKE_DISTANCE := 232.0
const REAR_DISTANCE := 156.0 # Behind the player on either route.
const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
const Art := preload("res://scenes/enemies/InfantryArt.gd")
const Shot := preload("res://scenes/enemies/ForestShot.gd")
const Drone := preload("res://scenes/enemies/ForestDrone.gd")
const FIRE_HEIGHT := 22.0
const CHARGE_SPEED := 260.0
const WALK_RATE := 8.0
const MARKSMAN_AIM := 0.68
# Keep the boots below Sova's standing shot even at the apex.
const LIFT_HEIGHT := 11.0
const LIFT_DURATION := 0.60
const SHIELD_STAGGER := 2.8

enum FiringLane { STANDARD, HIGH, LOW, ALTERNATING }
const HIGH_LANE_Y := -15.5
const LOW_LANE_Y := -3.0
const LANE_WINDUP := 0.52
const LANE_BURST_GAP := 0.43
const HIGH_LANE_COLOR := Color("#ffb48b")
const LOW_LANE_COLOR := Color("#ff7859")

var player: PlayerBase
var role := "rifle"
var advance_direction := 1.0
var split_burst := false
var firing_lane := FiringLane.STANDARD
var _last_lane_y := -FIRE_HEIGHT
var _last_overhead := false
const HIGH_BURST_DIRECTION := Vector2(-0.9578263, -0.2873479)
var state := "idle"
var _timer := 0.0
var _windup_total := 0.0
var _burst_left := 0
var _attack_feedback := {}
var _max_hp := 8
var _guard_flash := 0.0
var _shield_stagger := 0.0
var _armor_rewarded := false
var _drones: Array[WeakRef] = []
var elevated := false
var patrol_radius := 54.0
var _home_x: float
var _cooldown := 0.0
var _lift_left := 0.0
var _ground_y := 0.0
var _impact_direction := 0.0
var _flash := 0.0
var _hp := 8
var frost_remaining := 0.0
var tag_hold := 0.0
var _facing := -1.0
var _patrol_direction := -1.0
var _walking := false
var _walk_clock := 0.0
var _lunge := 0.0
var _shot_flash := 0.0
var _lock_sound: AudioStreamPlayer2D

func _ready() -> void:
	add_to_group("lynx_target")
	add_to_group("claw_target")
	add_to_group("infantry")
	_home_x = position.x
	match role:
		"assault": _max_hp = 12
		"operator": _max_hp = 16
		"heavy": _max_hp = 24
		"marksman": _max_hp = 14
		"shield": _max_hp = 20
	_hp = _max_hp
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Bullets travel farther than the camera can see. Activate once in view.
	collision_layer = 0
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(15, 28)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position.y = -14
	add_child(collision)
	player.add_collision_exception_with(self)
	_lock_sound = AudioStreamPlayer2D.new()
	_lock_sound.stream = preload("res://art/effects/ng_enemy_lock.wav")
	_lock_sound.bus = &"Warnings"
	_lock_sound.volume_db = -4.0
	_lock_sound.max_distance = 270.0
	add_child(_lock_sound)

func _physics_process(delta: float) -> void:
	if tag_hold > 0:
		tag_hold = maxf(0, tag_hold - delta)
		_shot_flash = maxf(0, _shot_flash - delta)
		_flash = maxf(0, _flash - delta)
		queue_redraw()
		return
	if collision_layer == 0:
		if absf(player.position.x - position.x) > WAKE_DISTANCE:
			return
		collision_layer = 2
	if not elevated:
		_ground_process(delta)
		return
	frost_remaining = maxf(0.0, frost_remaining - delta)
	if frost_remaining > 0.0:
		queue_redraw()
		return
	_flash = maxf(_flash - delta, 0.0)
	_cooldown = maxf(_cooldown - delta, 0.0)
	_lunge = maxf(_lunge - delta, 0.0)
	_walking = false
	if absf(player.position.x - position.x) < 160.0 and absf(player.position.y - position.y) < 24.0:
		_facing = -1.0 if player.position.x < position.x else 1.0
		if absf(player.position.x - position.x) > 22.0:
			var next_x := clampf(position.x + _facing * 42.0 * delta, _home_x - patrol_radius, _home_x + patrol_radius)
			_walking = not is_equal_approx(next_x, position.x)
			position.x = next_x
			if _walking:
				_walk_clock += delta
		elif absf(player.position.y - (position.y - 7.0)) < 17.0 and _cooldown <= 0.0 and player.position.y <= position.y + 1.0:
			if player.health.apply_damage(10):
				_cooldown = 0.75
				_flash = 0.17
				_lunge = 0.17
	else:
		var edge := _home_x + _patrol_direction * patrol_radius
		_facing = _patrol_direction
		position.x = move_toward(position.x, edge, 24.0 * delta)
		_walking = true
		_walk_clock += delta
		if is_equal_approx(position.x, edge):
			_patrol_direction *= -1.0
	queue_redraw()

func _ground_process(delta: float) -> void:
	frost_remaining = maxf(0.0, frost_remaining - delta)
	_flash = maxf(0.0, _flash - delta)
	_guard_flash = maxf(0.0, _guard_flash - delta)
	_shield_stagger = maxf(0.0, _shield_stagger - delta)
	_lunge = maxf(0.0, _lunge - delta)
	_shot_flash = maxf(0.0, _shot_flash - delta)
	_walking = false
	if _lift_left > 0.0:
		# Sample from the takeoff point so landing cannot drift or extend the freeze.
		_lift_left = maxf(0.0, _lift_left - delta) if frost_remaining > 0.0 else 0.0
		var t := _lift_left / LIFT_DURATION
		position.y = _ground_y - LIFT_HEIGHT * 4.0 * t * (1.0 - t)
	queue_redraw()
	if frost_remaining > 0.0:
		return
	var distance := player.position.x - position.x
	var along_route := distance * advance_direction
	# Do not start or continue a burst from behind the camera.
	if along_route > REAR_DISTANCE or along_route < -WAKE_DISTANCE:
		state = "idle"
		return
	_timer -= delta
	_cooldown = maxf(0.0, _cooldown - delta)
	if role not in ["assault", "shield"] and _cooldown <= 0.0 and absf(distance) < 20.0 and absf(player.position.y - position.y) < 15.0:
		if player.health.apply_damage(10):
			player.health.set_invulnerable(0.20)
			_cooldown = 0.85
			_lunge = 0.17
			if player.health.current == 0:
				return
	match state:
		"idle":
			_facing = -1.0 if distance < 0.0 else 1.0
			state = "windup"
			_attack_feedback = {}
			match role:
				"heavy": _lock_sound.pitch_scale = 0.76
				"marksman": _lock_sound.pitch_scale = 1.35
				_: _lock_sound.pitch_scale = 1.0
			_lock_sound.play()
			match role:
				"heavy": _timer = 0.42
				"marksman": _timer = MARKSMAN_AIM
				"shield": _timer = 0.48
				"assault": _timer = 0.40
				# Launch the first drone before long-range freeze can lock us down.
				"operator": _timer = 0.10 if _drones.is_empty() else 0.32
				_: _timer = 0.24 if firing_lane == FiringLane.STANDARD else LANE_WINDUP
			_windup_total = _timer
		"windup":
			if distance * _facing < -12.0:
				state = "idle"
				return
			if _timer > 0.0:
				return
			match role:
				"assault":
					state = "charge"
					# Commit through the target, then skid past a successful dodge.
					_timer = (absf(distance) + 46.0) / CHARGE_SPEED
				"operator":
					_launch_drone()
					state = "recover"
					_timer = 1.35
				_:
					state = "burst"
					match role:
						"heavy": _burst_left = 5
						"marksman": _burst_left = 1
						"shield": _burst_left = 2
						_: _burst_left = 3
					_timer = 0.0
		"charge":
			var next_x := position.x + _facing * CHARGE_SPEED * delta
			_walking = true
			_walk_clock += delta * 1.8
			if absf(distance) < 20.0 and absf(player.position.y - position.y) < 15.0:
				if not player.health.apply_damage(19) and player.is_evading():
					player.forest_dodge(_attack_feedback)
				_lunge = 0.17
				state = "recover"
				_timer = 0.85
			if absf(distance) <= absf(next_x - position.x) + 3.0 and absf(player.position.y - position.y) >= 15.0 and absf(player.position.y - position.y) <= 70.0:
				player.forest_dodge(_attack_feedback)
			position.x = next_x
			if _timer <= 0.0 and state == "charge":
				state = "recover"
				_timer = 0.48
		"burst":
			if _timer <= 0.0:
				_fire()
				_burst_left -= 1
				if firing_lane == FiringLane.ALTERNATING:
					_timer = LANE_BURST_GAP
				else:
					_timer = 0.14 if role == "heavy" else 0.17
				if _burst_left <= 0:
					state = "recover"
					match role:
						"marksman": _timer = 1.55
						"heavy": _timer = 1.20
						_: _timer = 0.9
		"recover":
			if role == "assault":
				_facing = -1.0 if distance < 0.0 else 1.0
				position.x -= _facing * 42.0 * delta
				_walking = true
			elif role != "heavy":
				_facing = -1.0 if distance < 0.0 else 1.0
				var goal := clampf(player.position.x - _facing * 110.0, _home_x - 38.0, _home_x + 38.0)
				_walking = absf(goal - position.x) > 1.0
				position.x = move_toward(position.x, goal, 45.0 * delta)
			if _walking:
				_walk_clock += delta
			if _timer <= 0.0:
				state = "idle"

func _lane_y() -> float:
	match firing_lane:
		FiringLane.HIGH: return HIGH_LANE_Y
		FiringLane.LOW: return LOW_LANE_Y
		FiringLane.ALTERNATING:
			return LOW_LANE_Y if state == "burst" and _burst_left == 2 else HIGH_LANE_Y
	return -FIRE_HEIGHT

func _shot_tip(lane: float, overhead: bool) -> Vector2:
	if overhead:
		return Art.muzzle_position(role, 1, 0.0)
	var muzzle := Art.muzzle_position(role, 1, 0.0)
	var extension := 8.0 if role == "marksman" else 3.0
	return Vector2(muzzle.x - extension, lane)

func _fire() -> void:
	var shot := Shot.new()
	shot.shooter = self
	shot.player = player
	shot.attack_feedback = _attack_feedback
	_last_overhead = split_burst and _burst_left in [4, 3]
	_last_lane_y = _lane_y()
	var tip := _shot_tip(_last_lane_y, _last_overhead)
	var direction := HIGH_BURST_DIRECTION if _last_overhead else Vector2.LEFT
	shot.position = position + Vector2(-_facing * tip.x, tip.y)
	shot.direction = Vector2(-_facing * direction.x, direction.y)
	shot.overhead = _last_overhead
	shot.infantry_lane = firing_lane == FiringLane.STANDARD
	shot.damage = 14 if role == "heavy" else 12
	shot.speed = 435.0 if role == "heavy" else 385.0
	if role == "heavy":
		shot.report = Shot.Report.HEAVY
	elif role == "marksman":
		shot.report = Shot.Report.MARKSMAN
		shot.damage = 18
		shot.speed = 520.0
	if firing_lane != FiringLane.STANDARD:
		shot.lane_color = HIGH_LANE_COLOR if _last_lane_y == HIGH_LANE_Y else LOW_LANE_COLOR
	get_parent().add_child(shot)
	_shot_flash = 0.095

func _launch_drone() -> void:
	_drones = _drones.filter(func(reference: WeakRef) -> bool: return is_instance_valid(reference.get_ref()) and not reference.get_ref().is_queued_for_deletion())
	if _drones.size() >= 2:
		return
	var drone := Drone.new()
	drone.player = player
	drone.position = position + Vector2(_facing * 10.0, -46.0)
	get_parent().add_child(drone)
	_drones.append(weakref(drone))

func _armored() -> bool:
	var guarded := (role == "heavy" and state != "recover") or (role == "shield" and _shield_stagger <= 0.0)
	return guarded and signf(player.position.x - position.x) == _facing

func _light_infantry() -> bool:
	return not elevated and role in ["rifle", "assault"]

func rys_assist() -> void:
	crossfire_freeze()
	if _light_infantry() and _lift_left <= 0.0:
		_ground_y = position.y
		_lift_left = LIFT_DURATION
		_impact_direction = signf(position.x - player.position.x)

func crossfire_freeze() -> void:
	frost_remaining = 1.6
	if role == "shield":
		_reward_armor_break()
		_shield_stagger = SHIELD_STAGGER
		state = "recover"
		_timer = 0.45
	queue_redraw()

func freeze() -> void:
	if _armored():
		return
	frost_remaining = 0.9
	queue_redraw()

func weak_point_open() -> bool:
	return not _armored()

func weak_point() -> Vector2:
	return global_position + Vector2(0, -21)

func lynx_target_center() -> Vector2:
	return global_position + Vector2(0, -14)

func lynx_target_radius() -> float:
	return 24.0

func reflected_hit(amount: int) -> bool:
	return apply_damage(amount, true)

func lynx_strike() -> bool:
	if role == "heavy":
		var was_armored := _armored()
		if not apply_damage(16, true):
			return false
		if was_armored:
			_reward_armor_break()
		if _hp > 0:
			state = "recover"
			_timer = 1.2
			frost_remaining = maxf(frost_remaining, 0.8)
		return true
	return apply_damage(_max_hp, true)

func _reward_armor_break() -> void:
	if not _armor_rewarded:
		_armor_rewarded = true
		player.earn_teamwork(PlayerBase.TEAMWORK_ARMOR)

func team_hit(amount: int) -> bool:
	return apply_damage(amount, true, true)

func apply_damage(amount: int, pierce := false, team := false) -> bool:
	if _hp <= 0:
		return false
	if not pierce and _armored():
		Feedback.burst(self, global_position + Vector2(_facing * 10, -18), Vector2(-_facing, 0), "armor")
		_guard_flash = 0.14
		queue_redraw()
		return false
	if not team:
		Feedback.burst(self, global_position + Vector2(0, -18), Vector2(signf(position.x - player.position.x), 0), "hit")
	_impact_direction = signf(position.x - player.position.x)
	_hp -= amount
	_flash = 0.12
	if _hp <= 0:
		if not team:
			Feedback.burst(self, global_position + Vector2(0, -18), Vector2(-_facing, 0), "death")
		defeated.emit()
		queue_free()
	return true

func _preserve_charge_pose() -> bool:
	# Preserve the red beret's warning lean while the charge is live.
	return role == "assault" and not elevated and state in ["windup", "charge"] and frost_remaining <= 0.0

func _body_angle() -> float:
	if tag_hold > 0:
		return 0.12
	if _light_infantry() and not _preserve_charge_pose():
		var kick := 0.18 * _flash / 0.12
		if _lift_left > 0.0:
			kick += 0.20 * (_ground_y - position.y) / LIFT_HEIGHT
		if kick > 0.0:
			return kick * _impact_direction * -_facing
	if frost_remaining > 0.0:
		return 0.0
	if state == "windup" and _windup_total > 0.0:
		var readiness := 1.0 - clampf(_timer / _windup_total, 0.0, 1.0)
		match role:
			"assault": return -0.14 * readiness
			"shield": return -0.07 * readiness
			"heavy": return 0.06 * readiness
			"marksman": return 0.035 * readiness
			"operator": return 0.05 * readiness
	if state == "charge":
		return -0.14
	if _shot_flash > 0.0:
		return 0.08 * clampf(_shot_flash / 0.095, 0.0, 1.0)
	return 0.0

func _draw() -> void:
	if _lift_left > 0.0:
		var floor_y := _ground_y - position.y
		draw_rect(Rect2(-8, floor_y - 1, 16, 2), Color("#152337aa"))
		for x in [-6, 6]:
			draw_line(Vector2(x, 0), Vector2(x, floor_y), Color("#94ecffbb"), 1.0)
	var tint := Color.WHITE
	if frost_remaining > 0.0:
		tint = Color("#a0e8ff")
	elif _flash > 0.0:
		tint = Color(1.32, 1.12, 0.85)
	var pose := int(_walk_clock * WALK_RATE) % Art.WALK_FRAMES.size() if _walking else 1
	var lunge := -roundf(_lunge / 0.17 * 4.0)
	if _preserve_charge_pose():
		lunge += roundf(3.0 * _flash / 0.12) * _impact_direction * -_facing
	if _shot_flash > 0.06:
		lunge += 2.0
	# The sprites share a boot anchor at the origin. Lean into an attack and
	# settle back after the shot without moving the gameplay collision shape.
	var body_angle := _body_angle() * -_facing
	draw_set_transform(Vector2.ZERO, body_angle, Vector2(-_facing, 1))
	Art.draw_soldier(self, role, pose, tint, lunge)
	if role == "marksman":
		var scope := Art.muzzle_position(role, pose, lunge) + Vector2(6, -3)
		draw_rect(Rect2(scope, Vector2(7, 3)), Color("#313448"))
		draw_rect(Rect2(scope, Vector2(2, 2)), Color("#ffc186"))
		if state == "windup" and _timer < 0.18:
			draw_line(scope + Vector2(1, -2), scope + Vector2(1, 3), Color("#ffe5a4"), 1.0)
			draw_line(scope + Vector2(-1, 0), scope + Vector2(3, 0), Color("#ffe5a4"), 1.0)
	elif role == "shield":
		var lowered := _shield_stagger > 0.0
		var plate := Rect2(-15, -14 if lowered else -30, 8, 13 if lowered else 24)
		draw_rect(plate, Color("#b8c9ce") if _guard_flash > 0.0 else Color("#394d58"))
		draw_rect(Rect2(plate.position + Vector2(1, 1), Vector2(6, 2)), Color("#80a9ad"))
		draw_rect(Rect2(plate.position + Vector2(2, 4), Vector2(4, 2)), Color("#172839"))
		# Broad rim and viewport stay visible against the dark street.
		draw_line(plate.position, plate.position + Vector2(0, plate.size.y), Color("#90a6a4"), 1.0)
		draw_line(plate.position + Vector2(1, plate.size.y - 2), plate.position + Vector2(7, plate.size.y - 2), Color("#738b88"), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-_facing, 1))
	if state == "charge" and frost_remaining <= 0.0:
		for i in 3:
			var tail := Vector2(9, -7 - i * 8)
			draw_line(tail, tail + Vector2(12 + (i % 2) * 8, 0), Color("#ffab62"), 1.5)
	if role not in ["assault", "operator"]:
		var overhead := _last_overhead if _shot_flash > 0.0 else (split_burst and state == "burst" and _burst_left in [4, 3])
		var lane := _last_lane_y if _shot_flash > 0.0 else _lane_y()
		var tip := _shot_tip(lane, overhead)
		var muzzle := Art.muzzle_position(role, pose, lunge).rotated(_body_angle())
		var forward := HIGH_BURST_DIRECTION if overhead else Vector2.LEFT
		draw_line(muzzle + Vector2(7, 0), tip - forward * 5.0, Color("#27333e"), 3.0)
		draw_line(tip - forward * 5.0, tip, Color("#9ea9ad"), 2.0)
		if _shot_flash > 0.0:
			var flash_color := LOW_LANE_COLOR if lane == LOW_LANE_Y else HIGH_LANE_COLOR
			Shot.muzzle_flash(self, tip, forward, flash_color, _shot_flash / 0.095, 12.0 if role == "heavy" else 8.0)
	var bar_y := -45 if role == "heavy" else -40
	draw_rect(Rect2(-7, bar_y, 14, 2), Color("#392e37"))
	draw_rect(Rect2(-7, bar_y, 14.0 * _hp / float(_max_hp), 2), Color("#f28a57"))
	if frost_remaining > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -4), Vector2(-5, -12),
			Vector2(0, -6), Vector2(6, -14), Vector2(11, -2), Vector2(11, 0), Vector2(-10, 0)]), Color("#4cb8e6"))
		draw_rect(Rect2(-6, -27, 11, 2), Color("#b5f5ff"))

	if not elevated and frost_remaining <= 0.0:
		if firing_lane != FiringLane.STANDARD and (state == "windup" or state == "burst"):
			var lane := _lane_y()
			var color := HIGH_LANE_COLOR if lane == HIGH_LANE_Y else LOW_LANE_COLOR
			color.a = lerpf(0.48, 1.0, 1.0 - clampf(_timer / LANE_WINDUP, 0.0, 1.0))
			for offset in range(20, 240, 13):
				var tip := _shot_tip(lane, false)
				draw_line(tip - Vector2(offset, 0), tip - Vector2(offset + 7, 0), color, 1.0)
		elif state == "windup":
			draw_arc(Vector2(0, -20), 20, 0, TAU, 24, Color("#ffd36d"), 1.5)
			var lane := -FIRE_HEIGHT
			if role == "assault":
				lane = -3.0
			if role != "operator":
				var aim_color := Color("#ffd2a2") if role == "marksman" and _timer < 0.18 else Color("#ffa05d")
				var dash_length := 9 if role == "marksman" else 6
				for offset in range(16, 240, 12):
					var tip := _shot_tip(lane, false)
					draw_line(tip - Vector2(offset, 0), tip - Vector2(offset + dash_length, 0), aim_color, 1.0)
					if split_burst:
						var raised_tip := _shot_tip(lane, true)
						draw_line(raised_tip + HIGH_BURST_DIRECTION * offset,
							raised_tip + HIGH_BURST_DIRECTION * (offset + 6), Color("#ff7752"), 1.5)
			else:
				draw_line(Vector2(-4,-43), Vector2(-16,-55), Color("#ffd36d"), 2.0)
				draw_line(Vector2(-16,-55), Vector2(-11,-54), Color("#ffd36d"), 2.0)
		if role == "heavy" and _armored():
			var color := Color("#fff3a6") if _guard_flash > 0.0 else Color("#b9b7a1")
			draw_line(Vector2(-12, -30), Vector2(-12, -4), color, 2.0)
		elif role == "heavy" and state == "recover":
			draw_arc(Vector2(0,-20), 18, 0, TAU, 24, Color("#72e1de"), 1.5)
