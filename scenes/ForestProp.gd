extends StaticBody2D
## Optional forest targets. Only the barricade intercepts ordinary fire.

enum Kind { CARGO, POWER, COVER }
const Supplies := preload("res://scenes/FieldSupplies.gd")
const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
const DROP_TIME := 0.32
const ARC_RANGE := 125.0
const AMBER := Color("#ffcb59")
const TEAL := Color("#65ffda")
const INK := Color("#141928")

var kind: Kind
var integrity := 3
var _clock := 0.0
var _fall := 0.0
var _arc := 0.0
var _ends: Array[Vector2] = []
var _crate: Sprite2D
var _sound := AudioStreamPlayer2D.new()

func _init(type: Kind, x: float) -> void:
	kind = type
	position = Vector2(x, -58 if kind == Kind.CARGO else 20)
	collision_mask = 0
	collision_layer = 32
	z_index = 1
	add_to_group("claw_target")
	_sound.bus = &"Effects"
	_sound.max_distance = 355
	add_child(_sound)
	if kind == Kind.POWER:
		# A claw target only. Leave rifle fire and sight lines clear.
		return
	var shape := RectangleShape2D.new()
	if kind == Kind.CARGO:
		shape.size = Vector2(12, 10)
		_crate = Supplies.new(Supplies.CRATE, Rect2(-16, 10, 32, 30))
		_crate.show_behind_parent = true
		add_child(_crate)
	else:
		collision_layer = 2 | 64
		shape.size = Vector2(22, 30)
	var hitbox := CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)

func weak_point_open() -> bool:
	return kind != Kind.POWER

func weak_point() -> Vector2:
	return global_position

func lynx_target_center() -> Vector2:
	return global_position

func apply_damage(amount: int) -> bool:
	if collision_layer == 0:
		return false
	Feedback.burst(self, global_position, Vector2.UP, "armor")
	_sound.stream = preload("res://art/effects/ng_armor.wav")
	_sound.play()
	if kind == Kind.COVER:
		integrity -= 3 if amount >= 8 else 1
		if integrity > 0:
			return true
	elif kind == Kind.CARGO and amount < 8:
		return false
	collision_layer = 0
	match kind:
		Kind.CARGO:
			_fall = DROP_TIME
		Kind.POWER:
			_arc = 0.42
			_sound.stream = preload("res://art/effects/ng_freeze.wav")
			_sound.play()
			for unit: Node2D in get_tree().get_nodes_in_group("infantry"):
				if unit.collision_layer and not unit.is_queued_for_deletion() and global_position.distance_to(unit.lynx_target_center()) <= ARC_RANGE:
					_ends.append(to_local(unit.lynx_target_center()))
					unit.crossfire_freeze()
		Kind.COVER:
			_smash()
	return true

func _smash() -> void:
	_sound.stream = preload("res://art/effects/ng_shield_break.wav")
	_sound.play()
	Feedback.burst(self, global_position, Vector2.UP, "death")

func _physics_process(delta: float) -> void:
	_clock += delta
	_arc = maxf(0, _arc - delta)
	if _fall > 0:
		_fall = maxf(0, _fall - delta)
		position.y = -58 + 53 * pow(1 - _fall / DROP_TIME, 2)
		if _fall == 0:
			_crate.hide()
			position.y = 20
			_smash()
			for unit: Node2D in get_tree().get_nodes_in_group("infantry"):
				if unit.collision_layer and not unit.is_queued_for_deletion() and global_position.distance_to(unit.lynx_target_center()) <= 38:
					unit.lynx_strike()
	queue_redraw()
	if collision_layer == 0 and _fall == 0 and _arc == 0:
		set_physics_process(false)

func _draw() -> void:
	var pulse := 0.65 + 0.35 * sin(6 * _clock)
	var gold := AMBER.lerp(Color.WHITE, pulse * 0.6)
	if collision_layer == 0 and _fall == 0:
		draw_rect(Rect2(-13, 11, 26, 4), INK)
		draw_rect(Rect2(-8, 9, 6, 4), Color("#72604c"))
		draw_rect(Rect2(3, 10, 8, 2), Color("#867969"))
		for end in _ends:
			if _arc > 0:
				var mid := end * 0.5 + Vector2(0, sin(_clock * 95) * 11)
				draw_polyline(PackedVector2Array([Vector2.ZERO, mid, mid + Vector2(-4, -7), end]), Color(TEAL, _arc * 2.3), 2)
		return
	match kind:
		Kind.CARGO:
			if _fall == 0:
				draw_rect(Rect2(-2, -170, 4, 170), INK)
				draw_rect(Rect2(0, -170, 1, 170), Color("#817865"))
				draw_rect(Rect2(-7, -5, 14, 10), INK)
				draw_rect(Rect2(-5, -3, 10, 6), gold)
				draw_rect(Rect2(-2, -2, 4, 4), INK)
			# Cover the supplies sheet's medical decal with a drop stencil.
			draw_rect(Rect2(-7, 18, 14, 15), INK)
			for side in [-1, 1]:
				draw_line(Vector2(side * 5, 23), Vector2(0, 28), gold, 2)
				draw_line(Vector2.ZERO, Vector2(side * 12, 11), INK, 2)
				var y := 42 + floorf(fmod(_clock * 11, 5))
				if _fall == 0:
					draw_line(Vector2(side * 5, y), Vector2(0, y + 4), gold, 2)
				draw_rect(Rect2(side * 32 - 4, 33 - position.y, 8, 2), AMBER)
		Kind.POWER:
			draw_rect(Rect2(-11, -13, 22, 28), INK)
			draw_rect(Rect2(-9, -11, 18, 24), Color("#425562"))
			draw_rect(Rect2(-8, -10, 16, 2), Color("#99aeb3"))
			draw_rect(Rect2(-7, -6, 14, 15), INK)
			for x in [-4, 0, 4]:
				draw_line(Vector2(x + 1, -4), Vector2(x - 2, 6), TEAL.lerp(Color.WHITE, pulse), 2)
			draw_polyline(PackedVector2Array([Vector2(-4,-13), Vector2(2,-17), Vector2(-2,-19), Vector2(4,-24)]), Color(TEAL, pulse), 2)
		Kind.COVER:
			draw_rect(Rect2(-12, -15, 24, 30), INK)
			for i in 3:
				var y := 5 - i * 10
				draw_rect(Rect2(-10, y + 1, 20, 8), Color("#795338") if i < integrity else Color("#392c29"))
				draw_rect(Rect2(-10, y + 1, 20, 1), Color("#c69362"))
				if i < integrity:
					draw_line(Vector2(-5, y + 7), Vector2(0, y + 2), gold, 2)
					draw_line(Vector2(2, y + 7), Vector2(7, y + 2), gold, 2)
				else:
					draw_polyline(PackedVector2Array([Vector2(2,y), Vector2(-3,y+4), Vector2(1,y+9)]), INK, 2)
