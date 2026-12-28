extends CharacterBody2D
class_name SteamTankBoss

# --- Tunables (Inspector) ---
@export var max_hp: int = 100
@export var windup_time: float = 0.85
@export var urgent_time: float = 0.38
@export var counter_time: float = 1.55
@export var opening_damage: int = 10
@export var reload_time: float = 0.5
@export var hit_reload_time: float = 1.0
@export var armored_damage: int = 1
@export var counter_damage: int = 7
@export var counter_damage_limit := 24
@export var armor_chip_limit := 3
@export var sweep_damage := 13
@export var blast_damage := 20
@export var relay_damage := 12
@export var mirror_return_damage := 18
@export var lynx_damage := 18
@export var projectile_scene: PackedScene
const DRONE := preload("res://scenes/enemies/ForestDrone.gd")
const BLAST_RADIUS := 43.0
const VISUAL_MUZZLE := Vector2(680, -2)
const VISUAL_HULL_OFFSET := Vector2(98, 22)
const VISUAL_RECOIL := 26.0

# --- Physics tunables ---
@export var gravity_scale: float = 1.0
@export var max_fall_speed: float = 1200.0

signal defeated
signal shell_returned

var _state: String = "idle"
var _remaining: float = 0.9
var _shot_origin: Vector2
var _shot_dir: Vector2
var _shot_target: Vector2
var _urgent: bool = false
var _armor_notice: float = 0.0
var _armor_notified := false
var _first_counter_hit := false
var _active_shell: TankShell
var _dodge_sound: AudioStreamPlayer
var _warning_sound: AudioStreamPlayer
var _sweep_sound: AudioStreamPlayer
var _player: PlayerBase
var _visual_clock := 0.0
var _recoil := 0.0
var _vent_open := 0.0
var _vent_layer: Node2D
var _phase := 1
var _pattern_index := 0
var _attack := "cannon"
var _counter_spent := 0
var _armor_spent := 0
var _attack_hit := false
var _active_evasion := false
var _sweep_tick := 0.0
var _support: Node2D
var _drone: StaticBody2D
var _support_health := 0
var _support_shield := false
var _support_evaded := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var muzzle: Marker2D = $Muzzle
@onready var sfx_fire: AudioStreamPlayer2D = $SfxFire
@onready var sfx_hurt: AudioStreamPlayer2D = $SfxHurt
@onready var sparks: CPUParticles2D = $HitSparks
@onready var puff:   CPUParticles2D = $PuffSmoke
@onready var smoke_l := $SmokeL
@onready var smoke_m := $SmokeM
@onready var smoke_h := $SmokeH
@onready var health: Health = $Health


# death scene
@export var death_slowmo_time: float = 0.45
@export var slowmo_scale: float = 0.25
@export var post_slowmo_pause: float = 0.6
@export var explosion_count: int = 6
@export var explosion_radius: float = 48.0
@export var loot_scene: PackedScene
@export var explosion_scene: PackedScene
@export var debris_scene: PackedScene
@export var death_sound: AudioStream
@export var death_shake_strength: float = 14.0
@export var camera_zoom_target: float = 2.65
@export var camera_zoom_time: float = 0.35


var _flash_tween: Tween
var _shake_tween: Tween
var _zoom_tween: Tween
var _base_zoom: float
var _death_sequence: Tween
var _hit_stop_timer: Timer
var _owns_timescale: bool = false


