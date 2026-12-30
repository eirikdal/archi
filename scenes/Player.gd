extends CharacterBody2D
class_name PlayerBase

signal hero_changed(hero: String)
signal air_jump_changed
signal crossfire(partner_call: bool)

var _brace := 0.0
const FINISH_BRACE := 0.26
const TEAM_CONTACT := 0.17
const ASSIST_COOLDOWN := 3.0
const TEAMWORK_TECHNIQUE := 20
var assist_cooldown := 0.0
const TEAMWORK_MAX := 100
const TEAMWORK_DODGE := 10
const TEAMWORK_REFLECTION := 15
const TEAMWORK_CROSSFIRE := 20
const TEAMWORK_ARMOR := 10
var teamwork := 0
var _reflection_rewarded := false
const TAG_WINDOW := 1.35
var tag_time := 0.0
const SWAP_DURATION := 0.38
const CROSSFIRE_DURATION := 0.92
var _swap_time := 0.0
var _swap_duration := SWAP_DURATION
var _swap_pose: Texture2D
var _swap_facing := 1.0
var _finishing := false

## -- Tweakables -------------------------------------------------------------
@export var move_speed: float = 140.0
@export var jump_impulse: float = -360.0
@export var gravity: float = 1300.0
@export_range(0.1, 1.0) var short_jump_factor: float = 0.72
@export var slide_speed: float = 420.0
@export var slide_time: float = 0.30
@export var rys_fire_rate: float = 4.0
var hero_id: String = "Sova"
var sova_gear := "standard"
var rys_gear := "standard"
const SIGNATURE_COOLDOWN := 6.0
const DASH_DURATION := 0.21
const DASH_SPEED := 490.0
const BRAKE_DASH_DURATION := 0.30
const BRAKE_DASH_SPEED := 300.0
const BRAKE_SHOCKWAVE_REACH := 28.0
const FOCUS_RANGE := 205.0
const FOCUS_TIME := 0.28
const FOCUS_END := 0.85
const GLIDE_SPEED := 52.0
const TRACE_DURATION := 0.15
var _sight: Node2D
var _sighted: Node2D
var _focusing := false
# Hold and release must come from the same control. An Input state reset is not a release.
var _technique_source: InputEvent
var _technique_started := false
var _technique_released := false
var _aim_device := InputControls.ALL_DEVICES
var _aim_requires_connection := false
var _focus_time := 0.0
var _glide := 0.0
var _trace_left := 0.0
var _trace_from := Vector2.ZERO
var _trace_to := Vector2.ZERO
const CLAW_DURATION := 0.13
const CLAW_SWEEP := 0.21
const CLAW_RECOVERY := 0.36
const CLAW_REACH := 34.0
const CLAW_DAMAGE := 8
const POUNCE_DURATION := 0.20
const POUNCE_SPEED := Vector2(310, 245)
const POUNCE_REBOUND := -250.0
var _claw_left := 0.0
var _claw_sweep := 0.0
var _claw_cooldown := 0.0
var _claw_facing := 1.0
var _pouncing := false
var _pounce_used := false
const MIRROR_DURATION := 1.2
const PERFECT_WINDOW := 0.25
const MIRROR_REACH := 15.5
const GUARD_REGION := Rect2(199, 474, 268, 522)
const MIRROR_SPEED_FACTOR := 0.38
const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
const DODGE_SOUND := preload("res://art/effects/ng_dodge.wav")
var signature_cooldown := 0.0
var _dash_remaining := 0.0
var _dash_direction := 1.0
var _dash_hits: Dictionary = {}
var _dash_tagged := false
var _dash_struck := false
var _dash_landing := Vector2.ZERO
var _mirror_remaining := 0.0
var _mirror_catches := 0
var _guard: Node2D
var _guard_frames: SpriteFrames
var _guard_flash := 0.0
var _mirror_tagged := false
var _impact_pause: Timer
var _owns_impact_pause := false
var _claw_clock := 0.0
var _camera_kick: Tween

## -- Internals --------------------------------------------------------------
var _is_sliding: bool = false
var crouching := false
var _drop_floor: StaticBody2D
var _drop_start_y := 0.0
var _slide_remaining: float = 0.0
var _combat_enabled: bool = true
var _slide_boss: PhysicsBody2D
var _flash_time := 0.0
var _jump_buffer := 0.0
var _slide_buffer := 0.0
var _hurt_time := 0.0
var _dodge_time := 0.0
var _slide_start_side := 0.0
var _air_jump_used := false
var _air_jump_effect := 0.0
var _shield_break_time := 0.0
var _sova_frames: SpriteFrames
var _rys_frames: SpriteFrames
var _sova_fire_rate: float
const JUMP_SOUND := preload("res://art/effects/ng_jump.wav")
const AIR_JUMP_SOUND := preload("res://art/effects/ng_airjump.wav")
const SLIDE_SOUND := preload("res://art/effects/ng_slide.wav")
const HURT_SOUND := preload("res://art/effects/ng_hurt.wav")
const PICKUP_SOUND := preload("res://art/effects/ng_pickup.wav")
const FUSION_SOUND := preload("res://art/effects/ng_fusion_pickup.wav")
const SHIELD_BREAK_SOUND := preload("res://art/effects/ng_shield_break.wav")
const INPUT_BUFFER := 0.12
var _coyote: float = 0.0                  # jump forgiveness
const RUN_THRESHOLD := 5.0                 # min speed to count as "moving"

# The rifles are painted into each pose. Coordinates mark the muzzle opening
# in source-atlas pixels, so the effect follows the gait, slide and jump poses.
const SOVA_MUZZLES := [
	Vector2(309, 112), Vector2(609, 112), Vector2(889, 193), Vector2(1196, 193),
	Vector2(318, 412), Vector2(625, 412), Vector2(925, 411), Vector2(1227, 408),
	Vector2(318, 716), Vector2(622, 717), Vector2(920, 716), Vector2(1231, 715),
	Vector2(318, 1007), Vector2(622, 1006), Vector2(926, 1024), Vector2(1231, 1041),
]
const RYS_MUZZLES := [
	Vector2(289, 112), Vector2(599, 113), Vector2(868, 196), Vector2(1174, 196),
	Vector2(295, 413), Vector2(606, 415), Vector2(904, 412), Vector2(1209, 413),
	Vector2(294, 723), Vector2(604, 721), Vector2(893, 720), Vector2(1209, 720),
	Vector2(290, 1017), Vector2(594, 1019), Vector2(886, 1030), Vector2(1207, 1041),
]

