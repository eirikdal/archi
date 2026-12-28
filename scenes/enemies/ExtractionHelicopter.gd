extends StaticBody2D

signal crashing
signal defeated

enum State { ARRIVAL, AIM, BURST, MISSILE_GAP, RECOVER, CRASH, WRECK }

const ART := preload("res://art/night/extraction_helicopter.png")
const Shot := preload("res://scenes/enemies/ForestShot.gd")
const LOCK := preload("res://art/effects/ng_enemy_lock.wav")
const MISSILE_MARK := preload("res://art/effects/ng_lock.wav")
const IMPACT := preload("res://art/effects/ng_tank_hit.wav")
const MAX_HULL := 100
const PHASE_FLOORS := [0, 68, 34, 0]
const EXPOSURE_BUDGET := [0, 16, 15, 14]
const EXPOSURE_TIME := [0.0, 1.32, 1.48, 1.28]
const CRASH_DURATION := 1.40
const CRASH_IMPACT := 0.58
const HIGH_Y := 19.0
const LOW_Y := 32.0
const BLAST_RADIUS := 34.0
const INK := Color("#202731")
const AMBER := Color("#ffbd7b")
const RED := Color("#fc795c")
const TEAL := Color("#83eece")

var player: PlayerBase
var hull := MAX_HULL
var phase := 1
var state := State.ARRIVAL
var remaining := 1.05
var strike_x := 0.0

var _lane := HIGH_Y
var _missiles_left := 0
var _exposure_left := 0
var _crash_start := Vector2.ZERO
var _crash_angle := 0.0
var _crash_landed := false
var _shots_left := 0
var _burst_feedback := {}
var _home_x := 0.0
var _rotor := 0.0
var _flash := 0.0
var _blast := 0.0
var _muzzle_flash := 0.0
var _vent_open := 0.0
var _fired_lane := HIGH_Y
var _sound: AudioStreamPlayer2D
var _cue: AudioStreamPlayer2D

func _ready() -> void:
	_home_x = position.x
	z_index = 2
	collision_layer = 2
	collision_mask = 0
	var body := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(60, 33)
	body.shape = shape
	body.position.x = 5
	add_child(body)
	player.add_collision_exception_with(self)
	add_to_group("lynx_target")
	_sound = AudioStreamPlayer2D.new()
	_sound.bus = &"Effects"
	_sound.volume_db = -5.0
	add_child(_sound)
	_cue = AudioStreamPlayer2D.new()
	_cue.bus = &"Warnings"
	_cue.volume_db = -2.0
	_cue.max_distance = 425.0
	add_child(_cue)

func _physics_process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta)
	_blast = maxf(0.0, _blast - delta)
	_muzzle_flash = maxf(0.0, _muzzle_flash - delta)
	# The visible shutters track the actual damage window and its budget.
	var vent_target := 1.0 if state == State.RECOVER and _exposure_left > 0 else 0.0
	_vent_open = move_toward(_vent_open, vent_target, delta * 9.0)
	_rotor += delta * (23.0 if phase < 3 else 13.0)
	remaining -= delta
	match state:
		State.ARRIVAL:
			_home_in(delta, 15.0 if phase == 3 else -34.0, 100.0)
			position.x = move_toward(position.x, _home_x - 24.0 if phase == 2 else _home_x, 70.0 * delta)
			if remaining <= 0:
				_aim()
		State.AIM:
			if remaining <= 0:
				if phase == 2:
					_missiles_left -= 1
					if _missiles_left > 0:
						state = State.MISSILE_GAP
						remaining = 0.31
					else:
						_open_hull()
					_resolve_missile()
				else:
					state = State.BURST
					_fire()
		State.BURST:
			if phase == 1:
				position.x = move_toward(position.x, _home_x + 26.0, 38.0 * delta)
			if remaining <= 0:
				if _shots_left == 0:
					_open_hull()
				else:
					_fire()
		State.MISSILE_GAP:
			if remaining <= 0:
				_mark_missile(0.68)
		State.RECOVER:
			_home_in(delta, [-34.0, 2.0, -33.0, 17.0][phase], 150.0)
			if remaining <= 0:
				_aim()
		State.CRASH:
			_update_crash()
	queue_redraw()

func _home_in(delta: float, height: float, speed: float) -> void:
	position.y = move_toward(position.y, height, speed * delta)

func _aim() -> void:
	state = State.AIM
	remaining = 0.86 if phase < 3 else 0.68
	_lane = HIGH_Y
	_shots_left = 3 if phase == 1 else 4
	_burst_feedback = {}
	if phase == 2:
		_missiles_left = 2
		_mark_missile(0.88)
	else:
		_play_cue(LOCK, 1.1)

func _mark_missile(warning_time: float) -> void:
	state = State.AIM
	remaining = warning_time
	strike_x = player.global_position.x
	_burst_feedback = {}
	_play_cue(MISSILE_MARK, 0.85 if _missiles_left == 2 else 1.10)

