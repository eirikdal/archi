# scripts/actors/Player.gd
extends CharacterBody2D
class_name PlayerBase

## -- Tweakables -------------------------------------------------------------
@export var move_speed: float = 140.0
@export var jump_impulse: float = -360.0
@export var gravity: float = 1300.0
@export var slide_speed: float = 420.0
@export var slide_time: float = 0.30
@export var hero_id: String = "GENERIC"   # set per-scene in Inspector

## -- Internals --------------------------------------------------------------
var _is_sliding: bool = false
var _slide_remaining: float = 0.0
var _combat_enabled: bool = true
var _slide_boss: PhysicsBody2D
var _shooting_held: bool = false          # <- hold-to-shoot flag
var _coyote: float = 0.0                  # jump forgiveness
const RUN_THRESHOLD := 5.0                 # min speed to count as "moving"

@onready var gfx: Node2D = $GFX
@onready var anim: AnimatedSprite2D = $GFX/AnimatedSprite2D
@onready var _weapon: Weapon = $GFX/WeaponHolder/Weapon
@onready var health: Health = $Health
@onready var body_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if owner == get_tree().current_scene:
		gfx.scale.x = 1.0
		_play("breathe_idle")
	if _weapon:
		_weapon.set_shooter(self)
	# We no longer need animation_finished for shooting loops, but keep it if other anims rely on it
	# anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	handle_input(delta)
	update_animation()
	move_and_slide()
	if _is_sliding:
		_slide_remaining -= delta
		if _slide_remaining <= 0.0:
			_is_sliding = false
	if not _is_sliding:
		_restore_boss_collision_when_clear()

func _on_jump():
	if $SFX_Jump.playing:
		$SFX_Jump.stop()
	$SFX_Jump.play()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		_coyote = 0.12

func handle_input(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")

	if not _is_sliding:
		velocity.x = dir * move_speed
		if dir != 0:
			gfx.scale.x = -1.0 if dir < 0 else 1.0

	# Jump
	if not _is_sliding and Input.is_action_just_pressed("jump") and (_coyote > 0.0 or is_on_floor()):
		velocity.y = jump_impulse
		_on_jump()
	if _coyote > 0.0:
		_coyote -= delta

	# Slide
	if Input.is_action_just_pressed("slide") and not _is_sliding:
		start_slide()

	# --- Shooting (automatic) ---
	_shooting_held = Input.is_action_pressed("shoot")
	if _weapon:
		_weapon.set_trigger(_shooting_held)  
		if _shooting_held:
			_weapon.try_fire()    
			
func update_animation() -> void:
	# 1) If holding shoot, force shooting loop (air or ground)
	if _shooting_held:
		if anim.animation != "shooting" or not anim.is_playing():
			_play("shooting", "running")   # 'shooting' should be Loop = On in SpriteFrames
		return

	# 2) Airborne next
	var airborne := not is_on_floor()
	if airborne and not _is_sliding:
		_play("jumping", "running")
		return

	# 3) Sliding
	if _is_sliding:
		_play("running")
		return

	# 4) Grounded locomotion
	var moving := absf(velocity.x) > RUN_THRESHOLD
	var target := "running" if moving else "breathe_idle"
	if anim.animation != target or not anim.is_playing():
		_play(target)

func start_slide() -> void:
	if not _combat_enabled or not is_on_floor() or velocity.y < 0.0 or _is_sliding:
		return
	_is_sliding = true
	_slide_remaining = slide_time
	health.set_invulnerable(slide_time)
	var facing_sign := -1.0 if gfx.scale.x < 0.0 else 1.0
	velocity.x = slide_speed * facing_sign

	# Ignore only the tank, on both bodies, so terrain remains solid.
	_slide_boss = get_tree().get_first_node_in_group("steam_tank") as PhysicsBody2D
	if is_instance_valid(_slide_boss):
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
		velocity = Vector2.ZERO
		_is_sliding = false
		_shooting_held = false
		_weapon.set_trigger(false)
		$SFX_Jump.stop()
		_play("breathe_idle")
	set_physics_process(enabled)

# --- helpers ---------------------------------------------------------------

func _play(bname: String, fallback: String = "") -> void:
	var target := bname
	if anim.sprite_frames and not anim.sprite_frames.has_animation(bname):
		target = fallback if (fallback != "" and anim.sprite_frames.has_animation(fallback)) else bname
	if anim.animation != target or not anim.is_playing():
		anim.play(target)