func _ready() -> void:
	add_to_group("lynx_target")
	_vent_layer = Node2D.new()
	_vent_layer.z_index = 1
	_vent_layer.draw.connect(_draw_engine_vent)
	add_child(_vent_layer)
	_hit_stop_timer = Timer.new()
	_hit_stop_timer.one_shot = true
	_hit_stop_timer.ignore_time_scale = true
	add_child(_hit_stop_timer)
	_hit_stop_timer.timeout.connect(_restore_timescale_safely)
	# --- unify HP with Health component ---
	if health:
		health.max_health = max_hp
		# connect signals once
		if not health.damaged.is_connected(_on_health_damaged):
			health.damaged.connect(_on_health_damaged)
		if not health.health_changed.is_connected(_on_health_changed):
			health.health_changed.connect(_on_health_changed)
		if not health.died.is_connected(_die):
			health.died.connect(_die)
		# init VFX state
		_on_health_changed(health.current, health.max_health)

	if sprite.material == null:
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/iron_tank.gdshader")
		sprite.material = mat

	sprite.play("idle")

	_player = get_tree().get_first_node_in_group("player") as PlayerBase
	_warning_sound = AudioStreamPlayer.new()
	_warning_sound.name = "WindupSound"
	_warning_sound.bus = &"Warnings"
	_warning_sound.volume_db = 0.0
	add_child(_warning_sound)
	_warning_sound.stream = preload("res://art/effects/ng_lock.wav")
	_sweep_sound = AudioStreamPlayer.new()
	_sweep_sound.stream = preload("res://art/effects/ng_enemy_heavy.wav")
	_sweep_sound.bus = &"Effects"
	_sweep_sound.volume_db = -3.0
	_sweep_sound.pitch_scale = 0.8
	add_child(_sweep_sound)
	_dodge_sound = AudioStreamPlayer.new()
	_dodge_sound.bus = &"Effects"
	_dodge_sound.volume_db = -2.0
	_dodge_sound.stream = preload("res://art/effects/ng_dodge.wav")
	add_child(_dodge_sound)


func _physics_process(delta: float) -> void:
	var g := ProjectSettings.get_setting("physics/2d/default_gravity") as float
	velocity.x = 0.0
	if not is_on_floor():
		velocity.y = minf(velocity.y + g * gravity_scale * delta, max_fall_speed)
	elif velocity.y > 0.0:
		velocity.y = 0.0
	move_and_slide()
	_visual_clock += delta
	_recoil = maxf(0.0, _recoil - delta)
	var vent_target := 1.0 if _state == "counter" and not impact_armored() else 0.0
	_vent_open = move_toward(_vent_open, vent_target, delta * 8.0)
	_remaining -= delta
	_armor_notice = maxf(0.0, _armor_notice - delta)
	if _state == "idle" or _state == "counter":
		if is_instance_valid(_player) and absf(_player.global_position.x - global_position.x) > 4.0:
			sprite.flip_h = _player.global_position.x < global_position.x
		if _remaining <= 0.0:
			if _state == "counter":
				_state = "idle"
				sprite.modulate = Color.WHITE
				_remaining = reload_time
			else:
				_begin_attack()
	elif _state == "windup":
		if _attack == "cannon":
			_check_urgent(_shot_origin, _remaining, TankShell.DEFAULT_SPEED)
		elif _remaining <= 0.28 and not _urgent:
			_urgent = true
			_warning_sound.pitch_scale = 0.65 if _attack == "explosive" else 1.5
			_warning_sound.play()
		if _remaining <= 0.0:
			_release_attack()
	elif _state == "flight" and is_instance_valid(_active_shell):
		_check_urgent(_active_shell.global_position, 0.0, _active_shell.speed)
	elif _state == "sweep":
		_update_sweep()
	elif _state == "drone":
		_update_drone()
	elif _state == "blast" and _remaining <= 0.0:
		_resolve_attack(_attack_hit, not _attack_hit)
	_update_visual()
	_vent_layer.queue_redraw()
	queue_redraw()

func _check_urgent(origin: Vector2, delay: float, speed: float) -> void:
	if _urgent or not is_instance_valid(_player):
		return
	var distance := (_player.body_shape.global_position - origin).dot(_shot_dir)
	var contact_time := delay + maxf(0.0, distance - 11.0) / speed
	if contact_time <= urgent_time:
		_urgent = true
		_warning_sound.pitch_scale = 1.5
		_warning_sound.play()

func _begin_attack() -> void:
	var next_phase := 3 if health.current <= max_hp * 0.35 else (2 if health.current <= max_hp * 0.70 else 1)
	if next_phase != _phase:
		_phase = next_phase
		_pattern_index = 0
	var pattern := ["cannon", "sweep"] if _phase == 1 else (["drone", "explosive"] if _phase == 2 else ["sweep", "explosive", "drone"])
	_attack = pattern[_pattern_index % pattern.size()]
	if _pattern_index > 0 or next_phase != 1:
		_armor_spent = 0
	_pattern_index += 1
	_begin_windup()


