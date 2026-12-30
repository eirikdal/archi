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
	var frame := frames.get_frame_texture("breathe_idle", int(clock * 2) % 2)
	if frames == _owl and shot in ["roof", "signal"]:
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


func _person(id: int, x: int, feet: int, height: int, speaking := false) -> void:
	var src: Rect2 = ACTORS[id]
	var width := roundi(height * src.size.x / src.size.y)
	var nod := int(speaking and time < 0.38 and time > 0.12)
	var pos := Vector2(x - floori(width / 2.0), feet - height + nod)
	draw_texture_rect_region(Cast, Rect2(pos, Vector2(width, height - nod)), src)
	if id == 0:
		# Receding hairline, with a silver edge at the temple.
		draw_rect(Rect2(pos + Vector2(16, 3), Vector2(8, 2)), Color("#d39774"))
		draw_rect(Rect2(pos + Vector2(18, 5), Vector2(6, 1)), Color("#c28c70"))
		draw_rect(Rect2(pos + Vector2(18, 2), Vector2(4, 1)), Color("#ebbc92"))
		draw_rect(Rect2(pos + Vector2(19, 6), Vector2(5, 2)), Color("#bd8467"))
		draw_rect(Rect2(pos + Vector2(15, 5), Vector2(3, 1)), Color("#c5b6a3"))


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
	_person(0, 71, 155, 120, voice == "VELIKIN")
	_person(1, END + 218, 153, 131, voice == "GERASIMKIN")
	if shot == "walk":
		_walk(END + 308 - int(110 * time))
	elif shot in ["approach", "arrival", "again"]:
		if shot == "approach" and time < 1.8:
			_walk(192 + roundi(176 * (1 - smoothstep(0, 1.8, time))))
		else:
			_person(2, 192, 154, 119, voice == "BLINOV")
	elif shot in ["staff", "across"]:
		_person(2, END + 308, 154, 119, voice == "BLINOV")
	if shot == "across":
		_person(3, 1100 - int(time * 39), 152, 110 + roundi(sin(time * 12)))
	elif shot == "walk":
		_person(3, END + 50 - int(time * 54), 151, 110 + roundi(sin(time * 12)))
	elif shot == "approach":
		_person(3, 446 - int(time * 48), 151, 110 + roundi(sin(time * 12)))
	elif shot == "arrival":
		_person(3, 326, 151, 110)
	_table(90, END + 193)
	for x in [410, 1390]:
		draw_texture_rect_region(Props, Rect2(x-28, 66, 56, 44), Rect2(40, 357, 420, 344))
	draw_texture_rect_region(Props, Rect2(652, 29, 66, 82), Rect2(510, 299, 308, 400))
	draw_set_transform(Vector2.ZERO)


func _walk(x: int) -> void:
	var passing := int(time * 8) % 2
	_person(4 + passing, x, 154, 118 + passing * 2)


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
		draw_set_transform(Vector2(-208, -62), 0, Vector2(1.85, 1.85))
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
	_person(7 if shot == "answer" else 6, 245, 182, 161, voice == "GRUBOV")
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
