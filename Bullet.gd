extends CharacterBody2D
class_name Bullet

@export var speed: float = 920.0
@export var damage: int = 4
@export var lifetime: float = 0.35
@export var knockback: float = 40.0

const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
var power := "Rifle"
var _slug := false
var _passed_target := false
var _volley_hits: Dictionary = {}
var _dir := Vector2.RIGHT
const EFFECTIVE_RANGE := 145.0
var _remaining_lifetime: float
var _launch := Vector2.ZERO

func _ready() -> void:
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	_remaining_lifetime = lifetime
	_launch = global_position

func setup(direction: Vector2, shooter: CollisionObject2D) -> void:
	_launch = global_position
	_dir = direction.normalized()
	velocity = _dir * speed
	rotation = direction.angle()
	if is_instance_valid(shooter):
		add_collision_exception_with(shooter)

func configure_power(kind: String, volley_hits: Dictionary, slug := false) -> void:
	power = kind
	_slug = slug
	_volley_hits = volley_hits
	queue_redraw()

func _draw() -> void:
	var color := Weapon.power_color(power)
	if _slug and power == "Rifle":
		color = Color("#75e4ce")
	var reach := minf(global_position.distance_to(_launch), 24.0 if _slug else 17.0)
	if reach < 1.0:
		return
	var radius := 1.5 if _slug else 0.85
	var core := Color("#fff9df").lerp(color, 0.25)
	var tail := Color(color, 0.0)
	var points := PackedVector2Array([Vector2(-reach, 0), Vector2(-reach * 0.23, -radius),
		Vector2.ZERO, Vector2(-reach * 0.23, radius)])
	var halo := Color(color, 0.16)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 2.3))
	draw_polygon(points, PackedColorArray([tail, halo, halo, halo]))
	draw_set_transform(Vector2.ZERO)
	draw_polygon(points, PackedColorArray([tail, color, core, color]))
	if _slug and reach > 5:
		draw_line(Vector2(-4, -1), Vector2(-1, 0), core, 1.0)
		draw_line(Vector2(-4, 1), Vector2(-1, 0), core, 1.0)
	draw_line(Vector2(-reach * 0.45, 0), Vector2.ZERO, core, 1.0)

func _physics_process(delta: float) -> void:
	_remaining_lifetime -= delta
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

	if global_position.distance_squared_to(_launch) < 2500.0:
		queue_redraw()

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
			elif target.is_in_group("infantry") and global_position.distance_to(_launch) > EFFECTIVE_RANGE:
				amount = 3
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