@onready var gfx: Node2D = $GFX
@onready var anim: AnimatedSprite2D = $GFX/AnimatedSprite2D
@onready var _weapon: Weapon = $GFX/WeaponHolder/Weapon
@onready var health: Health = $Health
@onready var dust: CPUParticles2D = $Dust
@onready var body_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	InputControls.current.input_interrupted.connect(_interrupt_input)
	if owner == get_tree().current_scene:
		gfx.scale.x = 1.0
		_play("breathe_idle")
	if _weapon:
		_weapon.set_shooter(self)
		_weapon.fired.connect(_on_shot)
		_sova_fire_rate = _weapon.fire_rate
	_sova_frames = anim.sprite_frames
	_guard_frames = _make_guard_frames()
	_rys_frames = make_rys_frames(_sova_frames)
	anim.frame_changed.connect(_sync_weapon_visual)
	_sync_weapon_visual()
	health.damaged.connect(_on_hurt)
	health.shield_changed.connect(_on_shield_changed)
	_sight = Node2D.new()
	add_child(_sight)
	_sight.z_index = 4
	_sight.draw.connect(_draw_sight)
	_guard = Node2D.new()
	gfx.add_child(_guard)
	_guard.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_guard.draw.connect(_draw_guard)
	_guard.hide()
	_impact_pause = Timer.new()
	_impact_pause.one_shot = true
	_impact_pause.ignore_time_scale = true
	add_child(_impact_pause)
	_impact_pause.timeout.connect(_restore_impact_pause)

func _make_guard_frames() -> SpriteFrames:
	# Stow the protruding rifle while preserving the hand, feet and frame origins.
	var frames := _sova_frames.duplicate() as SpriteFrames
	for clip in frames.get_animation_names():
		for index in frames.get_frame_count(clip):
			var pose := frames.get_frame_texture(clip, index).duplicate() as AtlasTexture
			var cut := maxf(0, pose.region.size.x + pose.margin.position.x - pose.get_width() * 0.5 - 76)
			pose.region.size.x -= cut
			pose.margin.size.x += cut
			frames.set_frame(clip, index, pose, frames.get_frame_duration(clip, index))
	return frames

func _set_guard_pose(active: bool) -> void:
	_guard.visible = active
	_weapon.visible = not active
	if hero_id != "Sova":
		return
	var frames := _guard_frames if active else _sova_frames
	if anim.sprite_frames != frames:
		var clip := anim.animation
		var frame := anim.frame
		var progress := anim.frame_progress
		anim.sprite_frames = frames
		anim.play(clip)
		anim.set_frame_and_progress(frame, progress)

static func make_rys_frames(sova: SpriteFrames) -> SpriteFrames:
	var sheet := preload("res://art/night/rys.png")
	var crouch_sheet := preload("res://art/night/rys_crouch.png")
	var frames := sova.duplicate() as SpriteFrames
	for clip in frames.get_animation_names():
		for index in frames.get_frame_count(clip):
			var source := frames.get_frame_texture(clip, index) as AtlasTexture
			var pose := source.duplicate() as AtlasTexture
			pose.atlas = crouch_sheet if clip == &"crouching" else sheet
			frames.set_frame(clip, index, pose, frames.get_frame_duration(clip, index))
	return frames

func switch_hero(hero: String) -> void:
	if not _combat_enabled or hero == hero_id or hero not in ["Sova", "Rys"]:
		return
	_brace = 0
	_cancel_focus()
	_technique_started = false
	_mirror_remaining = 0.0
	_claw_left = 0.0
	_claw_sweep = 0.0
	var clip := anim.animation
	var frame := anim.frame
	var progress := anim.frame_progress
	var tagging := tag_time > 0.0
	if tagging:
		if can_brake_tag():
			# Plant Sova here for Crossfire instead of firing the brake shockwave.
			_brake_dash(false)
		tag_time = 0.0
	_swap_pose = anim.sprite_frames.get_frame_texture(clip, frame)
	_finishing = false
	_swap_facing = gfx.scale.x
	_swap_duration = CROSSFIRE_DURATION if tagging else SWAP_DURATION
	_swap_time = _swap_duration
	queue_redraw()
	hero_id = hero
	anim.sprite_frames = _rys_frames if hero == "Rys" else _sova_frames
	_play(clip)
	anim.set_frame_and_progress(frame, progress)
	_weapon.slug = hero == "Rys"
	_weapon.queue_redraw()
	_weapon.fire_rate = rys_fire_rate if hero == "Rys" else _sova_fire_rate
	hero_changed.emit(hero_id)
	if tagging:
		_brace = 0.14
		_play_feedback(FUSION_SOUND)
		crossfire.emit(false)

func partner_frames() -> SpriteFrames:
	return _rys_frames if hero_id == "Sova" else _sova_frames

func begin_assist() -> void:
	_brace = 0.12
	assist_cooldown = ASSIST_COOLDOWN
	_play_feedback(FUSION_SOUND)
	earn_teamwork(TEAMWORK_CROSSFIRE)

func air_jump_available() -> bool:
	return not _air_jump_used

func _input(event: InputEvent) -> void:
	if not InputControls.current.focused or not _combat_enabled:
		return
	if event.is_action("technique"):
		_read_technique(event)
	elif event.is_action_pressed("hero1"):
		switch_hero("Sova")
	elif event.is_action_pressed("hero2"):
		switch_hero("Rys")
	elif event.is_action_pressed("switch_partner"):
		switch_hero("Rys" if hero_id == "Sova" else "Sova")

func _read_technique(event: InputEvent) -> void:
	if _technique_source:
		if event.device == _technique_source.device and event.get_class() == _technique_source.get_class():
			if event.is_canceled():
				_interrupt_input(InputControls.ALL_DEVICES)
			elif event.is_action_released("technique") and _is_technique_source(event):
				_technique_source = null
				_technique_released = true
	elif not _technique_released and event.is_action_pressed("technique") and InputControls.current.can_start_technique(event):
		_technique_source = event
		_technique_started = true
		_technique_released = false


