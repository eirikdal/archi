extends Control
## Loops a simplified, time-scaled demonstration of the highlighted attachment.

const SOVA := preload("res://art/night/sova.png")
const RYS := preload("res://art/night/rys.png")
const Infantry := preload("res://scenes/enemies/InfantryArt.gd")
const TEAL := Color("#6fe6d7")
const GOLD := Color("#ffd17b")
const MUTED := Color("#59687e")
const ORANGE := Color("#ee9470")

var hero := "Sova"
var attachment := "standard"
var _clock := 0.0
var _follow_up := true

func show_attachment(id: String) -> void:
	if attachment != id:
		attachment = id
		_clock = 0.0
		_follow_up = true
		queue_redraw()

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_clock += delta
		if _clock >= 2.8:
			_clock -= 2.8
			_follow_up = not _follow_up
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101826"))
	var floor_y := size.y - 19.0
	draw_line(Vector2(6, floor_y), Vector2(size.x - 6, floor_y), MUTED, 1.0)
	for i in range(12, int(size.x), 22):
		draw_line(Vector2(i, floor_y + 1.0), Vector2(i + 7.0, floor_y + 7.0), Color("#263347"), 1.0)
	if hero == "Sova":
		_draw_mirror(floor_y)
	else:
		_draw_dash(floor_y)

func _draw_hero(sheet: Texture2D, x: float, floor_y: float, tint: Color = Color.WHITE) -> void:
	var destination := Rect2(x - 23.0, floor_y - 49.0, 51.0, 49.0)
	draw_texture_rect_region(sheet, destination, Rect2(0, 0, 314, 304), tint)

func _draw_mirror(floor_y: float) -> void:
	var origin := Vector2(size.x * 0.28, floor_y - 26.0)
	var duration := 1.2
	var perfect := 0.25
	var angle := 0.85
	if attachment == "wide":
		duration = 0.9
		angle = 1.36
	elif attachment == "tuned":
		duration = 0.85
		perfect = 0.4
	var age := _clock - 0.42
	_draw_hero(SOVA, origin.x, floor_y)
	var fold := attachment == "tuned" and _follow_up
	if fold and age > 0.5:
		duration = 0.5
		var target := Vector2(size.x - 38, floor_y - 15)
		var aim := age - duration
		if aim < 0.8:
			draw_texture_rect_region(Infantry.PATROL_ART, Rect2(target - Vector2(15, 16), Vector2(31, 31)), Infantry.WALK_FRAMES[0])
			draw_arc(target, maxf(8, 22 - aim * 32), 0, TAU, 24, GOLD if aim >= 0.44 else TEAL, 2)
		elif aim < 0.98:
			draw_line(origin + Vector2(20, 4), target, GOLD, 2)
	if age >= 0.0 and age <= duration:
		draw_texture_rect_region(Weapon.GEAR, Rect2(origin + Vector2(9, -14), Vector2(18, 33)), PlayerBase.GUARD_REGION)
		draw_arc(origin + Vector2(4, 0), 27.0, -angle, angle, 24, GOLD if age <= perfect else TEAL, 1.5, true)
	var catch_age := 0.32
	var projectile_start := Vector2(size.x - 8.0, origin.y - 21.0)
	var hit := origin + Vector2(29, -10)
	var t := (_clock - 0.15) / (0.27 + catch_age)
	if t >= 0.0 and t <= 1.0:
		var p := projectile_start.lerp(hit, t)
		draw_line(p, p + Vector2(12.0, -3.0), ORANGE, 3.0)
	elif t > 1.0 and t <= 2.0:
		var p := hit.lerp(projectile_start, t - 1.0)
		draw_line(p, p + Vector2(-12.0, 3.0), GOLD if catch_age <= perfect else TEAL, 3.0)
	var steep := origin + Vector2(10, -34)
	var s := (_clock - 0.52) / 0.50
	if s >= 0.0 and s <= 1.0:
		var p := Vector2(size.x * 0.62, 5).lerp(steep, s)
		draw_line(p, p + Vector2(6, -8), ORANGE, 2.0)
	elif s > 1.0 and s <= 1.55:
		var end := Vector2(size.x * 0.62, 5) if attachment == "wide" else origin + Vector2(-17, 5)
		var p := steep.lerp(end, (s - 1.0) / 0.55)
		draw_line(p, p + Vector2(-6, 8), TEAL if attachment == "wide" else ORANGE, 2.0)
	_draw_timing(duration, perfect, age)

func _draw_dash(floor_y: float) -> void:
	var start := 28.0
	var reach := size.x - 29.0
	var midpoint := lerpf(start, reach, 0.48)
	var stop := midpoint if attachment == "brakes" else reach
	var progress := clampf((_clock - 0.55) / 0.53, 0.0, 1.0)
	var x := minf(lerpf(start, reach, progress), stop)
	var stopped := attachment == "brakes" and x >= stop
	var tag := stopped and _follow_up
	for i in range(3):
		var target_x := lerpf(midpoint - 10.0, reach - 15.0, float(i) / 2.0)
		var struck := target_x <= x or tag or (stopped and absf(target_x - stop) <= 32.0)
		if not struck:
			draw_texture_rect_region(Infantry.PATROL_ART, Rect2(target_x - 15, floor_y - 31, 31, 31), Infantry.WALK_FRAMES[0])
	if progress > 0.0 and x < stop:
		for i in range(3):
			var trail := Vector2(x - 9.0, floor_y - 14.0 - i * 8.0)
			draw_line(trail, Vector2(maxf(start, trail.x - 34), trail.y + 5), TEAL, 2.0, true)
	if tag:
		_draw_hero(SOVA, x, floor_y)
		if _clock < 1.16:
			draw_line(Vector2(x + 18, floor_y - 19), Vector2(reach, floor_y - 19), GOLD, 3)
		draw_line(Vector2(x - 18, floor_y), Vector2(x - 6, floor_y - 4), GOLD, 2)
		draw_line(Vector2(x - 12, floor_y + 3), Vector2(x, floor_y - 1), GOLD, 2)
	else:
		_draw_hero(RYS, x, floor_y)
	if stopped and not tag:
		var wave := clampf((_clock - 0.80) / 0.45, 0.0, 1.0)
		draw_arc(Vector2(stop + 2, floor_y - 19), 7.0 + wave * 27.0, 0, TAU, 28, Color(TEAL, 1.0 - wave), 3.0, true)
	draw_line(Vector2(start, floor_y + 6), Vector2(reach, floor_y + 6), MUTED, 3.0)
	draw_line(Vector2(start, floor_y + 6), Vector2(stop, floor_y + 6), TEAL, 3.0)
	draw_circle(Vector2(x, floor_y + 6), 3.0, GOLD)

func _draw_timing(duration: float, perfect: float, age: float) -> void:
	var width := size.x - 16.0
	var scale := width / 1.2
	var y := size.y - 8.0
	draw_line(Vector2(8, y), Vector2(8 + width, y), MUTED, 4.0)
	draw_line(Vector2(8, y), Vector2(8 + duration * scale, y), TEAL, 4.0)
	draw_line(Vector2(8, y), Vector2(8 + perfect * scale, y), GOLD, 4.0)
	if age >= 0.0 and age <= 1.2:
		draw_circle(Vector2(8 + age * scale, y), 3.0, Color.WHITE)