func _begin_windup() -> void:
	if not is_instance_valid(_player):
		return
	_state = "windup"
	_remaining = windup_time
	_urgent = false
	_armor_notified = false
	var target := _player.body_shape.global_position
	_shot_target = target
	var side := -1.0 if target.x < global_position.x else 1.0
	sprite.flip_h = side < 0.0
	var barrel_tip := to_global(Vector2(side * VISUAL_MUZZLE.x, VISUAL_MUZZLE.y))
	_shot_origin = barrel_tip if (target.x - barrel_tip.x) * side > 0.0 else muzzle.global_position + Vector2(side * 20, 0)
	_shot_dir = (target - _shot_origin).normalized()
	if _shot_dir.is_zero_approx() or signf(_shot_dir.x) != side:
		_shot_dir = Vector2(side, 0.0)
	if _attack != "cannon":
		_remaining = 1.0 if _phase < 3 else 0.85
		if _attack == "explosive":
			_shot_target.y = global_position.y + 18.0
	_warning_sound.stream = preload("res://art/effects/ng_enemy_lock.wav") if _attack == "sweep" else (preload("res://art/effects/ng_tank_hit.wav") if _attack == "explosive" else preload("res://art/effects/ng_lock.wav"))
	_warning_sound.pitch_scale = 0.78 if _attack == "explosive" else 1.0
	_warning_sound.play()


func _release_attack() -> void:
	_attack_hit = false
	_active_evasion = false
	match _attack:
		"cannon":
			_spawn_shell()
		"sweep":
			_state = "sweep"
			_remaining = 0.64
			_sweep_tick = 0.64
		"explosive":
			_state = "blast"
			_remaining = 0.32
			spawn_explosion_at(_shot_target)
			if not _player.is_evading() and _player.global_position.distance_to(_shot_target) <= BLAST_RADIUS:
				_attack_hit = _player.health.apply_damage(blast_damage)
		"drone":
			_start_drone()


func _sweep_tracks_player() -> bool:
	if _player.is_evading() or _player.crouching:
		return false
	return not _player.is_on_floor() or (Input.is_action_pressed("shoot") and not _player.mirror_active())


func _update_sweep() -> void:
	if _remaining <= _sweep_tick:
		_sweep_sound.play()
		_sweep_tick -= 0.13
	if _player.is_evading():
		_active_evasion = true
	elif not _attack_hit and absf(_player.global_position.x - global_position.x) < 350.0:
		if _sweep_tracks_player():
			_attack_hit = true
			_player.health.apply_damage(sweep_damage)
	if _remaining <= 0.0:
		_resolve_attack(_attack_hit, _active_evasion)


func _start_drone() -> void:
	_state = "drone"
	_remaining = 3.4
	_support_health = _player.health.current
	_support_shield = _player.health.shielded
	_support_evaded = false
	_support = Node2D.new()
	_support.name = "TankSupport"
	get_tree().current_scene.add_child(_support)
	var drone := DRONE.new()
	_drone = drone
	drone.player = _player
	var side := signf(global_position.x - _player.global_position.x)
	if side == 0.0:
		side = 1.0
	drone.position = Vector2(_player.global_position.x + side * 110.0, -5.0)
	_support.add_child(drone)


func _update_drone() -> void:
	if _player.tag_time > 0.0:
		_support_evaded = true
	var destroyed := not is_instance_valid(_drone)
	if destroyed or _remaining <= 0.0:
		var hit := _player.health.current < _support_health or (_support_shield and not _player.health.shielded)
		hit = hit or not (destroyed or _support_evaded)
		_clear_support()
		_resolve_attack(hit, false)


func _clear_support() -> void:
	if is_instance_valid(_support):
		_support.process_mode = Node.PROCESS_MODE_DISABLED
		_support.queue_free()
	_support = null
	_drone = null


func _cancel_attack() -> void:
	_clear_support()
	_warning_sound.stop()
	_sweep_sound.stop()
	if is_instance_valid(_active_shell):
		_active_shell.queue_free()
	_active_shell = null


func relay_strike(team_bonus := 0) -> void:
	if not health.damage_enabled or _state in ["dead", "stopped"]:
		return
	if is_instance_valid(_active_shell) and _active_shell.reflected:
		mirror_return()
		if not health.damage_enabled:
			return
	_cancel_attack()
	if _state != "counter":
		_open_counter(false)
	_damage_tank(relay_damage + team_bonus, true)

