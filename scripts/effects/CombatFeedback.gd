extends Node2D
## Short-lived directional pixel effects, independent of the actor that spawned them.

var kind := "hit"
var direction := Vector2.RIGHT
var age := 0.0
var duration := 0.26

static func burst(source: Node2D, at: Vector2, incoming: Vector2, style: String) -> void:
	var effect := new()
	effect.kind = style
	effect.direction = incoming.normalized()
	effect.duration = 0.55 if style == "death" else (0.34 if style in ["dodge", "claw", "wing", "feather", "claw_snap", "brake"] else 0.23)
	effect.position = at
	source.get_tree().current_scene.add_child(effect)

func _ready() -> void:
	add_to_group("combat_feedback")
	z_index = 7

func _physics_process(delta: float) -> void:
	age += delta
	if age >= duration:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var fade := 1.0 - age / duration
	var color := Color("#f6bf77")
	match kind:
		"armor": color = Color("#fff7bf")
		"hit": color = Color("#ff8967")
		"death": color = Color("#edac65")
		"dodge", "claw", "claw_snap", "brake": color = Color("#72e1de")
		"wing", "feather": color = Color("#ffd275")
	color.a = fade
	if kind == "brake":
		var reach := 8.0 + (1.0 - fade) * 45.0
		draw_arc(Vector2.ZERO, reach, 0.0, TAU, 32, color, 2.0)
		draw_arc(Vector2.ZERO, reach * 0.8, 0.0, TAU, 32, color, 1.0)
		return
	if kind == "dodge":
		draw_arc(Vector2.ZERO, 11.0 + age * 45.0, 0.0, TAU, 24, color, 1.5)
		return
	if kind == "claw":
		for index in 3:
			var start := Vector2(-direction.x * (8.0 + age * 34.0), -9.0 + index * 7.0)
			draw_line(start, start + Vector2(direction.x * 17.0, -5.0), color, 2.0)
		return
	if kind == "wing":
		for index in [-2, -1, 0, 1, 2]:
			var ray := direction.rotated(index * 0.16)
			draw_line(ray * (3.0 + age * 45.0), ray * (15.0 + age * 65.0), color, 2.0)
		return
	if kind == "feather":
		var travel := direction * age * 42.0
		var tip := travel + Vector2(direction.x * 3.0, -11.0)
		var root := travel + Vector2(-direction.x * 5.0, 9.0)
		draw_line(root, tip, color, 1.5)
		for i in 4:
			var base := root.lerp(tip, float(i + 1) / 5.0)
			draw_line(base + Vector2(-5.0, -3.0), base, color, 2.0)
			draw_line(base + Vector2(5.0, -5.0), base, color, 2.0)
		return
	if kind == "claw_snap":
		var reach := 18.0 * fade + 4.0
		for i in 3:
			var y := -8.0 + i * 7.0
			draw_line(Vector2(-reach, y + 4), Vector2(0, y), color, 2.0)
			draw_line(Vector2(reach, y - 4), Vector2(0, y), color, 2.0)
		return
	var count := 13 if kind == "death" else (8 if kind == "armor" else 6)
	if age < 0.07:
		draw_rect(Rect2(-2, -2, 4, 4), Color("#fff2d4"))
	for index in count:
		var angle := float(index) / maxf(1.0, count - 1) * 2.2 - 1.1
		var ray := direction.rotated(angle)
		if kind == "armor":
			ray = -ray
		elif kind == "death":
			ray = Vector2.RIGHT.rotated(index * TAU / count)
		var speed := 55.0 + (index % 4) * 19.0
		var offset := ray * age * speed
		if kind == "death":
			offset.y += age * age * 120.0
			draw_rect(Rect2(offset.round(), Vector2(3, 2)), color)
		else:
			draw_line(offset, offset + ray * (3.0 + index % 3), color, 1.5)
