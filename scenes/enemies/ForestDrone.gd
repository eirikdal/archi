extends StaticBody2D
## An operator's short-range attack drone, with a predictable exposed firing pass.

const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
const Art := preload("res://scenes/enemies/InfantryArt.gd")
const Shot := preload("res://scenes/enemies/ForestShot.gd")
const CRUISE_Y := -5.0
const FIRE_Y := 22.0

var player: PlayerBase
var _hp := 8
var frost_remaining := 0.0
var tag_hold := 0.0
var state := "approach"
var _timer := 0.0
var _flash := 0.0
var _muzzle_flash := 0.0
var _facing := -1.0
var _age := 0.0
var _rotor: AudioStreamPlayer2D

func _ready() -> void:
	add_to_group("lynx_target")
	add_to_group("claw_target")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	collision_layer = 2
	collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20.0, 10.0)
	collision.shape = shape
	add_child(collision)
	player.add_collision_exception_with(self)
	z_index = 3
	_rotor = AudioStreamPlayer2D.new()
	var rotor_stream := preload("res://art/effects/ng_rotor.wav").duplicate() as AudioStreamWAV
	rotor_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rotor_stream.loop_end = int(rotor_stream.get_length() * rotor_stream.mix_rate)
	_rotor.stream = rotor_stream
	_rotor.max_distance = 205.0
	_rotor.volume_db = -14.0
	_rotor.bus = &"Effects"
	add_child(_rotor)
	_rotor.play()

func freeze() -> void:
	frost_remaining = 0.9

func weak_point_open() -> bool:
	return true

func weak_point() -> Vector2:
	return global_position

func lynx_target_center() -> Vector2:
	return global_position

func lynx_target_radius() -> float:
	return 31.0

func reflected_hit(amount: int) -> bool:
	return apply_damage(amount)

func lynx_strike() -> bool:
	return apply_damage(8)

func team_hit(amount: int) -> bool:
	return apply_damage(amount, true)

func apply_damage(amount: int, team := false) -> bool:
	if _hp <= 0:
		return false
	if not team:
		Feedback.burst(self, global_position, Vector2(signf(position.x - player.position.x), 0), "hit")
	_hp -= amount
	_flash = 0.14
	if _hp <= 0:
		if not team:
			Feedback.burst(self, global_position, Vector2.RIGHT, "death")
		queue_free()
	return true

func _physics_process(delta: float) -> void:
	if tag_hold > 0:
		tag_hold = maxf(0, tag_hold - delta)
		return
	_age += delta
	if _age > 18.0:
		queue_free()
		return
	frost_remaining = maxf(0.0, frost_remaining - delta)
	_flash = maxf(0.0, _flash - delta)
	_muzzle_flash = maxf(0.0, _muzzle_flash - delta)
	queue_redraw()
	if frost_remaining > 0.0:
		_rotor.pitch_scale = 0.76
		return
	_rotor.pitch_scale = 1.1 if state == "dive" else 1.0
	_timer -= delta
	match state:
		"approach":
			var distance := player.position.x - position.x
			_facing = signf(distance) if absf(distance) > 1.0 else _facing
			position.x = move_toward(position.x, player.position.x - _facing * 90.0, 155.0 * delta)
			position.y = move_toward(position.y, CRUISE_Y, 70.0 * delta)
			if absf(distance) < 108.0 and player.position.y > -15.0:
				state = "windup"
				_timer = 0.48
		"windup":
			position.y = move_toward(position.y, FIRE_Y, 90.0 * delta)
			if _timer <= 0.0:
				var shot := Shot.new()
				shot.shooter = self
				shot.player = player
				shot.position = position + _gun_tip()
				shot.report = Shot.Report.DRONE
				shot.direction = Vector2(_facing, 0.0)
				shot.damage = 12
				shot.speed = 410.0
				get_parent().add_child(shot)
				_muzzle_flash = 0.085
				state = "dive"
				_timer = 0.28
		"dive":
			position.x += _facing * 110.0 * delta
			if _timer <= 0.0:
				state = "recover"
				_timer = 0.85
		"recover":
			position.y = move_toward(position.y, CRUISE_Y, 60.0 * delta)
			if _timer <= 0.0:
				state = "approach"

func _gun_tip() -> Vector2:
	return Vector2(_facing * 12.0, 0.0)

func _draw() -> void:
	var tint := Color("#a0e8ff") if frost_remaining > 0.0 else (Color(1.4, 1.2, 0.9) if _flash > 0.0 else Color.WHITE)
	Art.draw_drone(self, tint, _age)
	var tip := _gun_tip()
	draw_line(Vector2(_facing * 5.0, 0), tip, Color("#263441"), 3)
	draw_rect(Rect2(tip - Vector2(1, 1), Vector2(2, 2)), Color("#84928b"))
	if _muzzle_flash > 0.0:
		Shot.muzzle_flash(self, tip, Vector2(_facing, 0), Color("#ffb66d"), _muzzle_flash / 0.085, 8.0)
	draw_rect(Rect2(-8, -10, 16, 2), Color("#392e37"))
	draw_rect(Rect2(-8, -10, 16.0 * _hp / 8.0, 2), Color("#f28a57"))
	if state == "windup" and frost_remaining <= 0.0:
		var start := tip + Vector2(0, FIRE_Y - position.y)
		for offset in range(12, 160, 12):
			draw_line(start + Vector2(_facing * offset, 0), start + Vector2(_facing * (offset + 6), 0), Color("#ffa85a"), 1.0)
		draw_arc(Vector2.ZERO, 16, 0, TAU, 20, Color("#ffe394"), 1.0)
