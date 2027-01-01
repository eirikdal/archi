extends Node2D
## Small side-on sets for the Lviv story. All coordinates are stage pixels.
const Poltava := preload("res://scenes/PoltavaStory.gd")
const Rooftop := preload("res://art/night/rooftop.png")
const Props := preload("res://art/night/table.png")
const Hall := preload("res://art/night/residence.png")
const Cast := preload("res://art/night/ministry.png")
const Crew := preload("res://scenes/Player.tscn")
const River := preload("res://scenes/NightRiver.gd")
const Village := preload("res://scenes/Village.gd")
const WAITER_STRIDE := Rect2(1164, 12, 304, 482)
const END := 1536
# Stage pixels, measured from the floor. Keep the kitchen close-up independent.
const VELIKIN_HEIGHT := 82
const GENERAL_HEIGHT := 100
const BLINOV_HEIGHT := 95
const WAITER_HEIGHT := 88
const Velikin := preload("res://art/night/velikin.png")
const Gerasimkin := preload("res://art/night/gerasimkin.png")
const Grubov := preload("res://art/night/grubov.png")
const Blinov := preload("res://art/night/blinov.png")
const Minister := preload("res://art/night/minister.png")
# The extended photograph needs a wider cell. Align each pose at the hips.
const CLERK_POSES := [
	Rect2(85, 5, 299, 874), Rect2(385, 5, 462, 874),
	Rect2(974, 5, 279, 874), Rect2(1371, 5, 331, 874),
]
const CHEF_POSES := [
	Rect2(30, 8, 583, 588), Rect2(614, 8, 600, 588), Rect2(4, 621, 676, 588), Rect2(691, 621, 555, 588),
]
var wedged := false
var action := ""
var shot := ""
var voice := ""
var time := 0.0
var clock := 0.0
var _owl: SpriteFrames
var _lynx: SpriteFrames