func _play_cue(stream: AudioStream, pitch: float) -> void:
	_cue.stream = stream
	_cue.pitch_scale = pitch
	_cue.play()

func _fire() -> void:
	var shot := Shot.new()
	shot.player = player
	shot.shooter = self
	shot.position = Vector2(position.x + 30.0, _lane)
	shot.direction = Vector2.RIGHT
	shot.report = Shot.Report.ROTORCRAFT
	shot.speed = 360.0
	shot.damage = 13 if phase == 3 else 10
	shot.attack_feedback = _burst_feedback
	shot.lane_color = AMBER if _lane == HIGH_Y else RED
	get_parent().add_child(shot)
	_fired_lane = _lane
	_muzzle_flash = 0.09
	_shots_left -= 1
	remaining = 0.30 if phase == 1 else (0.53 if _lane == LOW_Y else 0.45)
	if phase == 3:
		_lane = LOW_Y if _lane == HIGH_Y else HIGH_Y

func _resolve_missile() -> void:
	_blast = 0.30
	_sound.stream = IMPACT
	_sound.pitch_scale = 0.83
	_sound.play()
	var distance := absf(player.global_position.x - strike_x)
	if distance > BLAST_RADIUS:
		return
	if player.global_position.y < 11.0 or player.is_evading():
		player.forest_dodge(_burst_feedback)
	elif player.health.apply_damage(20):
		player.health.set_invulnerable(0.20)

func _open_hull() -> void:
	state = State.RECOVER
	remaining = EXPOSURE_TIME[phase]
	_exposure_left = EXPOSURE_BUDGET[phase]
	_play_cue(LOCK, 1.65)

func impact_armored() -> bool:
	return state != State.RECOVER or _exposure_left <= 0

func apply_damage(amount: int) -> bool:
	if amount <= 0 or impact_armored() or not is_physics_processing():
		return false
	_damage_hull(clampi(amount, 3, 7))
	return true

func reflected_hit(_amount: int) -> bool:
	return _force_opening(9)

func lynx_strike() -> bool:
	if impact_armored() or not is_physics_processing():
		return false
	_damage_hull(11)
	return true

func _force_opening(amount: int) -> bool:
	if hull == 0 or not is_physics_processing() or (state == State.RECOVER and _exposure_left <= 0):
		return false
	if state != State.RECOVER:
		_open_hull()
	_damage_hull(amount)
	return true

func lynx_target_center() -> Vector2:
	return global_position + Vector2(5, 0)

func lynx_target_radius() -> float:
	return 34.0

func can_receive_charged_tag() -> bool:
	return hull > 0 and is_physics_processing() and (state != State.RECOVER or _exposure_left > 0)

func charged_tag() -> bool:
	return _force_opening(12)

func _damage_hull(amount: int) -> void:
	var damage := mini(amount, _exposure_left)
	_exposure_left -= damage
	hull = maxi(PHASE_FLOORS[phase], hull - damage)
	_flash = 0.12
	if hull == 0:
		state = State.CRASH
		remaining = CRASH_DURATION
		_crash_start = position
		_muzzle_flash = 0.0
		_blast = 0.0
		remove_from_group("lynx_target")
		set_deferred("collision_layer", 0)
		_sound.stop()
		_cue.stop()
		crashing.emit()
	elif hull == PHASE_FLOORS[phase]:
		phase += 1
		state = State.ARRIVAL
		remaining = 1.0
	elif _exposure_left <= 0:
		remaining = minf(remaining, 0.34)

func _update_crash() -> void:
	var elapsed := CRASH_DURATION - remaining
	var fall := clampf(elapsed / CRASH_IMPACT, 0.0, 1.0)
	position = _crash_start.lerp(Vector2(_home_x - 65.0, 4.0), fall)
	position.y -= sin(fall * PI) * 20.0
	_crash_angle = -0.32 * sin(fall * PI * 0.68)
	if fall >= 1.0 and not _crash_landed:
		_crash_landed = true
		_sound.stream = IMPACT
		_sound.pitch_scale = 0.66
		_sound.play()
		player.Feedback.burst(self, global_position + Vector2(8, 13), Vector2.LEFT, "death")
	if remaining <= 0.0:
		state = State.WRECK
		set_physics_process(false)
		defeated.emit()

func stop() -> void:
	_vent_open = 0.0
	set_physics_process(false)
	_sound.stop()
	_cue.stop()
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	queue_redraw()

func _missile_warning_progress() -> float:
	var duration := 0.88 if _missiles_left == 2 else 0.68
	return 1.0 - clampf(remaining / duration, 0.0, 1.0)