func _is_technique_source(event: InputEvent) -> bool:
	if event is InputEventKey and _technique_source is InputEventKey:
		return event.physical_keycode == _technique_source.physical_keycode
	return true


func _interrupt_input(device: int) -> void:
	if device == InputControls.ALL_DEVICES:
		_jump_buffer = 0.0
		_slide_buffer = 0.0
	elif device != _aim_device and (_technique_source == null
			or not _technique_source is InputEventJoypadMotion or device != _technique_source.device):
		return
	_technique_source = null
	_technique_started = false
	_cancel_focus()


func _on_hurt(_amount: int) -> void:
	clear_tag()
	_hurt_time = 0.24
	if _amount >= 19:
		_kick_camera()

	_play_feedback(HURT_SOUND)

func _on_shield_changed() -> void:
	if not health.shielded:
		_shield_break_time = 0.38
		_play_feedback(SHIELD_BREAK_SOUND)
	else:
		play_pickup()
	queue_redraw()

func signature_ready() -> bool:
	return _combat_enabled and signature_cooldown <= 0.0

func mirror_duration() -> float:
	match sova_gear:
		"wide": return 0.9
		"tuned": return 0.85
	return MIRROR_DURATION

func perfect_window() -> float:
	return 0.4 if sova_gear == "tuned" else PERFECT_WINDOW

func can_fold_mirror() -> bool:
	return mirror_active() and sova_gear == "tuned" and _mirror_tagged and tag_time > 0.0

func can_brake_tag() -> bool:
	return can_brake_dash() and _dash_tagged and tag_time > 0.0

func can_brake_dash() -> bool:
	return _combat_enabled and hero_id == "Rys" and rys_gear == "brakes" and _dash_remaining > 0.0

func is_evading() -> bool:
	return _is_sliding or _dash_remaining > 0.0

func try_signature() -> bool:
	if can_brake_dash():
		_brake_dash(true)
		return true
	if not signature_ready() or _is_sliding:
		return false
	signature_cooldown = SIGNATURE_COOLDOWN
	if hero_id == "Sova":
		_mirror_remaining = mirror_duration()
		_mirror_catches = 0
		_mirror_tagged = false
		_reflection_rewarded = false
		_weapon.set_trigger(false)
		_weapon.stop_sound()
		_play_feedback(SHIELD_BREAK_SOUND)
	else:
		var input_direction := Input.get_axis("move_left", "move_right")
		_dash_direction = signf(input_direction) if input_direction != 0.0 else signf(gfx.scale.x)
		gfx.scale.x = _dash_direction
		_dash_remaining = BRAKE_DASH_DURATION if rys_gear == "brakes" else DASH_DURATION
		var speed := BRAKE_DASH_SPEED if rys_gear == "brakes" else DASH_SPEED
		_dash_hits.clear()
		_dash_tagged = false
		_dash_struck = false
		_dash_landing = global_position + Vector2(_dash_direction * speed * _dash_remaining, 0)
		var probe := KinematicCollision2D.new()
		if test_move(global_transform, _dash_landing - global_position, probe):
			_dash_landing = global_position + probe.get_travel()
		_claw_clock = 0.0
		# Refresh braking protection per step, so stopping cannot leave the full dash's immunity.
		health.set_invulnerable(2.0 / Engine.physics_ticks_per_second if rys_gear == "brakes" else DASH_DURATION)
		_play_movement(SLIDE_SOUND)
		velocity.x = _dash_direction * speed
	return true

func _brake_dash(blast: bool) -> void:
	_dash_remaining = 0.0
	velocity.x = 0.0
	if not blast:
		Feedback.burst(self, global_position, Vector2(_dash_direction, 0), "claw")
		return
	var center := body_shape.global_position
	Feedback.burst(self, center, Vector2(_dash_direction, 0), "brake")
	_play_feedback(HURT_SOUND)
	_strike_along(center, center, BRAKE_SHOCKWAVE_REACH)

func mirror_active() -> bool:
	return _combat_enabled and hero_id == "Sova" and _mirror_remaining > 0.0

# Check the swept path against the plate, leaving overhead shots alone.
func mirror_intercept(start: Vector2, end: Vector2) -> int:
	if not mirror_active():
		return 0
	var facing := signf(gfx.scale.x)
	var center := body_shape.global_position
	var from_front := (start.x - center.x) * facing
	var to_front := (end.x - center.x) * facing
	if from_front < 0.0 or to_front > MIRROR_REACH or to_front >= from_front:
		return 0
	var fraction := clampf((from_front - MIRROR_REACH) / (from_front - to_front), 0.0, 1.0)
	return mirror_catch(start.lerp(end, fraction), end - start)

func mirror_catch(at: Vector2, incoming: Vector2) -> int:
	if not mirror_active():
		return 0
	var facing := signf(gfx.scale.x)
	var offset := at - body_shape.global_position
	if offset.x * facing < 0.0 or offset.x * facing > MIRROR_REACH + 0.01 or incoming.x * facing >= 0.0:
		return 0
	var upper := -36.0 if sova_gear == "wide" else -24.0
	var lower := 14.0 if sova_gear == "wide" else 5.0
	if offset.y < upper or offset.y > lower:
		return 0
	_mirror_catches += 1
	_guard_flash = 0.12
	Feedback.burst(self, at, Vector2(facing, 0), "feather")
	var sound := $CombatFeedback as AudioStreamPlayer2D
	sound.stream = FUSION_SOUND
	sound.pitch_scale = 0.85 + minf(1.0, float(_mirror_catches) * 0.15)
	sound.play()
	if _mirror_catches == 1:
		_kick_camera()
		_pause_impact(0.055)
	var perfect := mirror_duration() - _mirror_remaining <= perfect_window()
	if perfect and not _mirror_tagged:
		_mirror_tagged = true
		celebrate_dodge()
	return 2 if perfect else 1

func _pause_impact(duration: float) -> void:
	if Engine.time_scale == 1.0:
		_owns_impact_pause = true
		Engine.time_scale = 0.5
		_impact_pause.start(duration)

func _restore_impact_pause() -> void:
	if _owns_impact_pause:
		if is_equal_approx(Engine.time_scale, 0.5):
			Engine.time_scale = 1.0
		_owns_impact_pause = false

func _exit_tree() -> void:
	_restore_impact_pause()