func _ready() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var player := Crew.instantiate()
	_owl = (player.get_node("GFX/AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
	_lynx = PlayerBase.make_rys_frames(_owl)
	player.free()


func _draw() -> void:
	match shot:
		"yard", "pit", "routes", "print", "salvage":
			Poltava.stage(self)
		"dispatch":
			_dispatch()
		"roof", "signal":
			_roof()
		"photo", "bus":
			_photo()
		"kitchen", "ring", "answer":
			_kitchen()
		"later":
			pass
		_:
			_residence()
			if action in ["tea","note"]:
				Poltava.trolley(self)


func _night_watch() -> void:
	# One planted stance each. Sova watches the set, Rys watches Sova.
	# Pose indices follow the beat, so advancing never leaves a gesture behind.
	var sova := 0 # Level, chin up, radio.
	var rys := 0 # Rest, open palm, thumb, chin up.
	match action:
		"ask":
			sova = 1 if time > 0.65 else 0
			rys = 3 if time < 0.25 else 0
		"listen":
			sova = 1 if time < 0.45 else (0 if time < 0.58 else 2)
		"far":
			sova = 2 if time < 1.25 else (0 if time < 2.5 else 1)
			if time > 0.35 and time < 2.65:
				rys = 1 if time > 0.7 and time < 2.4 else 3
		"go":
			sova = 0 if time > 0.38 and time < 0.62 else 1
		"promise":
			sova = 1
			rys = 2 if time > 0.48 and time < 1.85 else 0
		_:
			if shot == "signal":
				sova = 1 if time < 0.14 else (0 if time < 0.26 else 2)
			else:
				sova = 2 if time < 1.6 else 0
				rys = 3 if time > 2.1 else 0
	draw_texture_rect_region(Rooftop, Rect2(14, 55, 80, 80), Rect2(sova * 80, 0, 80, 80))
	draw_texture_rect_region(Rooftop, Rect2(93, 50, 80, 80), Rect2(rys * 80, 80, 80, 80))


func _roof() -> void:
	draw_set_transform(Vector2(-118, -36))
	draw_texture(River.SKY, Vector2.ZERO)
	draw_texture(River.CLOUDS, Vector2(-int(clock * 1.6), 0))
	draw_texture(River.PEAKS, Vector2.ZERO)
	draw_texture(River.RIDGES, Vector2.ZERO)
	draw_texture(River.TOWN, Vector2(-53, 0))
	for i in 26:
		var alpha := 0.45 + 0.4 * sin(clock * 2.0 + i)
		draw_rect(Rect2(317 + i * 29 % 49, 184 + i * 5 % 18, 4, 1), Color(1, 0.86, 0.65, alpha))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(111, 103, 81, 65), Color("#171827"))
	for row in 8:
		for col in 4:
			draw_rect(Rect2(112 + col*20, 104 + row*8, 19, 7), Color("#342c39"))
	draw_rect(Rect2(108, 100, 87, 4), Color("#5a5162"))
	draw_rect(Rect2(108, 100, 87, 1), Color("#b9afad"))
	draw_rect(Rect2(0, 136, 174, 32), Color("#16172a"))
	for row in 4:
		for col in 9:
			var pos := Vector2(col * 23 - row % 2 * 12, 137 + row * 8)
			var width := minf(22, 174 - pos.x)
			if width <= 0:
				continue
			draw_rect(Rect2(pos, Vector2(width, 7)), Color("#302838") if (row+col)%3 else Color("#413341"))
			draw_rect(Rect2(pos, Vector2(width - 1, 1)), Color("#745047"))
	draw_rect(Rect2(0, 132, 177, 5), Color("#383549"))
	draw_rect(Rect2(0, 132, 177, 1), Color("#a9a6af"))
	_night_watch()
	draw_rect(Rect2(84, 121, 20, 11), Color("#100f1a"))
	draw_line(Vector2(86, 121), Vector2(81, 106), Color("#100f1a"))
	draw_rect(Rect2(85, 122, 18, 1), Color("#b9a482"))
	draw_rect(Rect2(87, 124, 7, 3), Color("#ffa646"))
	for i in 3:
		draw_rect(Rect2(96 + 2 * i, 124, 1, 6), Color("#5e5962"))
	if shot == "signal":
		var light := Color(1, 0.32, 0.12, 0.55 + 0.45 * sin(time * 16))
		draw_circle(Vector2(89, 129), 5, Color(light, light.a * 0.25))
		draw_rect(Rect2(88, 128, 3, 2), light)


func _president() -> void:
	var frame := 0
	if action == "page":
		frame = 1 if time > 0.85 and time < 1.55 else 0
	elif action == "back":
		frame = 1 if time > 0.4 and time < 1.15 else 0
	elif action == "point" or shot == "again":
		frame = 3 if time > 0.24 or shot == "again" else 2
	elif voice == "VELIKIN" or shot in ["across", "approach"]:
		frame = 2
	# Align the four chairs to the same back leg. His knees tuck under the table.
	var src := Rect2(17 + frame * 543, 20, 528, 694)
	draw_texture_rect_region(Velikin, Rect2(43, 156 - VELIKIN_HEIGHT, 62, VELIKIN_HEIGHT), src)


func _staff(offset: int) -> void:
	var general := 0
	var clerk := 0
	var reach := 0
	match action:
		"interrupt":
			if time > 0.65:
				general = 1
		"briefing":
			general = 1 if time < 0.6 else 0
		"offer":
			general = 1 if time < 1.65 else 2
			clerk = 1 if time < 1.65 else 2
			reach = 19
		"inspect", "eight", "doubt", "clarify", "math":
			reach = 19
			general = 2
			clerk = 2
			if (action == "eight" and time > 0.62) or action == "doubt":
				general = 1
			elif action == "clarify":
				clerk = 3 if time < 1.35 else 2
			elif action == "math" and time > 0.3:
				general = 3
		"depart":
			general = 3
	var gx := END + 229
	var src := Rect2(472 * general, 0, 472, 829)
	# First address the far end of the table, then look back at Blinov.
	draw_set_transform(Vector2(gx - offset, 153), 0, Vector2(-1 if general == 0 else 1, 1))
	draw_texture_rect_region(Gerasimkin, Rect2(-28, -GENERAL_HEIGHT, 57, GENERAL_HEIGHT), src)
	draw_set_transform(Vector2(-offset, 0))
	if shot == "walk":
		_walk(END + 290, 100, false)
	elif action == "offer" and time < 0.48:
		_walk(END + 309, 40, false)
	else:
		_clerk(END + 309 - reach, clerk)


func _clerk(x: int, frame: int) -> void:
	var src: Rect2 = CLERK_POSES[frame]
	var anchor: int = [153, 303, 137, 171][frame]
	var scale_px := float(BLINOV_HEIGHT) / src.size.y
	var pos := Vector2(x - roundi(anchor * scale_px), 154 - BLINOV_HEIGHT)
	draw_texture_rect_region(Blinov, Rect2(pos, (src.size * scale_px).round()), src)


func _minister() -> void:
	# He has waited the whole meeting to speak. Velikin wants the Chef.
	var frame := 0
	if shot == "again" and time > 1.42:
		frame = 2
	elif shot == "flowers" and action == "dismiss":
		if time < 0.55:
			frame = 1
		elif time < 0.82:
			frame = 2
		elif time > 1.18 and time < 2.3:
			frame = 3
	var src := Rect2(frame * 543, 0, 543, 724)
	draw_texture_rect_region(Minister, Rect2(755, 53, 75, 100), src)


# Plant the supporting foot while the other swings forward. Use the same
# travelled distance for the hip, knees and tray, even on a slow render frame.
func _walk(start: int, speed: int, waiter: bool) -> void:
	var distance := roundi(time * speed)
	var x := start - distance
	var stride := 30 if waiter else 40
	var phase := fposmod(float(distance) / stride, 1.0) if speed else 0.19
	var feet := 152 if waiter else 154
	var height := WAITER_HEIGHT if waiter else BLINOV_HEIGHT
	var hip := Vector2(x, feet - roundi(height * 0.43) + roundi(cos(phase * TAU * 2)))
	for leg in 2:
		var t := fposmod(phase + leg * 0.5, 1.0)
		var swing := maxf(0, -sin(t * TAU)) if speed else 0.0
		var dx := t - 0.25 if t < 0.5 else 0.25 - smoothstep(0.5, 1.0, t) * 0.5
		var ankle := Vector2(x + roundi(dx * stride), feet - 3 - roundi(7 * swing))
		var knee := hip.lerp(ankle, 0.5).round() - Vector2(2 + roundi(8 * swing), 0)
		var outline := Color("#090917")
		var cloth := Color("#191827") if leg == 0 else Color("#322e40")
		var joints := PackedVector2Array([hip, knee, ankle])
		draw_polyline(joints, outline, 9)
		draw_polyline(joints, cloth, 7)
		draw_line(knee + Vector2(2, 0), ankle + Vector2(2, 0), Color("#504056"), 1)
		draw_rect(Rect2(ankle - Vector2(8, 1), Vector2(12, 4)), outline)
		draw_rect(Rect2(ankle - Vector2(7, 1), Vector2(4, 1)), Color("#91705b"))
	if not waiter:
		var torso: Rect2 = CLERK_POSES[0]
		torso.size.y = 511
		draw_texture_rect_region(Blinov, Rect2(hip - Vector2(17, 54), Vector2(33, 56)), torso)
		return
	var src := WAITER_STRIDE
	var scale_px := height / src.size.y
	var anchor := Vector2(203, 275)
	var pos := hip - (anchor * scale_px).round()
	src.size.y = anchor.y + 8
	draw_texture_rect_region(Cast, Rect2(pos, (src.size * scale_px).round()), src)


func _residence() -> void:
	var offset := 0
	match shot:
		"dispatch":
			_dispatch()
		"across": offset = roundi(END * smoothstep(0, 6.5, time))
		"staff": offset = END
		"walk": offset = END - roundi(time * 75)
		"again": offset = roundi(520 * smoothstep(0, 1.6, time))
		"flowers": offset = 520
	draw_set_transform(Vector2(-offset, 0))
	# Repeat the two outer bays between the chandeliers, keeping a single moon.
	for i in 5:
		var src := Rect2(0, 2, 1672, 477) if i == 0 else Rect2(132, 2, 570, 477)
		if i == 0:
			draw_texture_rect_region(Hall, Rect2(0, 0, 576, 168), src)
		else:
			for j in 2:
				draw_texture_rect_region(Hall, Rect2(576 + 384 * (i - 1) + 192 * j, 0, 192, 168), src)
	draw_rect(Rect2(0, 0, END + 384, 168), Color("#04082531"))
	draw_texture_rect_region(Props, Rect2(1160, 10, 60, 143), Rect2(930, 235, 200, 464))
	if offset > 755 - 384 and offset < 830:
		_minister()
	if offset < 384:
		_president()
	if offset > END - 384:
		_staff(offset)
	if shot == "approach":
		if time < 1.9:
			_walk(368, 120, false)
		else:
			_clerk(140, 1)
	elif shot in ["arrival", "again"]:
		var correction := action == "allegedly" and time < 1.2
		_clerk(140, 3 if correction else 2)
	if shot == "across":
		_walk(1100, 39, true)
	elif shot == "walk":
		_walk(END + 50, 54, true)
	elif shot == "approach":
		_walk(446, 48, true)
	elif shot == "arrival":
		_walk(326, 0, true)
	_table(90, END + 193)
	for x in [410, 1390]:
		draw_texture_rect_region(Props, Rect2(x-28, 66, 56, 44), Rect2(40, 357, 420, 344))
	draw_texture_rect_region(Props, Rect2(652, 29, 66, 82), Rect2(510, 299, 308, 400))
	draw_set_transform(Vector2.ZERO)


func _table(x: int, end: int) -> void:
	draw_texture_rect_region(Props, Rect2(x, 99, 55, 67), Rect2(8, 26, 235, 285))
	draw_texture_rect_region(Props, Rect2(end-55, 99, 55, 67), Rect2(1920, 26, 235, 285))
	var spans := maxi(1, roundi((end - x - 110) / 125.0))
	for i in spans:
		var a := x + 55 + roundi((end - x - 110) * float(i) / spans)
		var b := x + 55 + roundi((end - x - 110) * float(i+1) / spans)
		draw_texture_rect_region(Props, Rect2(a, 99, b-a, 67), Rect2(243, 26, 573, 285))


func _photo() -> void:
	draw_rect(Rect2(0, 0, 384, 168), Color("#472329"))
	for i in 50:
		draw_rect(Rect2(i*83%384, i*13%168, 120, 1), Color("#7d4431"))
	if shot == "bus":
		draw_set_transform(Vector2(-400, -140), 0, Vector2(2.5, 2.5))
	draw_rect(Rect2(57, 7, 270, 154), Color("#110e1e"))
	draw_rect(Rect2(54, 4, 270, 154), Color("#ffedc5"))
	draw_texture_rect(River.SKY, Rect2(60, 10, 258, 137), false)
	draw_texture_rect(River.PEAKS, Rect2(60, 10, 258, 137), false)
	draw_texture_rect(River.PINES, Rect2(60, 10, 258, 137), false)
	draw_rect(Rect2(60, 119, 258, 28), Color("#29283e"))
	for row in 3:
		for i in 10:
			draw_rect(Rect2(61 + i * 25 + row%2 * 5, 124 + row * 8, 24, 7), Color("#484057") if i%3 else Color("#504960"))
	for i in 16:
		draw_rect(Rect2(60 + i * 16, 119, 15, 4), Color("#867b7c"))
	draw_texture_rect_region(Village.ART, Rect2(168, 57, 138, 65), Village.BUS)
	# Keep both poses on the print under the same crop as the bus.
	_print_pose(_owl, 88)
	_print_pose(_lynx, 133)
	draw_set_transform(Vector2.ZERO)


func _print_pose(frames: SpriteFrames, x: int) -> void:
	var pose := frames.get_frame_texture("breathe_idle", 0)
	var origin := Vector2(x, 118) - Vector2(192, 304) * 0.17
	draw_texture_rect(pose, Rect2(origin, pose.get_size() * 0.17), false)


func _kitchen() -> void:
	draw_texture_rect_region(Hall, Rect2(-148, 0, 612, 168), Rect2(0, 492, 1672, 449))
	var pose := 0 if time < 0.55 or (action == "boiled" and time > 1.5 and time < 2.15) else 1
	if shot == "ring":
		pose = 1 if time < 0.3 else 2
	elif shot == "answer":
		pose = 3
	draw_texture_rect_region(Cast, Rect2(192, 97, 92, 84), Rect2(1216, 789, 249, 226))
	var src: Rect2 = CHEF_POSES[pose]
	var anchor: int = [327, 360, 241, 280][pose]
	var scale_px := 0.153
	var origin := Vector2(239 - roundi(anchor * scale_px), 14)
	draw_texture_rect_region(Grubov, Rect2(origin, (src.size * scale_px).round()), src)
	_table(-6, 393)
	draw_texture_rect_region(Props, Rect2(92, 70, 74, 43), Rect2(1670, 413, 480, 280))
	for i in 5:
		var t := fmod(clock * 0.6 + i * 0.2, 1.0)
		draw_circle(Vector2(117 + sin(t * 8 + i) * 8 + i * 7, 86 - t * 43), 2 + t * 4, Color(1, 0.92, 0.8, (1.0 - t) * 0.4))
	var y := 74 + (int(sin(time * 39) * 2) if shot == "ring" else 0)
	if shot == "answer":
		draw_texture_rect_region(Props, Rect2(302, 86, 36, 24), Rect2(1285, 508, 284, 189))
	else:
		draw_texture_rect_region(Props, Rect2(293, y, 48, 36), Rect2(1218, 404, 372, 294))


func _dispatch() -> void:
	const Garage := preload("res://art/night/garage.png")
	const Callers := preload("res://art/night/callers.png")
	const Partners := preload("res://art/night/partners.png")
	const Ink := Color("#101524")
	const Brass := Color("#f6bd69")
	const Steel := Color("#70889e")
	draw_texture_rect(Garage, Rect2(0, -23, 384, 216), false, Color("#827d96"))
	# The two near ends of the bench, with Olha's set between them.
	draw_rect(Rect2(0, 122, 384, 46), Color("#442b2a"))
	for y in [122, 134, 150]:
		draw_rect(Rect2(0, y, 384, 2), Ink)
		draw_rect(Rect2(0, y + 2, 384, 1), Color("#96593c"))
	for x in [32, 280]:
		draw_rect(Rect2(x - 3, 40, 78, 78), Ink)
		draw_rect(Rect2(x - 1, 42, 74, 74), Brass if x == 32 else Steel)
	draw_texture_rect_region(Callers, Rect2(32, 43, 72, 72), Rect2(48 if action == "look" else 0, 48, 48, 48))
	draw_set_transform(Vector2(352, 43), 0, Vector2(-1, 1))
	draw_texture_rect_region(Partners, Rect2(0, 0, 72, 72), Rect2(48, 0, 48, 48))
	draw_set_transform(Vector2.ZERO)
	# Aerial, case, lit scale and speaker grille.
	draw_rect(Rect2(146, 9, 3, 56), Ink)
	draw_rect(Rect2(147, 9, 1, 56), Steel)
	draw_rect(Rect2(144, 7, 6, 4), Ink)
	draw_rect(Rect2(134, 55, 116, 77), Ink)
	draw_rect(Rect2(137, 58, 110, 67), Color("#36475a"))
	draw_rect(Rect2(137, 58, 110, 2), Steel)
	for x in [139, 242]:
		for y in [61, 119]:
			draw_rect(Rect2(x, y, 3, 3), Ink)
			draw_rect(Rect2(x, y, 2, 1), Steel)
	draw_rect(Rect2(144, 65, 95, 17), Ink)
	draw_rect(Rect2(146, 67, 91, 13), Brass)
	for x in range(149, 236, 4):
		draw_rect(Rect2(x, 67, 1, 4 if x % 12 != 5 else 8), Ink)
	draw_rect(Rect2(163 if action == "loose" else 187, 66, 2, 15), Color("#ac3b26"))
	for y in range(88, 120, 4):
		draw_rect(Rect2(145, y, 43, 2), Ink)
	for x in [206, 231]:
		draw_circle(Vector2(x, 104), 11, Ink)
		draw_circle(Vector2(x, 102), 8, Steel)
		draw_rect(Rect2(x - 1, 95, 2, 6), Ink)
	# Red sleeve stays on the transmit switch. Rys can only reach the lid.
	draw_rect(Rect2(128, 82, 6, 23), Ink)
	draw_rect(Rect2(129, 84, 5, 18), Color("#cf4b33"))
	draw_rect(Rect2(91, 110, 34, 18), Ink)
	draw_rect(Rect2(92, 112, 31, 14), Color("#a73530"))
	draw_rect(Rect2(113, 104, 18, 20), Color("#bb684b"))
	for y in [104, 110, 116]:
		draw_rect(Rect2(115, y, 23, 5), Color("#f5b875"))
	draw_rect(Rect2(120, 95, 9 if action == "loose" else 14, 10), Color("#ffd395"))
	var loose := action == "loose" and not wedged
	var lid := 49 - (4 if loose and fmod(time, 0.54) < 0.19 else 0)
	draw_rect(Rect2(189, lid, 47, 6), Ink)
	draw_rect(Rect2(191, lid, 43, 2), Steel)
	if wedged:
		draw_circle(Vector2(217, 44), 6, Brass)
		draw_circle(Vector2(217, 44), 3, Ink)
	if not wedged:
		var lift := 13 if loose else 0
		draw_rect(Rect2(260, 42 - lift, 36, 14 + lift), Ink)
		draw_rect(Rect2(265, 43 - lift, 28, 10 + lift), Color("#a16528"))
		draw_rect(Rect2(241, 38 - lift, 40, 15), Ink)
		draw_rect(Rect2(243, 40 - lift, 36, 10), Brass)
		draw_rect(Rect2(213, 41 - lift, 37, 8), Ink)
		draw_rect(Rect2(215, 42 - lift, 30, 3), Steel)
		draw_rect(Rect2(235, 38 - lift, 21, 11), Ink)
		draw_rect(Rect2(238, 39 - lift, 14, 3), Steel)
		for x in [228, 232, 255]:
			draw_rect(Rect2(x, 42 - lift, 1, 4), Color("#354056"))
	if loose:
		draw_rect(Rect2(0, 143, 384, 25), Ink)
