extends Node2D
## A yard signal powered by returning its test pulse. The winch drops a sealed case.

signal case_released

const MARK_X := -4000.0
const RECEIVER := Vector2(-4075, 20)
const STEP := Vector2(-4140, -14)
const ROOF := Vector2(-4348, -72)
const WINCH := Vector2(-4250, -85)
const CASE_X := -4224.0
const INK := Color("#192036")
const STEEL := Color("#576675")
const TEAL := Color("#73f5d1")
const GOLD := Color("#ffce71")
const PERIOD := 2.0
const SPEED := 145.0
const Supplies := preload("res://scenes/FieldSupplies.gd")

var player: PlayerBase
var powered := false
var released := false
var pulse_active := false
var pulse_reflected := false
var pulse_position := RECEIVER
var _cycle := 0.0
var _missed := false
var _step: CollisionShape2D
var _case: Supplies


func _ready() -> void:
	if not released:
		_case = Supplies.new(Supplies.FREEZE, Rect2(CASE_X - 10, -66, 20, 18))
		_case.set_collectible(false)
		_case.modulate = Color("#a4b8cb")
		_case.z_index = 1
		add_child(_case)
	var body := StaticBody2D.new()
	body.position = STEP + Vector2(0, 3)
	_step = CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(38, 6)
	_step.shape = shape
	_step.one_way_collision = true
	_step.one_way_collision_margin = 2.0
	_step.disabled = not powered
	body.add_child(_step)
	add_child(body)
	if powered and not released:
		add_to_group("lynx_target")
	if released:
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	if powered:
		if absf(player.position.x - WINCH.x) < 300.0:
			_cycle = fmod(_cycle + delta, PERIOD)
			queue_redraw()
		return
	if absf(player.position.x - RECEIVER.x) > 270.0:
		if pulse_active or _cycle > 0.0:
			pulse_active = false
			_missed = false
			_cycle = 0.0
			queue_redraw()
		return
	if pulse_active:
		_move_pulse(delta)
	else:
		_cycle += delta
		if _cycle >= PERIOD:
			pulse_position = RECEIVER
			pulse_active = true
			pulse_reflected = false
			_cycle = 0.0
	queue_redraw()


func _move_pulse(delta: float) -> void:
	var next := pulse_position + Vector2((-1.0 if pulse_reflected else 1.0) * SPEED * delta, 0)
	if not pulse_reflected and player.mirror_intercept(pulse_position, next) > 0:
		pulse_reflected = true
		return
	pulse_position = next
	if pulse_reflected and pulse_position.x <= RECEIVER.x:
		powered = true
		pulse_active = false
		_step.set_deferred("disabled", false)
		add_to_group("lynx_target")
		player.play_pickup(true)
		_cycle = 0.0
	elif not pulse_reflected and pulse_position.x > MARK_X + 45.0:
		pulse_active = false
		_missed = true


func lynx_target_center() -> Vector2:
	return WINCH


func lynx_target_radius() -> float:
	return 14.0


func lynx_strike() -> bool:
	if not powered or released:
		return false
	released = true
	set_physics_process(false)
	remove_from_group("lynx_target")
	_case.hide()
	case_released.emit()
	queue_redraw()
	return true


func stop() -> void:
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	pulse_active = false
	set_physics_process(false)
	queue_redraw()


func _draw() -> void:
	var color := TEAL if powered else STEEL
	var cable := PackedVector2Array([RECEIVER + Vector2(-11, -6), Vector2(-4101, 6),
		Vector2(-4180, 6), Vector2(-4180, -63), WINCH])
	draw_polyline(cable, INK, 4)
	draw_polyline(cable, color, 2)
	var tower := Rect2(RECEIVER + Vector2(-24, -17), Vector2(26, 32))
	draw_rect(tower, INK)
	draw_rect(tower.grow(-3), STEEL)
	draw_rect(Rect2(tower.position + Vector2(2, 2), Vector2(22, 2)), Color("#99888a"))
	for y in range(0, 4):
		draw_rect(Rect2(RECEIVER + Vector2(-20, y * 4 - 9), Vector2(7, 2)), INK)
	var warning := not powered and (pulse_active or _cycle > PERIOD - 0.5)
	draw_circle(RECEIVER + Vector2(-4, 0), 7, INK)
	draw_circle(RECEIVER + Vector2(-4, 0), 5, GOLD if warning else color)
	draw_circle(RECEIVER + Vector2(-4, 0), 2, Color("#ffebbe") if warning else INK)
	draw_rect(Rect2(WINCH - Vector2(12, 13), Vector2(24, 21)), INK)
	draw_circle(WINCH - Vector2(0, 3), 8, STEEL)
	draw_circle(WINCH - Vector2(0, 3), 5, INK)
	draw_arc(WINCH - Vector2(0, 3), 6, -2.3, 0.5 if released else 3.8, 11, TEAL if powered else Color("#a28e79"), 2)
	if powered and not released:
		var travel := _cycle / PERIOD
		var rung := Vector2(STEP.x, lerpf(30, STEP.y, minf(travel * 2, 1.0)))
		if travel < 0.5:
			draw_line(rung - Vector2(7, 0), rung + Vector2(7, 0), TEAL, 2)
		for dx in [18, 25]:
			var tip := WINCH + Vector2(dx - floorf(8 * travel), -3)
			draw_polyline(PackedVector2Array([tip + Vector2(4, -4), tip, tip + Vector2(4, 4)]), TEAL, 2)
	if powered:
		draw_rect(Rect2(STEP - Vector2(19, 1), Vector2(38, 4)), INK)
		draw_line(STEP - Vector2(18, 0), STEP + Vector2(18, 0), TEAL, 2)
		for x in [STEP.x - 7, STEP.x + 7]:
			draw_line(Vector2(x, STEP.y), Vector2(x, 34), STEEL, 2)
		for y in range(int(STEP.y) + 6, 34, 7):
			draw_line(Vector2(STEP.x - 7, y), Vector2(STEP.x + 7, y), color)
	if not released:
		draw_line(WINCH, Vector2(CASE_X, -57), INK, 2)
	if not powered:
		for i in 3:
			var point := Vector2(MARK_X + 10 - i * 8, 32)
			draw_polyline(PackedVector2Array([point + Vector2(4, -5), point - Vector2(0, 2), point + Vector2(4, 1)]), GOLD, 2)
		if _missed and not pulse_active and _cycle < 0.85:
			# Show a faint return path between attempts.
			var mirror := Vector2(MARK_X - 14, RECEIVER.y)
			var progress := _cycle / 0.85
			var ghost := Color(TEAL, 0.75 * sin(PI * progress))
			draw_arc(mirror + Vector2(10, 0), 10, PI - 1.1, PI + 1.1, 10, ghost, 2)
			var glint := mirror.lerp(RECEIVER, progress)
			draw_line(glint, glint + Vector2(8, 0), ghost, 2)
		if warning and not pulse_active:
			for x in range(int(RECEIVER.x) + 10, int(MARK_X) - 8, 11):
				draw_line(Vector2(x, RECEIVER.y), Vector2(x + 6, RECEIVER.y), GOLD)
	if pulse_active:
		var trail := Vector2(10 if pulse_reflected else -10, 0)
		var light := TEAL if pulse_reflected else GOLD
		draw_circle(pulse_position, 7, Color(light, 0.25))
		draw_line(pulse_position, pulse_position + trail, light, 3)
		draw_circle(pulse_position, 3, light)