func _find_weak_point() -> Node2D:
	var origin := global_position + Vector2(0, -15)
	var best: Node2D
	var reach := FOCUS_RANGE
	for enemy: Node2D in get_tree().get_nodes_in_group("claw_target"):
		if enemy.is_queued_for_deletion() or enemy.collision_layer == 0 or not enemy.weak_point_open():
			continue
		var point: Vector2 = enemy.weak_point()
		var gap := point - origin
		if gap.x * gfx.scale.x <= 0 or absf(gap.y) > 90 or gap.length() > reach:
			continue
		# A carrier in front can screen the patrol behind it.
		var ray := PhysicsRayQueryParameters2D.create(origin, point, 3 | 32, [get_rid()])
		if get_world_2d().direct_space_state.intersect_ray(ray).get("collider") == enemy:
			best = enemy
			reach = gap.length()
	return best

func _cancel_focus() -> void:
	_focusing = false
	_technique_released = false
	_aim_device = InputControls.ALL_DEVICES
	_aim_requires_connection = false
	_sighted = null
	_focus_time = 0.0
	_glide = 0.0
	_sight.queue_redraw()

func _focus(delta: float) -> void:
	_trace_left = maxf(0.0, _trace_left - delta)
	_sight.queue_redraw()
	# A fresh aim input commits to dropping the guard. Normal aim timing still applies.
	if _technique_started and _technique_source and can_fold_mirror():
		_mirror_remaining = 0.0
	if hero_id != "Sova" or mirror_active() or is_evading() or not _combat_enabled:
		_cancel_focus()
		return
	if _technique_started and _technique_source:
		_focusing = true
		if _technique_source is InputEventJoypadMotion:
			_aim_device = _technique_source.device
			_aim_requires_connection = _aim_device in Input.get_connected_joypads()
	if not _focusing:
		_technique_released = false
		return
	if _aim_requires_connection and not _aim_device in Input.get_connected_joypads():
		_interrupt_input(_aim_device)
		return
	var target := _find_weak_point()
	if not is_instance_valid(_sighted) or target != _sighted:
		_focus_time = 0.0
		_sighted = target
	if not _technique_released:
		if target and _weapon.precision_ready():
			_focus_time += delta
		if not is_on_floor() and velocity.y > 0 and not is_instance_valid(_drop_floor):
			velocity.y = minf(velocity.y, GLIDE_SPEED)
			_glide += delta
		else:
			_glide = 0.0
		return
	if target and _focus_time >= FOCUS_TIME and _weapon.precision_ready():
		_weapon.fire_precision()
		var perfect := _focus_time <= FOCUS_END
		_trace_from = _weapon.to_global(_weapon.barrel_tip())
		_trace_to = target.weak_point()
		_trace_left = TRACE_DURATION
		if target.apply_damage(12 if perfect else 4) and perfect and _combat_enabled:
			_technique_hit(target)
	_cancel_focus()

func _draw_sight() -> void:
	var gold := Color("#ffcc59")
	var rim := Color("#132238")
	if _trace_left > 0:
		var start := to_local(_trace_from)
		var end := to_local(_trace_to)
		var fade := _trace_left / TRACE_DURATION
		_sight.draw_line(start, end, Color(gold, fade), 3.0)
		_sight.draw_line(start, end, Color(Color.WHITE, fade), 1.0)
		_sight.draw_arc(end, 3 + 9 * (1 - fade), 0, TAU, 16, Color(gold, fade))
	if not is_instance_valid(_sighted):
		return
	var center := to_local(_sighted.weak_point())
	var ready := _focus_time >= FOCUS_TIME and _focus_time <= FOCUS_END
	var ink := gold if ready else Color("#b7ebff")
	var radius := lerpf(13, 5, smoothstep(0, FOCUS_TIME, _focus_time))
	if _focus_time > FOCUS_END:
		radius = 10
		ink.a = 0.55
	for axis in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var a: Vector2 = center + axis * radius
		var b: Vector2 = a + axis * 3
		_sight.draw_line(a, b, rim, 3)
		_sight.draw_line(a, b, ink, 1)
	_sight.draw_circle(center, 3, rim)
	_sight.draw_circle(center, 2, ink)
	if ready:
		var remaining := (FOCUS_END - _focus_time) / (FOCUS_END - FOCUS_TIME)
		_sight.draw_arc(center, 5, -PI / 2, TAU * remaining - PI / 2, 24, gold)

func _draw_glide() -> void:
	# Overlapping flight feathers fan out behind the shoulders.
	var spread := smoothstep(0, 0.14, _glide)
	draw_set_transform(Vector2(0, -19), 0, Vector2(gfx.scale.x, 1))
	for i in 5:
		var angle := -0.95 + spread * (1.38 - i * 0.21) + sin(_glide * 8) * 0.06
		var tip := Vector2(-33 + i * 3, 0).rotated(angle)
		var edge := tip.orthogonal().normalized() * 4
		var plate := PackedVector2Array([Vector2.ZERO, tip * 0.65 + edge, tip, tip * 0.8 - edge])
		draw_colored_polygon(plate, Color("#243555"))
		draw_line(plate[1], tip, Color("#b7ebff"), 1.5)
		draw_line(tip, plate[3], Color("#d99656"), 1)
	draw_set_transform(Vector2.ZERO)

func _start_claw() -> void:
	if hero_id != "Rys" or is_evading() or _claw_cooldown > 0.0 or not _combat_enabled:
		return
	_pouncing = not is_on_floor() or velocity.y < 0.0
	if _pouncing and _pounce_used:
		return
	if _pouncing:
		_pounce_used = true
		_coyote = 0.0
		_jump_buffer = 0.0
		Feedback.burst(self, body_shape.global_position, Vector2(gfx.scale.x, 0), "claw")
	_claw_facing = gfx.scale.x
	_claw_left = POUNCE_DURATION if _pouncing else CLAW_DURATION
	_claw_sweep = CLAW_SWEEP
	_claw_cooldown = CLAW_RECOVERY
	_play_movement(SLIDE_SOUND)

