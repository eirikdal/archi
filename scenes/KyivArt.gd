extends RefCounted
## Static street furniture is batched once. The distant city moves with the camera.
const CITY := preload("res://art/night/kyiv_dawn.png")
const INK := Color("#181e32")
const STEEL := Color("#42465b")
const LIP := Color("#9a8990")
const TRACK_START := 2430
const TRACK_END := 4870

static func panorama(canvas: CanvasItem, distance: float) -> void:
	var rail := smoothstep(TRACK_START - 150, TRACK_START + 150, distance)
	var station := smoothstep(TRACK_END - 150, TRACK_END + 150, distance)
	canvas.draw_rect(Rect2(0, 224, 512, 64), INK)
	var height := floorf(CITY.get_height() / 3.0)
	for district in 3:
		var opacity: float = [1.0, rail, station][district]
		if opacity == 0 or (district == 0 and rail == 1) or (district == 1 and station == 1):
			continue
		var progress := clampf((distance - district * 2450 + 200) / 2880.0, 0.0, 1.0)
		var left := roundf(lerpf(-208, 0, progress))
		var source := Rect2(0, district * height + 1, CITY.get_width(), height - 2)
		canvas.draw_texture_rect_region(CITY, Rect2(left, 0, 720, 229), source, Color(0.90, 0.94, 1, opacity))

static func paint(canvas: CanvasItem, stop_x: float) -> void:
	var start := int(stop_x) - 640
	canvas.draw_rect(Rect2(start, 35, 640 - start, 160), INK)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1804
	for x in range(start, 620, 64):
		var rail := -x > TRACK_START and -x < TRACK_END
		var curb := Color("#514858") if rail else Color("#515467")
		canvas.draw_rect(Rect2(x, 35, 64, 4), curb)
		canvas.draw_rect(Rect2(x, 35, 63, 1), LIP)
		canvas.draw_rect(Rect2(x, 40, 63, 7), Color("#303244"))
		canvas.draw_rect(Rect2(x, 48, 63, 16), Color("#24283a"))
		canvas.draw_rect(Rect2(x + 2, 49, 59, 1), Color("#36394a"))
		for j in 9:
			canvas.draw_rect(Rect2(x + rng.randi_range(0, 54), rng.randi_range(41, 62), rng.randi_range(2, 9), 1), INK)
		if rail:
			for dx in range(0, 64, 16):
				canvas.draw_rect(Rect2(x + dx, 38, 9, 6), Color("#644b4a"))
				canvas.draw_rect(Rect2(x + dx, 38, 9, 1), Color("#b48165"))
			canvas.draw_rect(Rect2(x, 39, 64, 2), Color("#383448"))
		elif x % 128 == start % 128:
			canvas.draw_rect(Rect2(x, 36, 25, 2), Color("#d4ab6e"))
		else:
			for dx in range(6, 24, 3):
				canvas.draw_rect(Rect2(x + dx, 42, 2, 4), INK)
	for x in range(-281, int(stop_x) + 180, -436):
		_lamp(canvas, x)
	for x in [-2440, -4850]:
		_gantry(canvas, x)


static func _lamp(canvas: CanvasItem, x: int) -> void:
	var base := Vector2(x, 35)
	canvas.draw_line(base, base + Vector2(0, -91), INK, 3)
	canvas.draw_line(base + Vector2(-1, -10), base + Vector2(-1, -89), STEEL)
	canvas.draw_polyline(PackedVector2Array([base + Vector2(0,-87), base + Vector2(-9,-95), base + Vector2(-30,-95)]), INK, 2)
	canvas.draw_rect(Rect2(x - 36, -61, 16, 4), INK)
	canvas.draw_rect(Rect2(x - 34, -58, 12, 2), Color("#ffd896"))
	canvas.draw_circle(Vector2(x - 28, -57), 9, Color("#ffb75416"))
	canvas.draw_rect(Rect2(x - 3, 23, 6, 12), INK)
	canvas.draw_rect(Rect2(x - 1, 4, 3, 4), Color("#426390"))
	canvas.draw_rect(Rect2(x - 1, 8, 3, 3), Color("#d7ad60"))

static func _gantry(canvas: CanvasItem, x: int) -> void:
	for side in [-1, 1]:
		var post: int = x + side * 82
		canvas.draw_rect(Rect2(post, -150, 8, 185), INK)
		canvas.draw_rect(Rect2(post + 1, -150, 2, 184), STEEL)
		for y in range(-140, 32, 16):
			canvas.draw_rect(Rect2(post - 1, y, 10, 2), Color("#353448"))
	canvas.draw_rect(Rect2(x - 86, -150, 180, 14), INK)
	for dx in range(-80, 88, 12):
		canvas.draw_line(Vector2(x + dx, -137), Vector2(x + dx + 9, -149), STEEL, 3)
	canvas.draw_rect(Rect2(x - 18, -139, 44, 17), INK)
	for dx in [-10, 1, 12]:
		canvas.draw_polyline(PackedVector2Array([Vector2(x + dx + 5,-135), Vector2(x + dx,-131), Vector2(x + dx + 5,-127)]), Color("#dea45d"), 2)

## Walkable edges are outlined in pale steel. The dark pillars are pass-through.
static func deck(canvas: CanvasItem, surface: Vector2, shop: bool = false) -> void:
	var h := 35.0 - surface.y
	canvas.draw_set_transform(surface)
	if shop:
		canvas.draw_rect(Rect2(3, 4, 154, h - 4), Color("#2a3040"))
		for i in 4:
			var x := 8 + i * 37
			canvas.draw_rect(Rect2(x, 10, 31, h - 11), INK)
			for y in range(12, int(h) - 2, 4):
				canvas.draw_rect(Rect2(x + 1, y, 29, 3), Color("#393c4d"))
			canvas.draw_rect(Rect2(x + 2, 12, 27, 6), Color("#655056"))
			canvas.draw_rect(Rect2(x + 3, 12, 14, 5), Color("#956753"))
			for bar in [8, 17, 24]:
				canvas.draw_rect(Rect2(x + bar, 12, 1, 6), INK)
	else:
		canvas.draw_rect(Rect2(3, -13, 154, 1), STEEL)
		for x in range(3, 158, 17):
			canvas.draw_rect(Rect2(x, -13, 1, 13), STEEL)
		for x in [12, 144]:
			canvas.draw_rect(Rect2(x, 6, 5, h - 6), INK)
			canvas.draw_rect(Rect2(x + 1, 6, 1, h - 6), STEEL)
			canvas.draw_line(Vector2(x + 2, 25), Vector2(x + (21 if x < 80 else -17), 6), INK, 3)
			canvas.draw_rect(Rect2(x - 2, h - 5, 9, 5), STEEL)
	canvas.draw_rect(Rect2(0, 0, 160, 7), INK)
	canvas.draw_rect(Rect2(1, 1, 158, 4), STEEL)
	canvas.draw_rect(Rect2(0, 0, 160, 1), Color("#ddad7c"))
	for x in range(4, 160, 12):
		canvas.draw_rect(Rect2(x, 2, 2, 2), INK)
	for x in [2, 146]:
		canvas.draw_rect(Rect2(x, 0, 12, 2), Color("#91b4af"))
	canvas.draw_set_transform(Vector2.ZERO)
