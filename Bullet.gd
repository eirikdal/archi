extends CharacterBody2D
class_name Bullet

@export var speed: float = 920.0
@export var damage: int = 4
@export var lifetime: float = 0.35
@export var max_trail_points: int = 6
@export var knockback: float = 40.0

const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
var power := "Rifle"
var _slug := false
var _passed_target := false
var _volley_hits: Dictionary = {}
var _dir: Vector2
var _remaining_lifetime: float
var _visual_offset := Vector2.ZERO
@onready var trail: Line2D = $Trail

func _ready() -> void:
	# direction from current rotation (assumes sprite faces +X)
	_dir = Vector2.RIGHT.rotated(rotation)
	velocity = _dir * speed

	# simple trail init
	trail.clear_points()
	trail.add_point(global_position)
	trail.add_point(global_position)

	# auto-despawn
	_remaining_lifetime = lifetime

func setup(direction: Vector2, shooter: CollisionObject2D) -> void:
	_dir = direction.normalized()
	velocity = _dir * speed
	rotation = _dir.angle()
	if is_instance_valid(shooter):
		add_collision_exception_with(shooter)
	trail.clear_points()
	trail.add_point(global_position)
	trail.add_point(global_position)

func align_launch(world_offset: Vector2) -> void:
	_set_visual_offset(world_offset.rotated(-rotation))

func _set_visual_offset(offset: Vector2) -> void:
	_visual_offset = offset
	queue_redraw()

func configure_power(kind: String, volley_hits: Dictionary, slug := false) -> void:
	power = kind
	_slug = slug
	_volley_hits = volley_hits
	$CollisionShape2D/Sprite2D.hide()
	queue_redraw()

func _draw() -> void:
	draw_set_transform(_visual_offset)
	var color := Weapon.power_color(power)
	if _slug and power == "Rifle":
		color = Color("#75e4ce")
	var length := 15 if _slug else 10
	var thickness := 3 if _slug else 2
	draw_line(Vector2(-length - 5, 0), Vector2.ZERO, Color(color, 0.22), thickness + 2)
	draw_line(Vector2(-length, 0), Vector2.ZERO, color, thickness)
	draw_line(Vector2(-6, 0), Vector2(1, 0), Color("#fffce4"), 1)
	if _slug:
		draw_rect(Rect2(-3, -2, 3, 4), Color("#fffce4"))

func _physics_process(delta: float) -> void:
	_remaining_lifetime -= delta
	# Blend the higher barrel into the unchanged firing lane over roughly 60 px.
	if not _visual_offset.is_zero_approx():
		_set_visual_offset(_visual_offset.move_toward(Vector2.ZERO, speed * delta * 0.15))
	if _remaining_lifetime <= 0.0:
		queue_free()
		return
	# move fast; detect hit
	var motion := velocity * delta
	var reaches_ground := power != "Rifle" and motion.y > 0.0 and global_position.y + motion.y >= 35.0
	if reaches_ground:
		motion *= clampf((35.0 - global_position.y) / motion.y, 0.0, 1.0)
	var collision := move_and_collide(motion)
	if collision:
		_on_hit(collision)
		return
	if reaches_ground:
		queue_free()
		return

	# trail update
	trail.add_point(global_position)
	while trail.get_point_count() > max_trail_points:
		trail.remove_point(0)

func _on_hit(col: KinematicCollision2D) -> void:
	var target := col.get_collider()
	if target:
		# apply damage if available
		if target.has_method("apply_damage") and not _volley_hits.has(target.get_instance_id()):
			_volley_hits[target.get_instance_id()] = true
			var amount := damage
			if power in ["Freeze", "PermaFrostFan"] and target.has_method("freeze"):
				# Lower scout damage leaves enough time to read the ice effect.
				target.freeze()
				amount = 2
			if _slug:
				amount += 3
			var armored: bool = target.has_method("impact_armored") and target.impact_armored()
			var damaged: Variant = target.apply_damage(amount)
			if _slug and not _passed_target and damaged == true and target.has_method("freeze") and not target is SteamTankBoss:
				_passed_target = true
				add_collision_exception_with(target)
				return
			if target is SteamTankBoss and damaged == true:
				Feedback.burst(self, col.get_position(), _dir, "armor" if armored else "hit")
			if damaged != false and target is CharacterBody2D:
				var cb := target as CharacterBody2D
				cb.velocity += _dir * knockback
		if power == "PermaFrostFan" and target.has_method("freeze"):
			add_collision_exception_with(target)
			return
	# tiny impact fx hook could go here
	queue_free()

func get_damage() -> int:
	return damage