func _resolve_claw(delta: float) -> void:
	var origin := global_position + Vector2(0, -14)
	var nearest: Node2D
	var reach := CLAW_REACH
	for enemy: Node2D in get_tree().get_nodes_in_group("claw_target"):
		if enemy.is_queued_for_deletion() or enemy.collision_layer == 0:
			continue
		var point: Vector2 = enemy.lynx_target_center()
		var gap := point - origin
		if gap.x * _claw_facing < 0 or absf(gap.y) > (25.0 if _pouncing else 15.0) or gap.length() > reach:
			continue
		var ray := PhysicsRayQueryParameters2D.create(origin, point, 1, [get_rid()])
		if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			nearest = enemy
			reach = gap.length()
	_claw_left = maxf(0.0, _claw_left - delta)
	if _pouncing and (is_on_floor() or is_on_wall()):
		_claw_left = 0.0
	if not nearest:
		return
	_claw_left = 0.0
	if not nearest.apply_damage(CLAW_DAMAGE) or not _combat_enabled:
		return
	_technique_hit(nearest)
	if _pouncing:
		velocity.y = POUNCE_REBOUND
		_coyote = 0.0
	Feedback.burst(self, nearest.lynx_target_center(), Vector2(_claw_facing, 0), "claw_snap")
	_play_feedback(HURT_SOUND)

func _technique_hit(target: Node2D) -> void:
	tag_time = TAG_WINDOW
	# One setup per opponent, even if both heroes connect before it falls.
	if target.is_in_group("lynx_target") and not target.has_meta(&"technique_rewarded"):
		target.set_meta(&"technique_rewarded", true)
		earn_teamwork(TEAMWORK_TECHNIQUE)

func _strike_along(start: Vector2, end: Vector2, extra_reach := 0.0) -> void:
	for unit in get_tree().get_nodes_in_group("lynx_target"):
		if not is_instance_valid(unit) or unit.is_queued_for_deletion() or _dash_hits.has(unit.get_instance_id()):
			continue
		var enemy := unit as Node2D
		var point: Vector2 = enemy.lynx_target_center()
		var closest := start if start.is_equal_approx(end) else Geometry2D.get_closest_point_to_segment(point, start, end)
		if closest.distance_to(point) > enemy.lynx_target_radius() + extra_reach:
			continue
		var ray := PhysicsRayQueryParameters2D.create(closest, point, 1, [get_rid()])
		if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		_dash_hits[unit.get_instance_id()] = true
		if enemy.lynx_strike():
			_dash_struck = true
			if not _dash_tagged and hero_id == "Rys" and (enemy.has_method("reflected_hit") or enemy.is_in_group("steam_tank")):
				_dash_tagged = true
				tag_time = TAG_WINDOW
			Feedback.burst(self, point, Vector2(_dash_direction, 0), "claw_snap")
		if not _combat_enabled:
			return

func forest_dodge(attack_feedback: Dictionary) -> void:
	if not _combat_enabled or attack_feedback.has("celebrated") or attack_feedback.has("hit"):
		return
	attack_feedback["celebrated"] = true
	Feedback.burst(self, global_position + Vector2(0, -10), Vector2.RIGHT, "dodge")
	_play_feedback(DODGE_SOUND)
	celebrate_dodge(true)

func _kick_camera(kick := Vector2.ZERO) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	if _camera_kick:
		_camera_kick.kill()
	camera.offset = Vector2(-2.7 * gfx.scale.x, 1.2) if kick.is_zero_approx() else kick
	_camera_kick = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_camera_kick.tween_property(camera, "offset", Vector2.ZERO, 0.16)

func clear_tag() -> void:
	tag_time = 0.0

func earn_teamwork(amount: int) -> void:
	if _combat_enabled:
		teamwork = mini(TEAMWORK_MAX, teamwork + amount)

func spend_teamwork(facing: float) -> void:
	teamwork = 0
	clear_tag()
	switch_hero("Rys" if hero_id == "Sova" else "Sova")
	_finishing = true
	_swap_facing = facing
	var diving := hero_id == "Rys"
	_brace = FINISH_BRACE
	if is_zero_approx(velocity.x) and not Input.is_action_pressed("shoot"):
		gfx.scale.x = facing
	_kick_camera(Vector2(0, 3) if diving else Vector2(-3 * facing, 0))
	_pause_impact(0.085)
	var sound := $CombatFeedback as AudioStreamPlayer2D
	sound.stream = FUSION_SOUND
	sound.pitch_scale = 0.77 if diving else 1.14
	sound.play()

func finisher_muzzle(facing: float) -> Vector2:
	_sync_weapon_visual()
	var muzzle := _weapon.position + _weapon.visual_offset + Vector2(_weapon.spawn_forward_px, 0)
	return global_position + Vector2(muzzle.x * facing, muzzle.y)

func perfect_combat_reflection() -> void:
	if hero_id == "Sova" and _combat_enabled:
		tag_time = TAG_WINDOW
		if not _reflection_rewarded:
			_reflection_rewarded = true
			earn_teamwork(TEAMWORK_REFLECTION)

func celebrate_dodge(combat := false) -> void:
	if _combat_enabled:
		tag_time = TAG_WINDOW
		if combat:
			earn_teamwork(TEAMWORK_DODGE)
	_dodge_time = 0.34
	queue_redraw()

func _on_shot() -> void:
	_flash_time = 0.095 if _weapon.slug else 0.065
	_weapon.flash = _flash_time

# Draw over the rifle in GFX coordinates so the grip follows Sova's facing.
func _draw_guard() -> void:
	var age := mirror_duration() - _mirror_remaining
	var lift := smoothstep(0.0, 0.11, minf(age, _mirror_remaining))
	var flash := _guard_flash / 0.12
	var perfect := 1.0 - smoothstep(perfect_window() - 0.06, perfect_window(), age)
	# Keep the back rim over the forearm as the elbow moves.
	var hand := _weapon.position + _weapon.visual_offset + Vector2(_weapon.spawn_forward_px - 10, 3)
	var grip := Vector2(clampf(hand.x, 6.0, 8.0), hand.y)
	_guard.draw_set_transform(grip + Vector2(-flash, 2 * (1 - lift)), 0.18 * (1 - lift) - 0.07 * flash)
	var plate := Rect2(-3, -9, 12, 22)
	if sova_gear == "wide":
		plate = Rect2(-4, -13, 15, 30)
	var region := GUARD_REGION
	var halo := 0.12 * perfect + 0.28 * flash
	for size in [1.5, 0.75]:
		_guard.draw_texture_rect_region(Weapon.GEAR, plate.grow(size), region, Color(3.8, 2.4, 0.6, halo))
	var light := 1.0 + 0.18 * perfect + 0.85 * flash
	_guard.draw_texture_rect_region(Weapon.GEAR, plate, region, Color(light, light, 1.0 + flash))

