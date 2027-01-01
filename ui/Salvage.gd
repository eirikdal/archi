extends Node2D
## The yard is a view of the journey, including legacy Wide Wing profiles.
const Gear := preload("res://scripts/Gear.gd")
const INK := Color("#0c1426")
const RIM := Color("#859bb2")
const SUN := Color("#ffd36d")

func _draw() -> void:
	if Gear.last_cleared < 0:
		return
	draw_rect(Rect2(7, 43, 105, 2), Color("#070e21bd"))
	draw_rect(Rect2(18, 45, 75, 1), Color("#070e21bd"))
	# Trailer, tow bar and timber sides.
	draw_rect(Rect2(3, 35, 101, 3), INK)
	draw_rect(Rect2(4, 35, 18, 1), RIM)
	draw_rect(Rect2(18, 27, 88, 9), INK)
	draw_rect(Rect2(19, 28, 86, 6), Color("#824937"))
	draw_rect(Rect2(19, 28, 86, 1), Color("#df9861"))
	draw_rect(Rect2(19, 31, 86, 1), Color("#432d32"))
	for x in [21, 46, 72, 101]:
		draw_rect(Rect2(x, 27, 3, 9), INK)
		draw_rect(Rect2(x, 28, 1, 6), RIM)
	for x in [35, 88]:
		var hub := Vector2(x, 38)
		draw_circle(hub, 7, INK)
		draw_circle(hub, 4, Color("#495771"))
		draw_circle(hub, 2, INK)
		draw_rect(Rect2(x - 2, 35, 4, 1), RIM)
		draw_rect(Rect2(x, 37, 1, 1), SUN)
	# The bent edge and its old paint stay clear of every subsequent load.
	for i in 40:
		var y := 10 + floori(pow((i - 19) / 6.0, 2))
		draw_rect(Rect2(23 + i, y, 1, 28 - y), INK)
		draw_rect(Rect2(23 + i, y + 1, 1, 26 - y), Color("#24518c"))
		draw_rect(Rect2(23 + i, y + 1, 1, 2), Color("#5498cf"))
		if i < 22:
			draw_rect(Rect2(23 + i, y + 1, 1, 1), Color("#b4e6fa"))
	draw_circle(Vector2(42, 20), 6, SUN)
	draw_circle(Vector2(45, 18), 6, Color("#24518c"))
	for x in [27, 55]:
		draw_rect(Rect2(x, 21, 3, 3), INK)
		draw_rect(Rect2(x, 21, 2, 2), RIM)
	draw_rect(Rect2(23, 25, 38, 2), Color("#18385e"))
	if Gear.last_cleared >= 1:
		_rotor()
	if Gear.last_cleared >= 2:
		tow_arm(self, Vector2(69, 18))
	farmer(self, Gear.last_cleared >= 1)


static func tow_arm(canvas: Node2D, base: Vector2) -> void:
	var arm := PackedVector2Array([base, base + Vector2(-10,-23), base + Vector2(-49,-23)])
	for width in [8, 5, 2]:
		canvas.draw_polyline(arm, INK if width == 8 else (Color("#bd4928") if width == 5 else SUN), width)
	for pin in arm:
		canvas.draw_circle(pin, 5, INK)
		canvas.draw_circle(pin, 3, RIM)
		canvas.draw_circle(pin, 1, INK)
	var hook := arm[2]
	canvas.draw_line(hook, hook + Vector2(0,10), INK, 3)
	for width in [7, 4]:
		canvas.draw_arc(hook + Vector2(0,15), 6, -PI/2, PI, 12, INK if width == 7 else SUN, width)

func _rotor() -> void:
	for i in 67:
		var y := 19 - i / 4
		draw_rect(Rect2(57 + i, y, 1, 6), INK)
		draw_rect(Rect2(57 + i, y + 1, 1, 3), SUN if i > 60 else RIM)
	draw_rect(Rect2(76, 10, 11, 7), INK)
	draw_rect(Rect2(77, 11, 9, 2), RIM)
	for i in 49:
		var y := 11 + absi(i - 22) / 3
		var fold := (i + y + i / 8) % 12
		draw_rect(Rect2(57 + i, y, 1, 30 - y), INK)
		draw_rect(Rect2(57 + i, y + 1, 1, 27 - y + fold / 4),
			Color("#16305b") if fold < 4 else Color("#276baf"))
		draw_rect(Rect2(57 + i, y + 1, 1, 1), Color("#70bee2"))
		if fold == 4:
			draw_rect(Rect2(57 + i, y + 2, 1, 6), Color("#418ac6"))
	for x in [67, 93]:
		draw_rect(Rect2(x, 18, 2, 14), Color("#543838"))
		draw_rect(Rect2(x, 17, 1, 13), Color("#d9a971"))

static func farmer(canvas: Node2D, rotor: bool, origin := Vector2.ZERO, size := 1) -> void:
	# Mykola keeps one hand on his find. He changes sides to reach the rotor.
	canvas.draw_set_transform(origin + Vector2(114 if rotor else 9, 10), 0, Vector2(-1 if rotor else 1, 1)*size)
	var colors := {"c":"706454", "h":"c7a975", "s":"c57c54", "f":"ffd397",
		"m":"573134", "b":"2b4669", "l":"6184a0", "x":"121a2d"}
	var rows := [
		"    xxxx", "  xxhhhhxx", " xccccccchx", " xcccchhhhhhhh",
		" xmmmmsfffx", " xmssfffxfx", " xmfsfffffffx", "  xssmmmmmmx",
		"  xsmhmmmhmxx", "  xxsfffsxx", " xhhxssxx", "xhccblhhblx",
		"xhccllhhblx", "xhccllllllx", "xhcchhcccchhhxxffx", "xcccchhhhhhhxxfffx",
		" xcccbxxxxxxxxxxx", " xbbblbbblx", " xblbbbbblx", " xbbbbbbbbx",
		" xbbblbbblx", " xbbbbbbblx", " xbbbbxbbbx", " xblbbxbbbx",
		" xblbbxbbbx", " xbbbxxbbbx", " xbbbxxbbbx", " xbbbxxbbbx",
		" xblbxxbblx", " xbbbxxbbbx", " xxxxxxxmxxx", " xmmmx xmmmmx",
		" xmmmmxxmmmmmx", " xxxxxxxxxxxxx"
	]
	for y in rows.size():
		for x in rows[y].length():
			var pixel: String = rows[y][x]
			if pixel != " ":
				canvas.draw_rect(Rect2(x, y, 1, 1), Color(colors[pixel]))
