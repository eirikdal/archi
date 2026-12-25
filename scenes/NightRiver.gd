extends Node2D
## Fixed-height panorama. Each horizontal strip wraps at its own speed.
const SKY := preload("res://art/night/sky.png")
const CLOUDS := preload("res://art/night/clouds.png")
const PEAKS := preload("res://art/night/peaks.png")
const RIDGES := preload("res://art/night/ridges.png")
const TOWN := preload("res://art/night/village.png")
const PINES := preload("res://art/night/pines.png")

var _clock := 0.0
var _scroll := 0.0
var dawn := false

func _process(delta: float) -> void:
	_clock += delta
	var camera := get_viewport().get_camera_2d()
	if camera:
		_scroll = camera.get_screen_center_position().x
	queue_redraw()

func _strip(texture: Texture2D, travel: float) -> void:
	var width := texture.get_width()
	var x := -posmod(roundi(travel), width)
	var tint := Color("#ffcca5") if dawn else Color.WHITE
	draw_texture(texture, Vector2(x, 0), tint)
	if x + width < SKY.get_width():
		draw_texture(texture, Vector2(x + width, 0), tint)

func _draw() -> void:
	if dawn:
		for y in range(0, 288, 3):
			var sky := Color("#595397").lerp(Color("#ff9a78"), smoothstep(0, 130, y))
			draw_rect(Rect2(0, y, 512, 3), sky.lerp(Color("#ffda90"), smoothstep(100, 168, y)))
		for radius in [55, 41, 32, 25]:
			draw_circle(Vector2(139, 114), radius, Color("#ffe7aa") if radius == 25 else Color("#ffcb6e32"))
	else:
		draw_texture(SKY, Vector2.ZERO)
	for i in (0 if dawn else 32):
		var star := Vector2((i * 53 + 70) % 512, (i * 71 + 24) % 90)
		var glow := 0.45 + 0.4 * sin(_clock * 1.7 + i * 4.0)
		draw_rect(Rect2(star, Vector2.ONE), Color(1.0, 0.98, 0.8, glow))
	_strip(CLOUDS, _scroll * 0.03 + _clock * 1.8)
	_strip(PEAKS, _scroll * 0.08)
	_strip(RIDGES, _scroll * 0.16)
	_strip(TOWN, _scroll * 0.29)
	# Short glints on the water follow the moon rather than the shore.
	for i in 65:
		var flicker := sin(_clock * 2.0 + i * 5.61)
		var pos := Vector2(342 + (i * 31) % 59 - 29 + roundf(3 * flicker), 184 + (i * 17) % 29)
		draw_rect(Rect2(pos, Vector2(1 + i % 7, 1)), Color(1.0, 0.86, 0.65, 0.3 + flicker * 0.27))
	_strip(PINES, _scroll * 0.62)
	if dawn:
		draw_rect(Rect2(0, 0, 512, 288), Color("#ff96502c"))
		return
	for i in 38:
		var x := fposmod(i * 97.0 - _scroll * 0.73 + _clock * 3.0, 512)
		var y := 212.0 - (i * 19) % 44 + 4.0 * sin(_clock + i)
		var pos := Vector2(x, y).round()
		var glow := pow(0.5 + 0.5 * sin(_clock * 1.25 + i * 9.1), 2)
		draw_rect(Rect2(pos - Vector2.ONE, Vector2(3, 3)), Color(1.0, 0.65, 0.2, glow * 0.13))
		draw_rect(Rect2(pos, Vector2.ONE), Color(1.0, 0.88, 0.45, glow))
