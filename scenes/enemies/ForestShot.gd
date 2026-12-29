extends Node2D
## A visible, finite hostile tracer. It outlives the soldier that fired it.

var player: PlayerBase
var _shooter: WeakRef
var shooter: Node2D:
	set(value):
		_shooter = weakref(value) if is_instance_valid(value) else null
	get:
		return _shooter.get_ref() as Node2D if _shooter else null
var reflected := false
var attack_feedback := {}
var infantry_lane := false
var overhead := false
var lane_color := Color("#e45643")
var direction := Vector2.LEFT
var damage := 10
var speed := 385.0
var remaining := 1.55
enum Report { RIFLE, HEAVY, MARKSMAN, DRONE, ROTORCRAFT }

const REPORTS := [
	preload("res://art/effects/ng_enemy_rifle.wav"),
	preload("res://art/effects/ng_enemy_heavy.wav"),
	preload("res://art/effects/ng_enemy_marksman.wav"),
	preload("res://art/effects/ng_enemy_drone.wav"),
	preload("res://art/effects/ng_enemy_rotorcraft.wav"),
]
var report := Report.RIFLE
var _travel := 0.0

func _ready() -> void:
	z_index = 4
	var sound := AudioStreamPlayer2D.new()
	sound.stream = REPORTS[report]
	sound.bus = &"Effects"
	sound.volume_db = -6.0 if report == Report.ROTORCRAFT else -4.0
	sound.max_distance = 380.0
	# Vary repeated reports without touching the campaign's gameplay RNG.
	sound.pitch_scale = 0.97 + float(get_instance_id() % 7) * 0.01
	sound.position = position
	sound.finished.connect(sound.queue_free)
	get_parent().add_child(sound)
	sound.play()

func _physics_process(delta: float) -> void:
	remaining -= delta
	if remaining <= 0.0:
		queue_free()
		return
	var motion := direction * speed * delta
	if reflected:
		var source := shooter
		if is_instance_valid(source) and not source.is_queued_for_deletion():
			var target: Vector2 = source.lynx_target_center()
			direction = global_position.direction_to(target)
			motion = direction * speed * delta
			if global_position.distance_to(target) <= motion.length() + 6.0:
				source.reflected_hit(damage)
				queue_free()
				return
		global_position += motion
		_travel += motion.length()
		queue_redraw()
		return
	var ray := PhysicsRayQueryParameters2D.create(global_position, global_position + motion, 64)
	ray.hit_from_inside = true
	var obstacle := get_world_2d().direct_space_state.intersect_ray(ray)
	if not obstacle.is_empty():
		obstacle.collider.apply_damage(1)
		queue_free()
		return
	var caught := player.mirror_intercept(global_position, global_position + motion)
	if caught > 0:
		if caught == 2:
			player.perfect_combat_reflection()
		reflected = true
		direction = -direction
		speed *= 1.45
		remaining = 1.55
		_travel = 0.0
		queue_redraw()
		return
	var center := player.body_shape.global_position
	if infantry_lane and not overhead:
		center.y -= 9.0
	# Lower the top of the hurt area while keeping foot-level shots dangerous.
	if player.crouching:
		center.y += 2.0
	var closest := Geometry2D.get_closest_point_to_segment(center, global_position, global_position + motion)
	if closest.distance_to(center) <= (8.5 if player.crouching else 9.0):
		if player.health.apply_damage(damage):
			attack_feedback["hit"] = true
			player.health.set_invulnerable(0.20)
		elif player.is_evading():
			player.forest_dodge(attack_feedback)
		queue_free()
		return
	var ahead := (center.x - global_position.x) * direction.x
	if not player.crouching and not overhead and ahead >= 0.0 and ahead <= absf(motion.x) and absf(center.y - global_position.y) <= 65.0:
		player.forest_dodge(attack_feedback)
	global_position += motion
	_travel += motion.length()
	queue_redraw()

func _draw() -> void:
	var length := minf(_travel, 24.0 if report in [Report.HEAVY, Report.MARKSMAN, Report.ROTORCRAFT] else 17.0)
	if length < 1.0:
		return
	var color := Color("#f6c34e") if reflected else lane_color
	var core := Color("#fff8df")
	var thickness := 1.4 if report in [Report.HEAVY, Report.ROTORCRAFT] else 0.85
	draw_set_transform(Vector2.ZERO, direction.angle())
	var points := PackedVector2Array([Vector2(-length, 0), Vector2(-length * 0.22, -thickness),
		Vector2.ZERO, Vector2(-length * 0.22, thickness)])
	draw_polygon(points, PackedColorArray([Color(color, 0), color, core, color]))
	draw_line(Vector2(-length * 0.45, 0), Vector2.ZERO, core, 1.0)

static func muzzle_flash(canvas: Node2D, tip: Vector2, forward: Vector2, color: Color, intensity: float, reach: float) -> void:
	var side := forward.orthogonal()
	var width := 1.0 + intensity * 2.6
	var end := tip + forward * reach * sqrt(intensity)
	canvas.draw_circle(tip + forward * 2.0, width + 1.5, Color(color, intensity * 0.22))
	canvas.draw_colored_polygon(PackedVector2Array([tip, tip + forward * 3.0 + side * width,
		end, tip + forward * 3.0 - side * width]), Color(color, intensity))
	canvas.draw_line(tip, tip.lerp(end, 0.7), Color(1, 0.97, 0.84, intensity), 1.0)
