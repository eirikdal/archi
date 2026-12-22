extends StaticBody2D
## A trail sentry. Jump over it or shoot it before it closes in.

signal defeated

const WAKE_DISTANCE := 215.0
const PATROL_ART := preload("res://art/night/field_army.png")
const ART_SCALE := 0.098
const WALK_FRAMES: Array[Rect2] = [
	Rect2(35, 624, 360, 360), Rect2(435, 624, 270, 360),
	Rect2(800, 624, 340, 360), Rect2(1183, 624, 283, 360),
]
# The crops have unequal widths, so each pose has its own torso and boot anchor.
const WALK_ANCHORS: Array[Vector2] = [
	Vector2(223, 979), Vector2(604, 979),
	Vector2(978, 979), Vector2(1358, 979),
]
const WALK_RATE := 8.0

var player: PlayerBase
var elevated := false
var patrol_radius := 54.0
var _home_x: float
var _cooldown := 0.0
var _flash := 0.0
var _hp := 8
var frost_remaining := 0.0
var _facing := -1.0
var _walking := false
var _walk_clock := 0.0
var _lunge := 0.0

func _ready() -> void:
	_home_x = position.x
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Bullets travel farther than the camera can see. Activate once in view.
	collision_layer = 0
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(15, 28)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position.y = -14
	add_child(collision)
	if elevated:
		player.add_collision_exception_with(self)

func _physics_process(delta: float) -> void:
	if collision_layer == 0:
		if absf(player.position.x - position.x) > WAKE_DISTANCE:
			return
		collision_layer = 2
	frost_remaining = maxf(0.0, frost_remaining - delta)
	if frost_remaining > 0.0:
		queue_redraw()
		return
	_flash = maxf(_flash - delta, 0.0)
	_cooldown = maxf(_cooldown - delta, 0.0)
	_lunge = maxf(_lunge - delta, 0.0)
	_walking = false
	if absf(player.position.x - position.x) < 160.0 and (not elevated or absf(player.position.y - position.y) < 24.0):
		_facing = -1.0 if player.position.x < position.x else 1.0
		if absf(player.position.x - position.x) > 22.0:
			var next_x := clampf(position.x + _facing * 42.0 * delta, _home_x - patrol_radius, _home_x + patrol_radius)
			_walking = not is_equal_approx(next_x, position.x)
			position.x = next_x
			if _walking:
				_walk_clock += delta
		elif absf(player.position.y - (position.y - 7.0)) < 17.0 and _cooldown <= 0.0 and (not elevated or player.position.y <= position.y + 1.0):
			if player.health.apply_damage(10):
				_cooldown = 0.75
				_flash = 0.17
				_lunge = 0.17
	queue_redraw()

func freeze() -> void:
	frost_remaining = 0.9
	queue_redraw()

func apply_damage(amount: int) -> bool:
	if _hp <= 0:
		return false
	_hp -= amount
	_flash = 0.12
	if _hp <= 0:
		defeated.emit()
		queue_free()
	return true

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-_facing, 1))
	var tint := Color.WHITE
	if frost_remaining > 0.0:
		tint = Color("#a0e8ff")
	elif _flash > 0.0:
		tint = Color(1.32, 1.12, 0.85)
	var pose := int(_walk_clock * WALK_RATE) % WALK_FRAMES.size() if _walking else 1
	var lunge := -roundf(_lunge / 0.17 * 4.0)
	var region := WALK_FRAMES[pose]
	var anchor := WALK_ANCHORS[pose]
	var destination := Rect2((region.position - anchor) * ART_SCALE + Vector2(lunge, 0), region.size * ART_SCALE)
	draw_texture_rect_region(PATROL_ART, destination, region, tint)
	if _lunge > 0.08:
		var muzzle := Vector2(destination.position.x + 1.0, (752.0 - anchor.y) * ART_SCALE)
		draw_line(muzzle, muzzle - Vector2(5.0, 0), Color("#ff9b50"), 3.0)
		draw_line(muzzle, muzzle - Vector2(7.0, 0), Color("#fff0b5"), 1.0)
	draw_rect(Rect2(-7, -39, 14, 2), Color("#392e37"))
	draw_rect(Rect2(-7, -39, 14.0 * _hp / 8.0, 2), Color("#f28a57"))
	if frost_remaining > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -4), Vector2(-5, -12),
			Vector2(0, -6), Vector2(6, -14), Vector2(11, -2), Vector2(11, 0), Vector2(-10, 0)]), Color("#4cb8e6"))
		draw_rect(Rect2(-6, -27, 11, 2), Color("#b5f5ff"))