func mirror_blocked() -> void:
	if _state == "flight":
		_active_shell = null
		_state = "idle"
		_remaining = hit_reload_time
		queue_redraw()

func mirror_return() -> void:
	if _state != "flight" or not health.damage_enabled:
		return
	_cancel_attack()
	_open_counter(false)
	if _damage_tank(mirror_return_damage, true):
		shell_returned.emit()

func lynx_target_center() -> Vector2:
	return global_position

func lynx_target_radius() -> float:
	var shape := $CollisionShape2D.shape as RectangleShape2D
	return maxf(35.0, shape.size.x * 0.5 * global_scale.abs().x + 16.0)

func lynx_strike() -> bool:
	if not health.damage_enabled or impact_armored():
		return false
	return _damage_tank(lynx_damage, true)


func _update_visual() -> void:
	var side := -1.0 if sprite.flip_h else 1.0
	var recoil := _recoil / 0.2
	sprite.position = Vector2(side * VISUAL_HULL_OFFSET.x, VISUAL_HULL_OFFSET.y)
	var mat := sprite.material as ShaderMaterial
	if mat:
		var charge := 0.0
		if _state == "windup":
			charge = 0.5 + 0.5 * sin(_visual_clock * (32.0 if _urgent else 12.0))
		mat.set_shader_parameter("charge", charge)
		mat.set_shader_parameter("recoil", recoil)
		mat.set_shader_parameter("exposed", 1.0 if _state == "counter" and not impact_armored() else 0.0)


func _draw_exhaust(unit: float) -> void:
	if _state == "dead" or _state == "stopped":
		return
	var side := -1.0 if sprite.flip_h else 1.0
	# A faint exhaust trail from the rear engine deck.
	for i in 4:
		var age := fposmod(_visual_clock * 1.8 + float(i) / 4.0, 1.0)
		var pos := Vector2(-side * (40.0 + age * 10.0), -3.0 - age * 14.0)
		draw_circle(pos / unit, (2.0 + age * 2.0) / unit, Color(0.38, 0.42, 0.46, (1.0 - age) * 0.42))

func _draw() -> void:
	var unit := global_scale.abs().x

	_draw_exhaust(unit)
	if _attack != "cannon" and _state in ["windup", "sweep", "drone", "blast"]:
		_draw_support_cue(unit)
	elif _state == "windup" or _state == "flight":
		var side := -1.0 if sprite.flip_h else 1.0
		var barrel := Vector2(side * (VISUAL_MUZZLE.x - VISUAL_RECOIL * _recoil / 0.2), VISUAL_MUZZLE.y)
		# End the warning at the locked point. Once fired, only mark the
		# remaining distance ahead of the shell, never through the bridge.
		var target := to_local(_shot_target)
		# The longer barrel overhangs the physics origin. Keep the warning
		# at its tip until the shell clears it, including during recoil.
		var start := barrel if (target.x - barrel.x) * side > 0.0 else to_local(_shot_origin)
		if _state == "flight" and is_instance_valid(_active_shell):
			var shell_pos := to_local(_active_shell.global_position)
			if (target - shell_pos).dot(_shot_dir) <= 0.0:
				start = target
			elif (shell_pos.x - start.x) * side > 0.0:
				start = shell_pos
		var ray := start.direction_to(target) / unit
		var length := minf(900.0, start.distance_to(target) * unit)
		var color := Color("#ffe29b") if _urgent else Color("#f69e5f")
		if length > 0.0:
			draw_line(start, start + ray * length, Color(0.16, 0.07, 0.14, 0.8), 5.0 / unit)
		for segment in range(0, int(length), 10):
			draw_line(start + ray * float(segment), start + ray * minf(float(segment + 6), length),
				color, (2.0 if _urgent else 1.0) / unit)
		draw_arc(target, 7.0 / unit, 0, TAU, 16, color, 1.0 / unit)
		if _recoil > 0.10:
			var perpendicular := _shot_dir.orthogonal()
			var reach := 17.0 * (_recoil / 0.2)
			draw_colored_polygon(PackedVector2Array([barrel,
				barrel + (_shot_dir * 5.0 + perpendicular * 5.0) / unit,
				barrel + _shot_dir * reach / unit,
				barrel + (_shot_dir * 5.0 - perpendicular * 5.0) / unit]), Color("#ff9e5e"))
			draw_line(barrel, barrel + _shot_dir * (reach * 0.65 / unit), Color("#fff2bc"), 3.0 / unit)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / unit)
		if _urgent:
			draw_arc(target * unit, 10, 0, TAU, 24, color, 1)
		draw_rect(Rect2(-24, -40, 48, 3), Color("#20152b"))
		draw_rect(Rect2(-24, -40, 48.0 * clampf(1.0 - _remaining / windup_time, 0.0, 1.0), 3), color)
	elif _state == "counter":
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / unit)
		var exhausted := _counter_spent >= counter_damage_limit or health.current <= _phase_floor()
		if exhausted:
			_draw_armor()
		else:
			# Opening brackets pull apart as the armor heats up.
			var fraction := clampf(_remaining / counter_time, 0.0, 1.0)
			for side in [-1, 1]:
				var edge := Vector2(side * (5 + 9 * fraction), -45)
				draw_polyline(PackedVector2Array([edge + Vector2(-side * 3, -4), edge, edge + Vector2(-side * 3, 4)]), Color("#ffdf82"), 2)
			draw_rect(Rect2(-24, -38, 48, 3), Color("#20152b"))
			draw_rect(Rect2(-24 * fraction, -38, 48 * fraction, 3), Color("#ffdf82"))
	elif _state == "idle" and _armor_notice > 0.0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / unit)
		_draw_armor()


