extends Node2D
## Small side-on sets for the Lviv story. All coordinates are stage pixels.
const Props := preload("res://art/night/table.png")
const Hall := preload("res://art/night/residence.png")
const Cast := preload("res://art/night/ministry.png")
const Crew := preload("res://scenes/Player.tscn")
const River := preload("res://scenes/NightRiver.gd")
const Village := preload("res://scenes/Village.gd")
const ACTORS := [
	Rect2(125, 16, 194, 478), Rect2(468, 0, 190, 494), Rect2(853, 13, 177, 481),
	Rect2(1164, 12, 304, 482), Rect2(50, 526, 267, 489), Rect2(487, 526, 152, 489),
	Rect2(735, 535, 359, 480), Rect2(1216, 526, 249, 489),
]
const END := 1536
# Stage pixels, measured from the floor. Keep the kitchen close-up independent.
const VELIKIN_HEIGHT := 96
const GENERAL_HEIGHT := 105
const BLINOV_HEIGHT := 95
const WAITER_HEIGHT := 88
# Pose strips share a belt anchor. BELT positions the body over its feet
# even when a hand reaches well outside its silhouette.
const Gestures := preload("res://art/night/gestures.png")
const POSES := [
	Rect2(56, 23, 236, 275), Rect2(365, 23, 224, 275), Rect2(670, 23, 229, 275), Rect2(970, 23, 264, 275),
	Rect2(24, 316, 254, 294), Rect2(335, 316, 253, 294), Rect2(641, 316, 285, 294), Rect2(954, 316, 290, 294),
	Rect2(57, 639, 204, 284), Rect2(285, 639, 315, 284), Rect2(700, 639, 206, 284), Rect2(980, 639, 246, 284),
	Rect2(6, 950, 299, 290), Rect2(306, 950, 322, 290), Rect2(633, 950, 317, 290), Rect2(951, 950, 302, 290),
]
const BELT := [95, 92, 99, 100, 130, 129, 103, 104, 105, 218, 105, 149, 169, 172, 103, 164]
const MOUTH := [
	Vector2(207, 111), Vector2(501, 94), Vector2(824, 110), Vector2(1128, 118),
	Vector2(120, 438), Vector2(486, 419), Vector2(821, 455), Vector2(1110, 442),
	Vector2(111, 749), Vector2(443, 735), Vector2(752, 738), Vector2(1081, 736),
	Vector2(119, 1070), Vector2(420, 1075), Vector2(817, 1057), Vector2(1068, 1060),
]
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


func _hero(frames: SpriteFrames, x: int, y: int, scale_px: float) -> void:
	var frame := frames.get_frame_texture("breathe_idle", int(clock * 1.5) % 2 * 4)
	if shot in ["roof", "signal"]:
		if frames == _owl:
			if clock < 1.35:
				x -= roundi(175 * maxf(0, 1.35 - clock))
				frame = frames.get_frame_texture("running", int(clock * 14) % 8)
			elif shot == "roof" or time < 0.42:
				frame = frames.get_frame_texture("crouching", 0)
		elif clock < 0.62:
			x = roundi(-49 + clock * 175)
			y = 132
			frame = frames.get_frame_texture("running", int(clock * 14) % 8)
		elif clock < 1.24:
			var t := (clock - 0.62) / 0.62
			x = roundi(lerpf(60, 152, t))
			y = roundi(132 - 32 * t - 110 * t * (1 - t))
			frame = frames.get_frame_texture("jumping", roundi(t * 7))
		elif clock < 1.5 or shot == "signal" and time < 0.45:
			frame = frames.get_frame_texture("crouching", 0)
	draw_set_transform(Vector2(x, y), 0, Vector2.ONE * scale_px)
	draw_texture(frame, Vector2(-192, -304))
	draw_set_transform(Vector2.ZERO)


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
	_hero(_owl, 44, 132, 0.26)
	_hero(_lynx, 152, 100, 0.26)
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


func _pose(frame: int, x: int, belt: int, height: int, speaking: bool) -> void:
	var src: Rect2 = POSES[frame]
	# Inhale in a held pose, relax at the end of a line.
	if speaking and time < 0.22 or sin(clock * 2.6 + x) > 0.75:
		height += 1
	var ratio := height / src.size.y
	var pos := Vector2(x - roundi(BELT[frame] * ratio), belt - height)
	draw_texture_rect_region(Gestures, Rect2(pos, Vector2(roundi(src.size.x * ratio), height)), src)
	if frame < 4:
		# Silver temples under a receding crown.
		var crown := pos + Vector2(16 if frame < 2 else 17, 3)
		draw_rect(Rect2(crown, Vector2(7, 2)), Color("#d79d78"))
		draw_rect(Rect2(crown + Vector2(2, 0), Vector2(3, 1)), Color("#f7c99b"))
		draw_rect(Rect2(crown + Vector2(3, 2), Vector2(4, 1)), Color("#bd8266"))
	if speaking and time < 1.65 and int(time * 9) % 5 in [1, 2, 4]:
		var lip: Vector2 = pos + ((MOUTH[frame] - src.position) * ratio).round()
		draw_rect(Rect2(lip - Vector2(1, 0), Vector2(3, 1)), Color("#421e1d"))