# Share the outgoing pose with the overhead speaker marker during a normal switch.
func swap_offset() -> Vector2:
	var t := 1.0 - _swap_time / _swap_duration
	return Vector2(-_swap_facing * (1.0 - pow(1.0 - t, 3.0)) * 25.0, -sin(PI * t) * 6.0)


func _draw_swap() -> void:
	var special := _swap_duration == CROSSFIRE_DURATION
	var t := 1.0 - _swap_time / _swap_duration
	var sweep := 1.0 - pow(1.0 - t, 3.0)
	var center := Vector2(0, -16)
	var color := Color("#72f7ff") if hero_id == "Rys" else Color("#ffce64")
	color.a = 1.0 - smoothstep(0.35, 1.0, t)
	# Keep the outgoing partner alongside a moving player, even mid-jump.
	var offset := swap_offset()
	var pose := _swap_pose
	if special:
		var leap := clampf(t * 2.0, 0.0, 1.0)
		offset = Vector2(_swap_facing * (15 - 68 * leap), -12 - 27 * sin(PI * leap))
		pose = partner_frames().get_frame_texture(&"jumping", mini(3, int(leap * 4)) * 2)
		if leap == 1:
			pose = partner_frames().get_frame_texture(&"sliding", 2 if t < 0.7 else 0)
			offset.y = 0
	draw_set_transform(center + offset, 0.0, anim.scale * Vector2(_swap_facing, 1))
	draw_texture(pose, -pose.get_size() * 0.5, Color(0.95, 1.05, 1.2, color.a * 0.9))
	draw_set_transform(Vector2.ZERO)
	if special:
		for side in [-1, 1]:
			var v := Vector2(28 * _swap_facing, 14 * side)
			draw_line(center - v, center + v, Color(color, maxf(0, 1 - 4 * t)), 2)
		return
	var radius := 10.0 + sweep * 15.0
	for side in 2:
		var angle := side * PI + _swap_facing * t * TAU
		draw_arc(center, radius, angle, angle + 2.15, 24, color, 2.0)
		var tip := center + Vector2.from_angle(angle + 2.15) * radius
		draw_circle(tip, 2.2, Color(1, 1, 1, color.a))

func _draw() -> void:
	if _glide > 0:
		_draw_glide()
	if _swap_time > 0.0 and not _finishing:
		_draw_swap()
	var pause := _weapon.burst_pause_remaining()
	if pause > 0.0:
		draw_rect(Rect2(-10, -43, 20, 4), Color("#101b32"))
		draw_rect(Rect2(-9, -42, 18 * (1.0 - pause), 2), Weapon.power_color(_weapon.power))
	if _claw_sweep > 0.0:
		var t := 1.0 - _claw_sweep / CLAW_SWEEP
		draw_set_transform(Vector2(0, -14), 0, Vector2(_claw_facing, 1))
		for i in 3:
			var angle := -1.25 + t * 1.4 + i * 0.18
			var radius := 31.0 - 4.0 * i
			draw_arc(Vector2.ZERO, radius, angle, angle + 0.92, 9, Color("#72e1de"), 2.0)
			draw_arc(Vector2.ZERO, radius, angle + 0.54, angle + 0.92, 5, Color.WHITE, 1.0)
		draw_set_transform(Vector2.ZERO)
	if _dash_remaining > 0.0:
		var landing := to_local(_dash_landing)
		draw_line(landing + Vector2(-8, 2), landing + Vector2(8, 2), Color("#72e1de"), 1.5)
		draw_line(landing + Vector2(-8, -3), landing + Vector2(-8, 2), Color("#72e1de"), 1.0)
		draw_line(landing + Vector2(8, -3), landing + Vector2(8, 2), Color("#72e1de"), 1.0)
	if _is_sliding:
		var texture := anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
		for index in range(2, 0, -1):
			var offset := anim.position - Vector2(index * 11.0, 0.0)
			draw_set_transform(offset * gfx.scale, 0.0, gfx.scale * anim.scale)
			draw_texture(texture, -texture.get_size() * 0.5, Color(0.42, 0.88, 1.0, 0.35 / index))
		draw_set_transform(Vector2.ZERO)
	if _dodge_time > 0.0 and not mirror_active():
		var progress := 1.0 - _dodge_time / 0.34
		draw_arc(Vector2(0, -9), 13.0 + progress * 15.0, 0, TAU, 24, Color(0.48, 1.0, 0.9, 1.0 - progress), 1.5)
	if health.shielded and not mirror_active():
		draw_arc(Vector2(0, -13), 20.0, 0.0, TAU, 40, Color("#72e1de"), 1.5)
	if _shield_break_time > 0.0:
		var progress := 1.0 - _shield_break_time / 0.38
		var color := Color(0.45, 0.88, 0.87, 1.0 - progress)
		for index in 8:
			var direction := Vector2.RIGHT.rotated(index * TAU / 8.0)
			var center := Vector2(0, -13) + direction * (20.0 + progress * 20.0)
			draw_line(center, center + direction * 5.0, color, 2.0)
	if _air_jump_effect > 0.0:
		var progress := 1.0 - _air_jump_effect / 0.24
		var color := Color(1.0, 0.78, 0.42, 1.0 - progress)
		for side: float in [-1.0, 1.0]:
			var center := Vector2(side * (6.0 + progress * 13.0), progress * 12.0)
			draw_line(center + Vector2(-side * 6.0, -6), center, color, 2.0)
			draw_line(center, center + Vector2(side * 6.0, -8), color, 2.0)