# A physical opening on the hull follows the counter's remaining damage
# budget. The gold brackets remain visible above it as a timing cue.
func _draw_engine_vent() -> void:
	if _state in ["dead", "stopped"] or not health.damage_enabled or _vent_open <= 0.0:
		return
	var unit := global_scale.abs().x
	var vent := Vector2(0, -9) / unit
	var glow := Color(1.0, 0.72, 0.30, 0.72 * _vent_open)
	_vent_layer.draw_rect(Rect2(vent + Vector2(-10, -3) / unit, Vector2(20, 6) / unit), Color("#222b32"))
	_vent_layer.draw_rect(Rect2(vent + Vector2(-7, -1) / unit, Vector2(14, 2) / unit), glow)
	for side: float in [-1.0, 1.0]:
		var x := side * (4.0 + 4.0 * _vent_open)
		_vent_layer.draw_line(vent + Vector2(x, -5) / unit, vent + Vector2(x, 3) / unit, Color("#b9ad86"), 2.0 / unit)


func _draw_armor() -> void:
	var plate := PackedVector2Array([Vector2(-6,-49), Vector2(6,-49), Vector2(5,-41), Vector2(0,-37), Vector2(-5,-41), Vector2(-6,-49)])
	draw_colored_polygon(plate, Color("#223049"))
	draw_polyline(plate, Color("#a5b8d3"), 1.5)