func _legs(id: int, x: int, feet: int, height: int) -> int:
	var src: Rect2 = ACTORS[id]
	var belt := feet - roundi(height * 0.54)
	var width := roundi(height * src.size.x / src.size.y)
	var center: int = [68, 96, 100][id]
	draw_texture_rect_region(Cast, Rect2(x - roundi(width * center / src.size.x), belt, width, feet - belt),
			Rect2(src.position + Vector2(0, src.size.y * 0.46), Vector2(src.size.x, src.size.y * 0.54)))
	return belt


func _president() -> void:
	var belt := _legs(0, 69, 155, VELIKIN_HEIGHT)
	var frame := 0
	if action == "page":
		frame = 1 if time > 0.85 and time < 1.55 else 0
	elif action == "back":
		frame = 1 if time > 0.4 and time < 1.15 else 0
	elif action == "point" or shot == "again":
		frame = 3 if time > 0.24 or shot == "again" else 2
	elif voice == "VELIKIN" or shot in ["across", "approach"]:
		frame = 2
	_pose(frame, 69, belt + 1, VELIKIN_HEIGHT - 51, voice == "VELIKIN")


func _staff() -> void:
	var general := 4
	var clerk := 8
	var reach := 0
	match action:
		"interrupt":
			if time > 0.65:
				general = 5
		"briefing":
			general = 5 if time < 0.6 else 4
		"offer":
			general = 5 if time < 1.65 else 6
			clerk = 8 if time < 0.45 else (9 if time < 1.65 else 10)
			reach = 19
		"inspect", "eight", "doubt", "clarify", "math":
			reach = 19
			general = 6
			clerk = 10
			if (action == "eight" and time > 0.62) or action == "doubt":
				general = 5
			elif action == "clarify":
				clerk = 11 if time < 1.35 else 10
			elif action == "math" and time > 0.3:
				general = 7
		"depart":
			general = 7
	var gx := END + 229
	var belt := _legs(1, gx, 153, GENERAL_HEIGHT)
	_pose(general, gx, belt + 1, 50, voice == "GERASIMKIN")
	if shot == "walk":
		_walk(END + 290, 100, false)
	elif action == "offer" and time < 0.48:
		_walk(END + 309, 40, false)
	else:
		_clerk(END + 309 - reach, clerk)


func _clerk(x: int, frame: int) -> void:
	var belt := _legs(2, x, 154, BLINOV_HEIGHT)
	_pose(frame, x, belt + 1, 45, voice == "BLINOV")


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
	var src: Rect2 = ACTORS[3 if waiter else 4]
	var scale_px := height / src.size.y
	var anchor := Vector2(203 if waiter else 146, 275)
	var pos := hip - (anchor * scale_px).round()
	src.size.y = anchor.y + 8
	draw_texture_rect_region(Cast, Rect2(pos, (src.size * scale_px).round()), src)


func _residence() -> void:
	var offset := 0
	match shot:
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
	if offset < 384:
		_president()
	if offset > END - 384:
		_staff()
	if shot == "approach":
		if time < 1.9:
			_walk(368, 120, false)
		else:
			_clerk(140, 9)
	elif shot in ["arrival", "again"]:
		var glasses := action == "allegedly" and time < 1.2
		_clerk(140, 11 if glasses else 10)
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
		var focus := smoothstep(0, 0.48, time) if voice == "VELIKIN" else 1.0
		draw_set_transform(Vector2(-208, -62) * focus, 0, Vector2.ONE * (1.0 + 0.85 * focus))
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
	_hero(_owl, 88, 118, 0.17)
	_hero(_lynx, 133, 118, 0.17)
	draw_set_transform(Vector2.ZERO)


func _kitchen() -> void:
	draw_texture_rect_region(Hall, Rect2(-148, 0, 612, 168), Rect2(0, 492, 1672, 449))
	var pose := 12 if time < 0.55 or (action == "boiled" and time > 1.5 and time < 2.15) else 13
	if shot == "ring":
		pose = 13 if time < 0.3 else 14
	elif shot == "answer":
		pose = 15
	draw_texture_rect_region(Cast, Rect2(192, 97, 92, 84), Rect2(1216, 789, 249, 226))
	_pose(pose, 239, 104, 87, voice == "GRUBOV")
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