func _draw() -> void:
	var wreck := state == State.WRECK
	var tint := Color("#777d78") if wreck else Color.WHITE
	var light := AMBER if impact_armored() else TEAL
	if _flash > 0:
		tint = Color(1.35, 1.24, 1.05)
	draw_set_transform(Vector2.ZERO, _crash_angle)
	var size := ART.get_size() * 0.25
	draw_texture_rect(ART, Rect2(Vector2(-76, 20.0 - size.y), size), false, tint)
	var mast_y := 21.0 - size.y
	var rotor_span := 13.0 if _crash_landed else 28.0 + absf(sin(_rotor)) * 31.0
	draw_line(Vector2(-13 - rotor_span, mast_y), Vector2(-13 + rotor_span, mast_y), INK, 3)
	draw_line(Vector2(-13 - rotor_span, mast_y - 1), Vector2(-13 + rotor_span, mast_y - 1), Color("#a2a99b"), 1)
	if phase == 3:
		for i in 3:
			var drift := fmod(_rotor * 0.7 + i * 5.0, 15.0)
			draw_circle(Vector2(-24 - drift, -15 - drift), 2.0 + drift * 0.15, Color(INK, 0.45 * (1.0 - drift / 15.0)))
	draw_set_transform(Vector2.ZERO)
	if state == State.CRASH and _crash_landed:
		var impact_age := CRASH_DURATION - remaining - CRASH_IMPACT
		for i in 6:
			var offset := Vector2((i - 2.5) * impact_age * 72, -impact_age * (17 + i * 4))
			var dust := Color("#a8917755").lerp(Color("#675b4b00"), clampf(impact_age, 0.0, 1.0))
			draw_circle(Vector2(8, 14) + offset, 3 + impact_age * 7, dust)
	if wreck or state == State.CRASH:
		return
	# The intake sits over the artwork's engine vent. Its plates separate when
	# the damage window opens and close when the current budget is spent.
	var vent := Vector2(-27, -9)
	draw_rect(Rect2(vent + Vector2(-9, -5), Vector2(18, 10)), INK)
	draw_rect(Rect2(vent + Vector2(-7, -3), Vector2(14, 6)), Color("#32494a"))
	if _vent_open > 0.0:
		var glow := Color(TEAL, 0.35 + 0.6 * _vent_open)
		draw_rect(Rect2(vent + Vector2(-6, -2), Vector2(12, 4)), glow)
	var gap := 4.0 * _vent_open
	for side: float in [-1.0, 1.0]:
		var shutter := vent + Vector2(side * (3.5 + gap), 0)
		draw_rect(Rect2(shutter + Vector2(-3, -4), Vector2(6, 8)), Color("#57625b"))
		draw_line(shutter + Vector2(-2, -2), shutter + Vector2(2, -2), Color("#a7b1a0"), 1.0)
	draw_rect(Rect2(-11, -5, 15, 3), light)
	if not impact_armored():
		draw_rect(Rect2(-12, 0, 17, 2), INK)
		draw_rect(Rect2(-12, 0, 17.0 * _exposure_left / EXPOSURE_BUDGET[phase], 2), TEAL)
	if not is_physics_processing():
		return
	if state == State.AIM and phase == 2:
		var x := strike_x - global_position.x
		var ground := 35.0 - global_position.y
		draw_line(Vector2(x - BLAST_RADIUS, ground), Vector2(x + BLAST_RADIUS, ground), RED, 3)
		draw_line(Vector2(x, ground - 6), Vector2(x, ground), AMBER, 2)
		for i in _missiles_left:
			draw_rect(Rect2(x - 4 + i * 7, ground + 4, 5, 2), AMBER)
		# A narrowing ground bracket makes the timing visible without text.
		var progress := _missile_warning_progress()
		for side: float in [-1.0, 1.0]:
			var bracket_x := x + side * lerpf(BLAST_RADIUS, 5.0, progress)
			draw_line(Vector2(bracket_x, ground - 7), Vector2(bracket_x, ground + 1), AMBER, 2)
		if remaining < 0.37:
			var fall := clampf(remaining / 0.37, 0.0, 1.0)
			var tip := Vector2(x, ground - fall * 122)
			draw_line(tip - Vector2(0, 13), tip, AMBER, 2)
	elif state in [State.AIM, State.BURST] and _shots_left > 0:
		var lane_y := _lane - global_position.y
		var warning := AMBER if _lane == HIGH_Y else RED
		draw_line(Vector2(25, 12), Vector2(30, lane_y), INK, 3)
		for offset in range(30, 265, 13):
			draw_line(Vector2(offset, lane_y), Vector2(offset + 8, lane_y), warning, 1.5)
	if _muzzle_flash > 0:
		var muzzle := Vector2(30, _fired_lane - global_position.y)
		draw_line(Vector2(25, 12), muzzle, INK, 3)
		Shot.muzzle_flash(self, muzzle, Vector2.RIGHT, AMBER if _fired_lane == HIGH_Y else RED, _muzzle_flash / 0.09, 13.0)
	if _blast > 0:
		var ground := Vector2(strike_x - global_position.x, 34.0 - global_position.y)
		var spread := BLAST_RADIUS * (1.0 - _blast / 0.30)
		draw_arc(ground, maxf(2.0, spread), PI, TAU, 20, Color(RED, _blast / 0.30), 3)
