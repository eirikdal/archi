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
var visual_offset_y := 0.0
const REPORT := preload("res://art/effects/ng_hostile.wav")

func _ready() -> void:
	z_index = 4
	var sound := AudioStreamPlayer2D.new()
	sound.stream = REPORT
	sound.bus = &"Effects"
	sound.volume_db = -2.5
	sound.pitch_scale = 0.80 if damage == 14 else 1.12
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
		queue_redraw()
		return
	var caught := player.mirror_intercept(global_position, global_position + motion)
	if caught > 0:
		if caught == 2:
			player.perfect_combat_reflection()
		reflected = true
		direction = -direction
		speed *= 1.45
		remaining = 1.55
		visual_offset_y = 0.0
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
	if visual_offset_y != 0.0:
		visual_offset_y = move_toward(visual_offset_y, 0.0, speed * delta * 0.24)
		queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(0.0, visual_offset_y))
	draw_line(-direction * 11.0, Vector2.ZERO, Color("#f6c34e") if reflected else lane_color, 3.0)
	draw_line(-direction * 7.0, Vector2.ZERO, Color("#fff8df") if reflected else Color("#fff1af"), 1.0)
