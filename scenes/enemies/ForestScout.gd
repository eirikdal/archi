extends StaticBody2D
## A trail sentry. Jump over it or shoot it before it closes in.

signal defeated

const WAKE_DISTANCE := 215.0

var player: PlayerBase
var _home_x: float
var _cooldown := 0.0
var _flash := 0.0
var _clock := 0.0
var _hp := 8
var frost_remaining := 0.0
var _facing := -1.0

func _ready() -> void:
	_home_x = position.x
	# Bullets travel farther than the camera can see. Activate once in view.
	collision_layer = 0
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(15, 28)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position.y = -14
	add_child(collision)

func _physics_process(delta: float) -> void:
	if collision_layer == 0:
		if absf(player.position.x - position.x) > WAKE_DISTANCE:
			return
		collision_layer = 2
	frost_remaining = maxf(0.0, frost_remaining - delta)
	if frost_remaining > 0.0:
		queue_redraw()
		return
	_clock += delta
	_flash = maxf(_flash - delta, 0.0)
	_cooldown = maxf(_cooldown - delta, 0.0)
	if absf(player.position.x - position.x) < 160.0:
		_facing = -1.0 if player.position.x < position.x else 1.0
		if absf(player.position.x - position.x) > 22.0:
			position.x = clampf(position.x + _facing * 42.0 * delta, _home_x - 54.0, _home_x + 54.0)
		elif absf(player.position.y - 28.0) < 17.0 and _cooldown <= 0.0:
			if player.health.apply_damage(10):
				_cooldown = 0.75
				_flash = 0.17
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
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_facing, 1))
	var body := Color("#96715b") if _flash <= 0.0 else Color("#f5c67e")
	var gait := roundf(sin(_clock * 17.0) * 2.0)
	draw_rect(Rect2(-8, -23, 16, 17), Color("#17172b"))
	draw_rect(Rect2(-7, -22, 14, 15), Color("#402e3a"))
	draw_rect(Rect2(-5, -21, 10, 12), body)
	draw_rect(Rect2(-7, -20, 3, 10), Color("#b4513c"))
	draw_rect(Rect2(-4, -12, 10, 2), Color("#472e33"))
	draw_rect(Rect2(-2, -12, 3, 2), Color("#e8aa63"))
	draw_rect(Rect2(-8, -29, 16, 10), Color("#17172b"))
	draw_rect(Rect2(-7, -28, 13, 8), Color("#4c5663"))
	draw_rect(Rect2(-5, -30, 9, 3), Color("#879299"))
	draw_rect(Rect2(-5, -30, 7, 1), Color("#d4d5bf"))
	draw_rect(Rect2(-2, -26, 10, 5), Color("#201725"))
	draw_rect(Rect2(0, -25, 7, 2), Color("#ff7040"))
	draw_rect(Rect2(4, -25, 2, 1), Color("#ffe988"))
	draw_rect(Rect2(-7, -21, 9, 2), Color("#d45632"))
	draw_rect(Rect2(3, -19, 13, 6), Color("#282338"))
	draw_rect(Rect2(4, -18, 11, 4), Color("#b59d7e"))
	draw_rect(Rect2(0, -17, 6, 4), Color("#614043"))
	draw_rect(Rect2(0, -17, 6, 1), Color("#bf8359"))
	draw_rect(Rect2(11, -17, 5, 2), Color("#4b4652"))
	for side in [-1, 1]:
		var boot_x: float = side * 4.0 + gait * side - 2.0
		var lift := maxf(0.0, side * gait)
		draw_rect(Rect2(boot_x, -8, 5, 8 - lift), Color("#16172b"))
		draw_rect(Rect2(boot_x, -3 - lift, 7, 3), Color("#3f3540"))
		draw_rect(Rect2(boot_x, -3 - lift, 6, 1), Color("#9e7960"))
	draw_rect(Rect2(-7, -35, 14, 2), Color("#392e37"))
	draw_rect(Rect2(-7, -35, 14.0 * _hp / 8.0, 2), Color("#f28a57"))
	if frost_remaining > 0.0:
		draw_rect(Rect2(-9, -30, 2, 25), Color("#89e8fc"))
		draw_rect(Rect2(6, -28, 3, 24), Color("#89e8fc"))
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -4), Vector2(-5, -12),
			Vector2(0, -6), Vector2(6, -14), Vector2(11, -2), Vector2(11, 0), Vector2(-10, 0)]), Color("#4cb8e6"))
		draw_rect(Rect2(-6, -27, 11, 5), Color("#b5f5ff"))