func _draw_support_cue(unit: float) -> void:
	var color := Color("#ffe29b") if _urgent else Color("#f69e5f")
	match _attack:
		"sweep":
			var y := to_local(Vector2(0, 12.0)).y
			draw_rect(Rect2(-350.0 / unit, y - 65.0 / unit, 700.0 / unit, 65.0 / unit), Color(1, 0.34, 0.14, 0.12))
			for x in range(-340, 340, 20):
				draw_line(Vector2(x / unit, y), Vector2((x + 12) / unit, y), color, 2.0 / unit)
			# The sight catches a raised weapon or an airborne hero.
			if _sweep_tracks_player():
				var sight := to_local(_player.global_position + Vector2(_player.gfx.scale.x * 10, -23))
				draw_arc(sight, (9 + 2 * sin(_visual_clock * 18)) / unit, 0, TAU, 20, Color("#ff634b"), 1.5 / unit)
				for dx in [-1, 1]:
					draw_line(sight + Vector2(5 * dx, 0) / unit, sight + Vector2(14 * dx, 0) / unit, Color("#ff634b"), 2 / unit)
			if _state == "sweep":
				for index in 6:
					var x := fposmod(_visual_clock * 450.0 + index * 122.0, 700.0) - 350.0
					var tail := Vector2(x / unit, y)
					var head := tail + Vector2(25.0 / unit, 0)
					var width := Vector2(0, 1.6 / unit)
					draw_colored_polygon(PackedVector2Array([tail, head - Vector2(6.0 / unit, 0) - width,
						head, head - Vector2(6.0 / unit, 0) + width]), Color("#f79b60"))
					draw_line(head - Vector2(12.0 / unit, 0), head, Color("#fff1af"), 1.0 / unit)
		"explosive":
			var center := to_local(_shot_target)
			draw_arc(center, BLAST_RADIUS / unit, 0, TAU, 40, color, 2.0 / unit)
			draw_circle(center, BLAST_RADIUS / unit, Color(1, 0.29, 0.15, 0.15))
			if _state == "windup":
				draw_arc(center, maxf(1, BLAST_RADIUS * _remaining) / unit, 0, TAU, 32, color, 1 / unit)
		"drone":
			if _state == "windup":
				var point := Vector2(0, -46 + 2 * sin(_visual_clock * 8)) / unit
				draw_rect(Rect2(point - Vector2(6, 3) / unit, Vector2(12, 6) / unit), Color("#182138"))
				draw_circle(point, 2 / unit, color)
				for side in [-1, 1]:
					var rotor := point + Vector2(8 * side, -3) / unit
					var span := Vector2(5, 0) * cos(_visual_clock * 22) / unit
					draw_line(rotor - span, rotor + span, color, 2 / unit)

func _spawn_shell() -> void:
	if not projectile_scene:
		_state = "idle"
		_remaining = reload_time
		return
	_state = "flight"
	_recoil = 0.2
	var shell := projectile_scene.instantiate() as TankShell
	_active_shell = shell
	shell.shooter = self
	shell.global_position = _shot_origin
	shell.rotation = _shot_dir.angle()
	shell.resolved.connect(_on_shell_resolved)
	get_tree().current_scene.add_child(shell)
	if sfx_fire.stream:
		sfx_fire.play()


func _on_shell_resolved(hit_player: bool) -> void:
	if _state == "flight":
		_resolve_attack(hit_player, not hit_player)


func _resolve_attack(hit_player: bool, active_dodge: bool) -> void:
	if _state in ["dead", "stopped"]:
		return
	if hit_player:
		_state = "idle"
		_remaining = hit_reload_time
	else:
		_open_counter(active_dodge)
	queue_redraw()


func _open_counter(active_dodge: bool) -> void:
	_state = "counter"
	_remaining = counter_time
	_counter_spent = 0
	_first_counter_hit = true
	sprite.modulate = Color("#ffd275")
	_dodge_sound.play()
	if active_dodge:
		_player.celebrate_dodge(true)


func impact_armored() -> bool:
	return (_state != "counter" or _counter_spent >= counter_damage_limit or health.current <= _phase_floor()) and health.damage_enabled

func apply_damage(amount: int) -> bool:
	if not health or amount <= 0:
		return false
	return _damage_tank((opening_damage if _first_counter_hit else counter_damage) if _state == "counter" else mini(amount, armored_damage), _state == "counter")


func _phase_floor() -> int:
	return roundi(max_hp * (0.70 if _phase == 1 else (0.35 if _phase == 2 else 0.0)))


func _damage_tank(amount: int, exposed: bool) -> bool:
	var budget := counter_damage_limit - _counter_spent if exposed else armor_chip_limit - _armor_spent
	var damage := mini(amount, mini(budget, health.current - _phase_floor() - (0 if exposed else 1)))
	if damage <= 0:
		return false
	if exposed:
		_counter_spent += damage
	else:
		_armor_spent += damage
	var applied := health.apply_damage(damage)
	if _state == "counter" and impact_armored():
		sprite.modulate = Color.WHITE
		_player.clear_tag()
	return applied

# --- Effects driven by Health signals ---
func _on_health_damaged(_amount: int) -> void:
	_flash_hit()
	_emit_hit_fx(global_position + Vector2(0, -8))
	if _state == "counter":
		if _first_counter_hit:
			_first_counter_hit = false
			_hit_stop(0.075, 0.4)
			_shake_camera(2.0)
	elif not _armor_notified:
		_armor_notified = true
		_armor_notice = 0.45
	sfx_hurt.stream = preload("res://art/effects/ng_tank_hit.wav") if _state == "counter" else preload("res://art/effects/ng_armor.wav")
	sfx_hurt.play()

