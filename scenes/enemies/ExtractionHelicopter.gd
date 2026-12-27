extends StaticBody2D

signal defeated

enum State { ARRIVAL, AIM, BURST, RECOVER, WRECK }

const ART := preload("res://art/night/extraction_helicopter.png")
const Shot := preload("res://scenes/enemies/ForestShot.gd")
const LOCK := preload("res://art/effects/ng_enemy_lock.wav")
const IMPACT := preload("res://art/effects/ng_tank_hit.wav")
const MAX_HULL := 100
const PHASE_FLOORS := [0, 68, 34, 0]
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
var _shots_left := 0
var _burst_feedback := {}
var _home_x := 0.0
var _rotor := 0.0
var _flash := 0.0
var _blast := 0.0
var _muzzle_flash := 0.0
var _fired_lane := HIGH_Y
var _sound: AudioStreamPlayer2D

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

func _physics_process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta)
	_blast = maxf(0.0, _blast - delta)
	_muzzle_flash = maxf(0.0, _muzzle_flash - delta)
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
		State.RECOVER:
			_home_in(delta, [-34.0, 2.0, -33.0, 17.0][phase], 150.0)
			if remaining <= 0:
				_aim()
		State.WRECK:
			_home_in(delta, 20.0, 92.0)
			if position.y >= 20.0:
				set_physics_process(false)
	queue_redraw()

func _home_in(delta: float, height: float, speed: float) -> void:
	position.y = move_toward(position.y, height, speed * delta)

func _aim() -> void:
	state = State.AIM
	remaining = 0.86 if phase < 3 else 0.68
	strike_x = player.global_position.x
	_lane = HIGH_Y
	_shots_left = 2 if phase == 1 else 3
	_burst_feedback = {}
	_sound.stream = LOCK
	_sound.pitch_scale = 0.77 if phase == 2 else 1.1
	_sound.play()

func _fire() -> void:
	var shot := Shot.new()
	shot.player = player
	shot.shooter = self
	shot.position = Vector2(position.x + 30.0, _lane)
	shot.direction = Vector2.RIGHT
	shot.speed = 360.0
	shot.damage = 10
	shot.attack_feedback = _burst_feedback
	shot.lane_color = AMBER if _lane == HIGH_Y else RED
	get_parent().add_child(shot)
	_fired_lane = _lane
	_muzzle_flash = 0.09
	_shots_left -= 1
	remaining = 0.30 if phase == 1 else 0.48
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
	elif player.health.apply_damage(16):
		player.health.set_invulnerable(0.20)

func _open_hull() -> void:
	state = State.RECOVER
	remaining = [0.0, 1.82, 1.70, 1.48][phase]
	_sound.stream = LOCK
	_sound.pitch_scale = 1.65
	_sound.play()

func impact_armored() -> bool:
	return state != State.RECOVER

func apply_damage(amount: int) -> bool:
	if amount <= 0 or state != State.RECOVER or not is_physics_processing():
		return false
	_damage_hull(clampi(amount, 3, 7))
	return true

func reflected_hit(_amount: int) -> bool:
	if state == State.WRECK or not is_physics_processing():
		return false
	_open_hull()
	_damage_hull(9)
	return true

func lynx_strike() -> bool:
	if impact_armored() or not is_physics_processing():
		return false
	_damage_hull(11)
	return true

func lynx_target_center() -> Vector2:
	return global_position + Vector2(5, 0)

func lynx_target_radius() -> float:
	return 34.0

func charged_tag() -> bool:
	if not is_physics_processing() or state == State.WRECK:
		return false
	_open_hull()
	_damage_hull(12)
	return true

func _damage_hull(amount: int) -> void:
	hull = maxi(PHASE_FLOORS[phase], hull - amount)
	_flash = 0.12
	if hull == 0:
		state = State.WRECK
		remove_from_group("lynx_target")
		set_deferred("collision_layer", 0)
		_sound.stream = IMPACT
		_sound.play()
		defeated.emit()
	elif hull == PHASE_FLOORS[phase]:
		phase += 1
		state = State.ARRIVAL
		remaining = 1.0

func stop() -> void:
	set_physics_process(false)
	_sound.stop()
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	queue_redraw()

func _draw() -> void:
	var wreck := state == State.WRECK
	var tint := Color("#777d78") if wreck else Color.WHITE
	var light := TEAL if state == State.RECOVER else AMBER
	if _flash > 0:
		tint = Color(1.35, 1.24, 1.05)
	var size := ART.get_size() * 0.25
	draw_texture_rect(ART, Rect2(Vector2(-76, 20.0 - size.y), size), false, tint)
	var mast_y := 21.0 - size.y
	var rotor_span := 13.0 if wreck else 28.0 + absf(sin(_rotor)) * 31.0
	draw_line(Vector2(-13 - rotor_span, mast_y), Vector2(-13 + rotor_span, mast_y), INK, 3)
	draw_line(Vector2(-13 - rotor_span, mast_y - 1), Vector2(-13 + rotor_span, mast_y - 1), Color("#a2a99b"), 1)
	if phase == 3:
		for i in 3:
			var drift := fmod(_rotor * 0.7 + i * 5.0, 15.0)
			draw_circle(Vector2(-24 - drift, -15 - drift), 2.0 + drift * 0.15, Color(INK, 0.45 * (1.0 - drift / 15.0)))
	if wreck:
		return
	draw_rect(Rect2(-11, -5, 15, 3), light)
	if not is_physics_processing():
		return
	if state == State.AIM and phase == 2:
		var x := strike_x - global_position.x
		var ground := 35.0 - global_position.y
		draw_line(Vector2(x - BLAST_RADIUS, ground), Vector2(x + BLAST_RADIUS, ground), RED, 3)
		draw_line(Vector2(x, ground - 6), Vector2(x, ground), AMBER, 2)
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
		draw_line(muzzle, muzzle + Vector2(9, 0), AMBER, 3)
		draw_line(muzzle, muzzle + Vector2(5, 0), Color("#fff6cf"), 1)
	if _blast > 0:
		var ground := Vector2(strike_x - global_position.x, 34.0 - global_position.y)
		var spread := BLAST_RADIUS * (1.0 - _blast / 0.30)
		draw_arc(ground, maxf(2.0, spread), PI, TAU, 20, Color(RED, _blast / 0.30), 3)
