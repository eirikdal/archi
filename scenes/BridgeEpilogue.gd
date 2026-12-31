extends Node2D
## The full mission closes on the bridge, with no simulating combatants.
signal finished

const RADIO := preload("res://scenes/ForestRadio.gd")
const VILLAGE := preload("res://scenes/Village.gd")
const DURATION := 12.0
const LINES := [
	["RYS", "ALL SIX FAMILIES?", 0.9],
	["PETRO", "SAFE. TELL YOUR МАМА I'LL BE LATE.", 3.4],
	["RYS", "YOU'RE GOING BACK?", 6.7],
	["PETRO", "BUS GOES BOTH WAYS, RYS.", 9.1],
]

var duration := DURATION
var captions_end := 11.5
var elapsed := 0.0
var dialogue: Array = LINES
var teddy_rides := false
var cat_rides := false
var active := false
var _line := -1
var _can_skip := false
var _player: PlayerBase
var _camera: Camera2D
var _sova: AnimatedSprite2D
var _rys: AnimatedSprite2D
var _speech := AudioStreamPlayer.new()
var _engine := AudioStreamPlayer.new()
var _tractor := Node2D.new()


func begin(player: PlayerBase, camera: Camera2D, bridge_x: float, cat: bool) -> void:
	_player = player
	_camera = camera
	cat_rides = cat
	active = true
	z_index = 10
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	global_position = Vector2(bridge_x + 145.0, 35.0)
	camera.global_position = global_position + Vector2(0, -77)
	camera.offset = Vector2.ZERO
	player.gfx.hide()
	_sova = _hero(player._sova_frames, Vector2(-67, -16))
	_rys = _hero(player._rys_frames, Vector2(-31, -16))
	_speech.bus = &"Effects"
	add_child(_speech)
	_tractor.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_tractor.draw.connect(_draw_tractor)
	_tractor.hide()
	add_child(_tractor)
	_engine.bus = &"Effects"
	_engine.stream = engine_loop()
	_engine.volume_db = -22
	add_child(_engine)
	_engine.play()


func _hero(frames: SpriteFrames, location: Vector2) -> AnimatedSprite2D:
	var hero := AnimatedSprite2D.new()
	hero.sprite_frames = frames
	hero.scale = _player.anim.scale
	hero.position = location
	hero.z_index = 1
	add_child(hero)
	hero.play("breathe_idle")
	return hero