func _on_health_changed(current: int, maxv: int) -> void:
	var r := (float(current) / float(maxv)) if (maxv > 0) else 0.0
	_update_damage_vfx_ratio(r)

func _update_damage_vfx_ratio(ratio: float) -> void:
	smoke_l.emitting = (ratio <= 0.75)
	smoke_m.emitting = (ratio <= 0.50)
	smoke_h.emitting = (ratio <= 0.25)

func _flash_hit() -> void:
	var m := sprite.material as ShaderMaterial
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	_flash_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	m.set_shader_parameter("flash_color", Color(1,1,1,1))
	m.set_shader_parameter("flash", 1.0)
	_flash_tween.tween_property(m, "shader_parameter/flash", 0.0, 0.12)

func _emit_hit_fx(at: Vector2) -> void:
	sparks.global_position = at
	puff.global_position   = at
	sparks.restart()
	puff.restart()

func _hit_stop(duration: float = 0.06, _scale: float = 0.1) -> void:
	_owns_timescale = true
	Engine.time_scale = 1.0 - clamp(_scale, 0.0, 0.9)
	_hit_stop_timer.start(duration)

func _shake_camera(intensity := 0.4, time := 0.12) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null: return
	if _shake_tween:
		_shake_tween.kill()
	_shake_tween = create_tween()
	for i in 4:
		_shake_tween.tween_property(cam, "offset", Vector2(randf_range(-intensity,intensity), randf_range(-intensity,intensity)), time/4.0)
	_shake_tween.tween_property(cam, "offset", Vector2.ZERO, 0.05)

func stop_combat() -> void:
	if _state == "dead":
		return
	_state = "stopped"
	_vent_layer.queue_redraw()
	_cancel_attack()
	_warning_sound.stop()
	_sweep_sound.stop()
	_dodge_sound.stop()
	sprite.modulate = Color.WHITE
	queue_redraw()
	_hit_stop_timer.stop()
	_restore_timescale_safely()
	velocity = Vector2.ZERO
	health.damage_enabled = false
	set_physics_process(false)
	sprite.play("idle")
	sfx_fire.stop()
	sfx_hurt.stop()

func _die() -> void:
	if _state == "dead":
		return
	# stop combat/ai
	_state = "dead"
	_vent_layer.queue_redraw()
	_cancel_attack()
	_warning_sound.stop()
	_sweep_sound.stop()
	_dodge_sound.stop()
	sprite.modulate = Color.WHITE
	queue_redraw()
	_hit_stop_timer.stop()
	_restore_timescale_safely()
	health.damage_enabled = false
	set_physics_process(false)

	# safety: stop collisions if present
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	if has_node("HurtBox"):
		$HurtBox.set_deferred("monitoring", false)

	# play SFX
	if death_sound:
		var ap := AudioStreamPlayer2D.new()
		add_child(ap)
		ap.stream = death_sound
		ap.bus = &"Effects"
		ap.autoplay = false
		ap.play()

	# optional death anim if you have it in SpriteFrames
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("death"):
		sprite.play("death")
	else:
		sprite.play("idle")

	# kick off the orchestrated sequence (async)
	_do_death_sequence()

var _is_dying: bool = false

func _play_camera_shake(strength: float = death_shake_strength) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null: return
	if _shake_tween:
		_shake_tween.kill()
	_shake_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for i in 4:
		_shake_tween.tween_property(cam, "offset",
			Vector2(randf_range(-strength, strength), randf_range(-strength, strength)),
			0.05)
	_shake_tween.tween_property(cam, "offset", Vector2.ZERO, 0.08)