func _physics_process(delta: float) -> void:
	if _flash_time > 0.0:
		_flash_time -= delta
		queue_redraw()
	_brace = maxf(0, _brace - delta)
	_swap_time = maxf(0.0, _swap_time - delta)
	if _swap_time == 0:
		_finishing = false
	_hurt_time = maxf(0.0, _hurt_time - delta)
	_dodge_time = maxf(0.0, _dodge_time - delta)
	_air_jump_effect = maxf(0.0, _air_jump_effect - delta)
	_shield_break_time = maxf(0.0, _shield_break_time - delta)
	anim.modulate = Color("#ff796b") if _hurt_time > 0.0 else Color.WHITE
	queue_redraw()
	signature_cooldown = maxf(0.0, signature_cooldown - delta)
	_mirror_remaining = maxf(0.0, _mirror_remaining - delta)
	_guard_flash = maxf(0.0, _guard_flash - delta)
	tag_time = maxf(0.0, tag_time - delta)
	assist_cooldown = maxf(0.0, assist_cooldown - delta)
	_claw_sweep = maxf(0.0, _claw_sweep - delta)
	_claw_cooldown = maxf(0.0, _claw_cooldown - delta)
	apply_gravity(delta)
	handle_input(delta)
	if _claw_left > 0.0:
		gfx.scale.x = _claw_facing
		if _pouncing:
			velocity = POUNCE_SPEED * Vector2(_claw_facing, 1)
	if _dash_remaining > 0.0:
		velocity.x = _dash_direction * (BRAKE_DASH_SPEED if rys_gear == "brakes" else DASH_SPEED)
		if rys_gear == "brakes":
			health.set_invulnerable(delta * 2.0)
		_claw_clock -= delta
		if _claw_clock <= 0.0:
			_claw_clock = 0.035
			Feedback.burst(self, global_position + Vector2(0, -14), Vector2(_dash_direction, 0), "claw")
	var dash_start := body_shape.global_position
	move_and_slide()
	if _claw_left > 0.0:
		_resolve_claw(delta)
	if is_on_floor():
		_glide = 0.0
		_pounce_used = false
	if is_instance_valid(_drop_floor) and (global_position.y > _drop_start_y + 9.0 or velocity.y <= 0.0 or is_on_floor()):
		_restore_drop_floor()
	if _dash_remaining > 0.0:
		_strike_along(dash_start, body_shape.global_position)
		if _dash_remaining <= delta and _dash_struck:
			var sound := $CombatFeedback as AudioStreamPlayer2D
			sound.stream = HURT_SOUND
			sound.pitch_scale = 0.7
			sound.play()
	_dash_remaining = maxf(0.0, _dash_remaining - delta)
	if is_on_floor() and _air_jump_used:
		_air_jump_used = false
		air_jump_changed.emit()
	if _guard.visible != mirror_active():
		_set_guard_pose(mirror_active())
	if _guard.visible:
		_guard.queue_redraw()
	update_animation()
	dust.emitting = is_on_floor() and absf(velocity.x) > RUN_THRESHOLD
	dust.direction.x = -gfx.scale.x
	if _is_sliding:
		_slide_remaining -= delta
		if _slide_remaining <= 0.0:
			_is_sliding = false
			if is_instance_valid(_slide_boss):
				var side := signf(global_position.x - _slide_boss.global_position.x)
				if side != 0.0 and side != _slide_start_side and Input.get_axis("move_left", "move_right") == 0.0:
					gfx.scale.x = -side
	if not _is_sliding:
		_restore_boss_collision_when_clear()

func _play_movement(sound: AudioStream) -> void:
	$SFX_Jump.stream = sound
	$SFX_Jump.play()

func _play_feedback(sound: AudioStream) -> void:
	$CombatFeedback.stream = sound
	$CombatFeedback.pitch_scale = 1.0
	$CombatFeedback.play()

func play_pickup(fused := false) -> void:
	_play_feedback(FUSION_SOUND if fused else PICKUP_SOUND)

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		_coyote = 0.12

func _drop_through_floor() -> bool:
	for index in get_slide_collision_count():
		var contact := get_slide_collision(index)
		var shape := contact.get_collider_shape() as CollisionShape2D
		var floor_body := contact.get_collider() as StaticBody2D
		if not shape or not shape.one_way_collision or not floor_body or contact.get_normal().y > -0.7:
			continue
		_restore_drop_floor()
		_drop_floor = floor_body
		_drop_start_y = global_position.y
		add_collision_exception_with(_drop_floor)
		velocity.y = 100.0
		_coyote = 0.0
		_jump_buffer = 0.0
		_slide_buffer = 0.0
		return true
	return false

func _restore_drop_floor() -> void:
	if is_instance_valid(_drop_floor):
		remove_collision_exception_with(_drop_floor)
	_drop_floor = null

func handle_input(delta: float) -> void:
	if not InputControls.current.focused:
		if not is_evading():
			velocity.x = 0.0
		_weapon.set_trigger(false)
		return
	var dir := Input.get_axis("move_left", "move_right")

	if not _is_sliding and _dash_remaining <= 0.0:
		velocity.x = dir * move_speed * (MIRROR_SPEED_FACTOR if mirror_active() else 1.0)
		if dir != 0:
			gfx.scale.x = -1.0 if dir < 0 else 1.0

	var jump_pressed := Input.is_action_just_pressed("jump") and not (_claw_left > 0.0 and _pouncing)
	_jump_buffer = INPUT_BUFFER if jump_pressed else maxf(0.0, _jump_buffer - delta)
	_slide_buffer = INPUT_BUFFER if Input.is_action_just_pressed("slide") else maxf(0.0, _slide_buffer - delta)
	var down := Input.is_action_pressed("crouch")
	if down and is_on_floor() and _jump_buffer > 0.0 and not is_evading():
		_drop_through_floor()
	if not _is_sliding and _jump_buffer > 0.0 and (_coyote > 0.0 or is_on_floor()):
		velocity.y = jump_impulse
		_coyote = 0.0
		_jump_buffer = 0.0
		_play_movement(JUMP_SOUND)
	elif not _is_sliding and hero_id == "Rys" and not is_on_floor() and not _air_jump_used and jump_pressed:
		_air_jump_used = true
		air_jump_changed.emit()
		_air_jump_effect = 0.24
		velocity.y = jump_impulse
		_jump_buffer = 0.0
		_play_movement(AIR_JUMP_SOUND)
	# Release during ascent to shorten either jump. A buffered tap still
	# launches, and Rys gets the full impulse again on his next press.
	if velocity.y < 0.0 and not Input.is_action_pressed("jump"):
		velocity.y = maxf(velocity.y, jump_impulse * short_jump_factor)
	_coyote = maxf(0.0, _coyote - delta)
	if _slide_buffer > 0.0 and is_on_floor() and velocity.y >= 0.0 and not is_evading() and not mirror_active():
		_slide_buffer = 0.0
		start_slide()

	if _combat_enabled and Input.is_action_just_pressed("assist"):
		crossfire.emit(true)
	if Input.is_action_just_pressed("signature"):
		try_signature()
	if is_evading():
		_claw_sweep = 0.0
		_claw_left = 0.0
	elif _technique_started:
		_start_claw()
	_focus(delta)
	_technique_started = false
	var low := down and is_on_floor() and is_zero_approx(velocity.y) and not is_evading() and not mirror_active()
	if low:
		velocity.x = 0.0
	if low != crouching:
		crouching = low
		update_animation()

	# --- Shooting (automatic) ---
	var shooting := Input.is_action_pressed("shoot")
	if _weapon:
		# Keep the gameplay firing lane and synchronize the visual launch point.
		_weapon.position = Vector2(8, -5) if _is_sliding else Vector2(11, -13)
		_sync_weapon_visual()
		shooting = shooting and not _focusing and not mirror_active() and _claw_left <= 0.0
		_weapon.set_trigger(shooting)
		if shooting:
			_weapon.try_fire()