func _physics_process(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	if not Input.is_action_pressed("skip_scene"):
		_can_skip = true
	if elapsed >= duration:
		finish()
		return
	if _line + 1 < dialogue.size() and elapsed >= float(dialogue[_line + 1][2]):
		_line += 1
		_speech.stream = RADIO.RADIO if dialogue[_line][0] == "PETRO" else RADIO.CHIRP
		_speech.pitch_scale = 1.2 if dialogue[_line][0] == "RYS" else 1.0
		_speech.play()
	_advance_coach()
	queue_redraw()


func _advance_coach() -> void:
	var bus_x := _bus_x()
	var light := 1.0 - clampf(absf(bus_x + 175.0) / 155.0, 0.0, 1.0)
	_sova.modulate = Color.WHITE.lerp(Color(1.35, 1.17, 0.88), light)
	_rys.modulate = _sova.modulate
	var engine_near := 1.0 - clampf(absf(bus_x) / 370.0, 0.0, 1.0)
	if elapsed >= 9.0:
		var remaining := maxf(11.85 - elapsed, 0.0)
		_tractor.position.x = 145.0 - 58.0 * remaining * remaining
		_tractor.show()
		_tractor.queue_redraw()
	var tow := smoothstep(9.0, 10.1, elapsed)
	_engine.volume_db = lerpf(lerpf(-29, -14, engine_near), -19, tow) - 22 * smoothstep(11.5, DURATION, elapsed)
	_engine.pitch_scale = lerpf(0.87 + 0.25 * engine_near, 0.72 - 0.14 * smoothstep(10.5, 11.85, elapsed), tow)


func try_skip(event: InputEvent) -> bool:
	if not active or not _can_skip:
		return false
	if event.is_action_pressed("skip_scene"):
		finish()
		return true
	return false


func finish() -> void:
	if not active:
		return
	active = false
	_player.gfx.show()
	_engine.stop()
	_speech.stop()
	hide()
	finished.emit()
	queue_free()


# Match velocity where the coach rolls to a crawl and pulls away.
func _bus_x() -> float:
	var t := elapsed - 3.2
	return -146.0 + 12.0 * t - 26.0 * pow(minf(t, 0.0), 2) + 42.0 * pow(maxf(t - 4.6, 0.0), 2)


func _draw() -> void:
	if not active:
		return
	var x := _bus_x()
	for i in 8:
		var rise := elapsed * 12.0 + i * 7.0
		var haze := maxf(0.0, 1.0 - elapsed / 2.2) * (1.0 - i / 9.0)
		draw_circle(Vector2(32 + rise * 0.5, -rise - 10), 5.0 + i * 0.7, Color(0.29, 0.3, 0.39, haze * 0.19))
	if x < 270:
		_draw_coach(x)
	_draw_dialogue()


func _draw_coach(x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	for width in [9, 16, 24]:
		draw_colored_polygon(PackedVector2Array([Vector2(163,-21), Vector2(304,-21-width), Vector2(304,0), Vector2(163,-17)]), Color(1,0.79,0.43,0.06))
	draw_ellipse_shadow(85, 161)
	# The scenery atlas includes roadside grass under the parked bus.
	var body := VILLAGE.BUS
	body.size.y *= 72.0 / 82.0
	draw_texture_rect_region(VILLAGE.ART, Rect2(0,-82,170,72), body, Color("#c2bdce"))
	draw_rect(Rect2(11,-10,147,3), Color("#141a29"))
	for center in [43, 142]:
		_wheel(Vector2(center,-10), 10, x, Color("#80818b"))
	# Keep the original window frames and glass reflections.
	_draw_passengers()
	# Petro at the wheel, with a peaked cap and a warm dashboard.
	draw_rect(Rect2(136,-52,10,14), Color("#ffbe6220"))
	draw_rect(Rect2(138,-48,5,6), Color("#d59c71"))
	draw_rect(Rect2(137,-49,6,3), Color("#26324a"))
	draw_rect(Rect2(142,-47,3,1), Color("#172136"))
	draw_rect(Rect2(141,-45,1,1), Color("#172136"))
	draw_rect(Rect2(138,-44,3,2), Color("#6a4943"))
	draw_rect(Rect2(136,-43,7,6), Color("#27334a"))
	draw_line(Vector2(141,-42),Vector2(147,-39),Color("#ae8467"),2)
	draw_rect(Rect2(160,-22,3,3),Color("#fff6c9"))
	draw_set_transform(Vector2.ZERO)

func _draw_passengers() -> void:
	for i in 6:
		var px: int = [17,33,56,71,92,108][i]
		draw_rect(Rect2(px,-52,10,15), Color("#ffc46a45"))
		draw_rect(Rect2(px+1,-52,8,1), Color("#ffe8a786"))
		if cat_rides and i == 1:
			draw_texture_rect_region(VILLAGE.ART, Rect2(px-1,-49,12,14), VILLAGE.CAT)
			continue
		var head := Vector2(px+5,-45 + [0,2,-1,0,-1,3][i])
		var coat := Color("#473548") if i % 2 else Color("#343348")
		draw_circle(head,2.5,coat)
		draw_rect(Rect2(head.x-2,head.y+1,4,3),coat)
		draw_rect(Rect2(px+1,head.y+3,8,-39-head.y),coat)
		draw_rect(Rect2(px+1,head.y+3,4,1),Color("#926153"))
		draw_rect(Rect2(px,-38,10,1),Color("#29324382"))
		draw_rect(Rect2(head.x,head.y-2,2,1),Color("#ffc578"))
		if i == 5 and teddy_rides:
			preload("res://scenes/HelpingHand.gd").teddy(self, Vector2(px-3,-43))
		if i == 5 and elapsed > 4.4 and elapsed < 6.4:
			var wrist := head + Vector2(3 + 1.4 * sin(elapsed * 10),-3)
			draw_line(head+Vector2(2,4),wrist,coat,1.5)
			draw_circle(wrist,1.25,Color("#fff1bb"))
	# Rys answers the child's wave with a heart, echoing the rooftop encounter.
	if elapsed > 5.0 and elapsed < 6.7:
		draw_set_transform(Vector2.ZERO)
		var t := (elapsed - 5.0) / 1.7
		var pos := _rys.position + Vector2(4, -22 - 8 * t)
		var tint := Color("#ff826c")
		tint.a = smoothstep(0.0,0.12,t) * (1.0 - smoothstep(0.72,1.0,t))
		for row in 5:
			var width: int = [7,7,5,3,1][row]
			draw_rect(Rect2(pos.x-width*0.5,pos.y+row,width,1),tint)
		for side in [-1,1]:
			draw_rect(Rect2(pos.x+side*2-1,pos.y-1,2,1),tint)
		draw_set_transform(Vector2(_bus_x(), 0))


func _wheel(center: Vector2, radius: float, distance: float, metal: Color) -> void:
	draw_circle(center,radius,Color("#0c0e19"))
	draw_arc(center,radius*0.82,0,TAU,32,Color("#262735"),1.5)
	draw_circle(center,radius*0.56,metal.darkened(0.45))
	draw_arc(center,radius*0.52,0,TAU,24,metal,1.0)
	for i in 6:
		var direction := Vector2.from_angle(distance / radius + i * TAU / 6)
		draw_circle(center + direction * radius * 0.35,radius*0.09,Color("#151626"))
		draw_line(center+direction*radius*0.78,center+direction*radius*0.94,Color("#44404a"),1.0)
	draw_circle(center,radius*0.21,metal)
	draw_arc(center,radius*0.56,PI*1.1,PI*1.8,12,Color("#ccc4ae"),0.8)

func draw_ellipse_shadow(center: float, width: float) -> void:
	draw_rect(Rect2(center - width * 0.5, -3, width, 3), Color("#151b2b80"))


const TRACTOR_REGION := Rect2(211, 3, 1034, 449)
const TRACTOR_SCALE := 0.137
const WHEELS := [Vector3(369, 387, 59), Vector3(743, 329, 114), Vector3(1151, 376, 69)]


func _draw_tractor() -> void:
	var origin := Vector2(-1240, -449)
	_tractor.draw_rect(Rect2(-138, -3, 136, 3), Color("#14162499"))
	_tractor.draw_set_transform(origin * TRACTOR_SCALE, 0, Vector2.ONE * TRACTOR_SCALE)
	for i in 5:
		var age := fmod(elapsed * 1.6 + i * 0.2, 1.0)
		_tractor.draw_circle(Vector2(1040 - age * 145, 64 - age * 154), 10 + age * 23, Color(0.55, 0.61, 0.68, 0.25 * (1.0 - age)))
	_tractor.draw_colored_polygon(PackedVector2Array([Vector2(1222, 267), Vector2(1800, 200), Vector2(1800, 448), Vector2(1222, 278)]), Color("#ffd69718"))
	_tractor.draw_texture_rect_region(Weapon.GEAR, TRACTOR_REGION, TRACTOR_REGION)
	# Painted blue and yellow patch on the driver's door.
	_tractor.draw_rect(Rect2(877, 209, 65, 54), Color("#19202a"))
	_tractor.draw_rect(Rect2(880, 212, 59, 24), Color("#3879ab"))
	_tractor.draw_rect(Rect2(880, 236, 59, 24), Color("#deb54f"))
	_tractor.draw_circle(Vector2(803, 28), 49, Color(1, 0.62, 0.1, 0.15 + 0.14 * sin(elapsed * 12)))
	# Rotate only the circular tire interiors, keeping the mudguards fixed.
	for wheel: Vector3 in WHEELS:
		var center := Vector2(wheel.x, wheel.y)
		var angle := _tractor.position.x / (wheel.z * TRACTOR_SCALE)
		var vertices := PackedVector2Array()
		var uvs := PackedVector2Array()
		for index in 32:
			var spoke := Vector2.from_angle(TAU * index / 32.0) * wheel.z
			vertices.append(center + spoke)
			uvs.append((center + spoke.rotated(-angle)) / Weapon.GEAR.get_size())
		_tractor.draw_polygon(vertices, PackedColorArray([Color.WHITE]), uvs, Weapon.GEAR)

func _draw_dialogue() -> void:
	# Opening radio typography at a fixed HUD scale, away from the moving bus.
	draw_set_transform(Vector2(0, -114), 0, Vector2.ONE / 2.25)
	if _line >= 0 and elapsed < captions_end:
		var speaker: String = dialogue[_line][0]
		var accent := RADIO.HERO_COLORS.get(speaker, RADIO.GOLD) as Color
		draw_rect(Rect2(-344, -20, 688, 91), RADIO.INK)
		draw_rect(Rect2(-340, -16, 680, 83), Color("#fff1cc"))
		draw_rect(Rect2(-340, -16, 120, 32), RADIO.INK)
		draw_rect(Rect2(-340, -16, 5, 32), accent)
		draw_string(RADIO.DISPLAY, Vector2(-326, 9), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, accent)
		draw_string(RADIO.LETTERS, Vector2(-324, 49), dialogue[_line][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 35, RADIO.INK)
	draw_string(RADIO.LETTERS, Vector2(167, 292), InputControls.current.prompt("ENTER  SKIP", "SOUTH  SKIP"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#fff1cc"))
	draw_set_transform(Vector2.ZERO)


static func engine_loop() -> AudioStreamWAV:
	var rate := 11025
	var data := PackedByteArray()
	data.resize(rate * 2)
	for i in rate:
		var t := float(i) / rate
		var pulse := pow(0.5 + 0.5 * sin(TAU * 9.0 * t), 7.0)
		var rumble := sin(TAU * 54.0 * t) * 0.18 + sin(TAU * 81.0 * t) * 0.08
		var tick := sin(TAU * 297.0 * t) * pulse * 0.13
		data.encode_s16(i * 2, roundi((rumble * (0.3 + pulse) + tick) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = rate
	stream.data = data
	return stream