func _zoom_camera(target_zoom: float, time_sec: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null: return
	if _zoom_tween:
		_zoom_tween.kill()
	_zoom_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(cam, "zoom", Vector2(target_zoom, target_zoom), time_sec)


func spawn_explosion_at(pos: Vector2, scale_override: float = 1.0) -> void:
	if explosion_scene == null:
		return
	var ex := explosion_scene.instantiate()
	get_tree().current_scene.add_child(ex)
	ex.global_position = pos

	# Prefer custom helper if present; otherwise set Node2D.scale directly
	if ex.has_method("apply_scale_multiplier"):
		ex.call("apply_scale_multiplier", scale_override)
	elif "scale" in ex and ex.scale is Vector2:
		ex.scale = ex.scale * Vector2.ONE * scale_override

	# optional: play SFX here if your explosion scene doesn't handle it

func spawn_explosions(count: int) -> void:
	for i in count:
		var off := Vector2(
			randf_range(-explosion_radius, explosion_radius),
			randf_range(-explosion_radius * 0.6, explosion_radius * 0.6)
		)
		spawn_explosion_at(global_position + off)

func spawn_debris(count: int, scattered: bool = false) -> void:
	if debris_scene == null: return
	for i in count:
		var d := debris_scene.instantiate()
		get_tree().current_scene.add_child(d)
		var lx := randf_range(-explosion_radius, explosion_radius)
		var ly := randf_range(-explosion_radius * 0.5, explosion_radius * 0.5)
		if scattered:
			lx *= 1.6
			ly *= 1.2
		d.global_position = global_position + Vector2(lx, ly)
		if d is RigidBody2D:
			var impulse := Vector2(randf_range(-180, 180), randf_range(-220, -80))
			d.apply_central_impulse(impulse)

func _stop_emitters() -> void:
	# reuse your existing smoke emitters for drama
	if smoke_h: smoke_h.emitting = false
	if smoke_m: smoke_m.emitting = false
	if smoke_l: smoke_l.emitting = false

func _start_emitters() -> void:
	if smoke_h: smoke_h.emitting = true
	if smoke_m: smoke_m.emitting = true
	if smoke_l: smoke_l.emitting = true

func _drop_loot() -> void:
	if loot_scene == null: return
	var loot := loot_scene.instantiate()
	get_tree().current_scene.add_child(loot)
	loot.global_position = global_position + Vector2(0, -12)

func _award_victory() -> void:
	# call your GameManager if you have one
	if Engine.has_singleton("GameManager"):
		var gm = Engine.get_singleton("GameManager")
		if gm.has_method("on_boss_defeated"):
			gm.call("on_boss_defeated", name)

func _restore_timescale_safely() -> void:
	if _owns_timescale:
		Engine.time_scale = 1.0
		_owns_timescale = false

func _exit_tree() -> void:
	_restore_timescale_safely()
	for tween in [_flash_tween, _shake_tween, _zoom_tween, _death_sequence]:
		if tween:
			tween.kill()

func _play_final_boom() -> void:
	spawn_explosion_at(global_position, 1.6)
	_play_camera_shake(death_shake_strength * 1.4)

func _do_death_sequence() -> void:
	if _is_dying: return
	_is_dying = true
	var camera := get_viewport().get_camera_2d()
	if camera:
		_base_zoom = camera.zoom.x

	_start_emitters()
	spawn_explosions(maxi(1, explosion_count / 2))

	# The tween belongs to this boss and is cancelled when the scene exits.
	_death_sequence = create_tween().set_ignore_time_scale(true)
	_death_sequence.tween_interval(0.4)
	_death_sequence.tween_callback(_begin_death_barrage)
	_death_sequence.tween_interval(death_slowmo_time)
	_death_sequence.tween_callback(_restore_timescale_safely)
	_death_sequence.tween_interval(post_slowmo_pause)
	_death_sequence.tween_callback(_zoom_camera.bind(camera_zoom_target, camera_zoom_time))
	_death_sequence.tween_interval(camera_zoom_time + 0.05)
	_death_sequence.tween_callback(_finish_death_barrage)
	_death_sequence.tween_interval(0.8)
	_death_sequence.tween_callback(_complete_defeat)

func _begin_death_barrage() -> void:
	# main barrage + shake + debris
	spawn_explosions(explosion_count)
	_play_camera_shake()
	spawn_debris(4)

	# slow-mo beat
	_owns_timescale = true
	Engine.time_scale = clamp(slowmo_scale, 0.05, 1.0)

func _finish_death_barrage() -> void:
	_zoom_camera(_base_zoom, camera_zoom_time)

	# final pop
	_play_final_boom()

	# loot + score
	_drop_loot()
	_award_victory()

	# fade out smoke then finish
	_stop_emitters()

func _complete_defeat() -> void:
	defeated.emit()
	queue_free()