func update_animation() -> void:
	var lift := 0.0
	if _claw_left > 0.0 and _pouncing:
		_play("jumping")
		anim.frame = 5
	elif crouching:
		_play("crouching")
	elif _is_sliding:
		_play("sliding")
	elif not is_on_floor() or velocity.y < 0.0:
		_play("jumping")
		# Tie takeoff, tuck and landing to the arc even if time slows down.
		anim.frame = clampi(roundi(remap(velocity.y, jump_impulse, -jump_impulse, 0.0, 7.0)), 0, 7)
	elif absf(velocity.x) > RUN_THRESHOLD:
		_play("running")
	elif _brace > 0 and not (_focusing or mirror_active() or _flash_time > 0 or Input.is_action_pressed("shoot")):
		# The grounded lead compresses under the vault. Rys springs up and
		# lands on the shock frame. All locomotion and fire take priority.
		var elapsed := FINISH_BRACE - _brace
		if _finishing and _swap_time > 0 and hero_id == "Rys" and elapsed > 0.04 and elapsed < TEAM_CONTACT:
			var arc := inverse_lerp(0.04, TEAM_CONTACT, elapsed)
			_play("jumping")
			anim.frame = mini(3, int(arc * 4)) * 2
			lift = roundf(10 * sin(PI * arc))
		else:
			_play("crouching" if _brace > 0.065 else "breathe_idle")
	else:
		_play("breathe_idle")
	anim.position.y = -16 - lift
	anim.position.x = -roundf(smoothstep(0.0, 0.065, _flash_time) * (2.0 if _weapon.slug else 1.0))
	_sync_weapon_visual()

func _sync_weapon_visual() -> void:
	var pose := anim.sprite_frames.get_frame_texture(anim.animation, anim.frame) as AtlasTexture
	if pose == null:
		return
	var column := 0
	match anim.animation:
		&"breathe_idle": column = anim.frame >> 2
		&"sliding": column = 3 if anim.frame in [2, 3, 4] else 2
		&"running": column = 4 + anim.frame
		&"jumping": column = 12 + (anim.frame >> 1)
	var atlas_muzzle: Vector2 = RYS_MUZZLES[column] if hero_id == "Rys" else SOVA_MUZZLES[column]
	if anim.animation == &"crouching":
		atlas_muzzle = Vector2(315, 179)
	var muzzle_position := anim.position + (atlas_muzzle - pose.region.position + pose.margin.position - pose.get_size() * 0.5) * anim.scale
	_weapon.visual_offset = muzzle_position - _weapon.position - Vector2(_weapon.spawn_forward_px, 0)
	_weapon.flash = maxf(_flash_time, 0.0)

func start_slide() -> void:
	if not _combat_enabled or not is_on_floor() or velocity.y < 0.0 or _is_sliding:
		return
	_is_sliding = true
	_play_movement(SLIDE_SOUND)
	_slide_remaining = slide_time
	health.set_invulnerable(slide_time)
	var facing_sign := -1.0 if gfx.scale.x < 0.0 else 1.0
	velocity.x = slide_speed * facing_sign

	# Ignore only the tank, on both bodies, so terrain remains solid.
	_slide_boss = get_tree().get_first_node_in_group("steam_tank") as PhysicsBody2D
	if is_instance_valid(_slide_boss):
		_slide_start_side = signf(global_position.x - _slide_boss.global_position.x)
		add_collision_exception_with(_slide_boss)
		_slide_boss.add_collision_exception_with(self)

func _restore_boss_collision_when_clear() -> void:
	if not is_instance_valid(_slide_boss):
		return
	# Keep the exception while overlapping so neither body is ejected or stuck.
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body_shape.shape
	query.transform = body_shape.global_transform
	query.collision_mask = _slide_boss.collision_layer
	query.exclude = [get_rid()]
	for hit in get_world_2d().direct_space_state.intersect_shape(query):
		if hit.collider == _slide_boss:
			return
	remove_collision_exception_with(_slide_boss)
	_slide_boss.remove_collision_exception_with(self)
	_slide_boss = null

func set_combat_enabled(enabled: bool) -> void:
	_combat_enabled = enabled
	if not enabled:
		_cancel_focus()
		_trace_left = 0.0
		velocity = Vector2.ZERO
		crouching = false
		_claw_sweep = 0.0
		_claw_left = 0.0
		_restore_drop_floor()
		_is_sliding = false
		_dash_remaining = 0.0
		_mirror_remaining = 0.0
		_set_guard_pose(false)
		_restore_impact_pause()
		clear_tag()
		dust.emitting = false
		_flash_time = 0.0
		_dodge_time = 0.0
		_air_jump_effect = 0.0
		_shield_break_time = 0.0
		anim.modulate = Color.WHITE
		anim.position = Vector2(0, -16)
		_brace = 0.0
		queue_redraw()
		_weapon.set_trigger(false)
		_weapon.stop_sound()
		$SFX_Jump.stop()
		# Let the last feedback sound finish, including a lethal hit.
		_play("breathe_idle")
		_sync_weapon_visual()
	set_physics_process(enabled)

# --- helpers ---------------------------------------------------------------

func _play(clip: StringName) -> void:
	if anim.animation != clip or not anim.is_playing():
		anim.play(clip)
		anim.speed_scale = 0.0 if clip == &"jumping" else 1.0
