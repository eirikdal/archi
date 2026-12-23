extends Node2D
## The full mission closes on the bridge, with no simulating combatants.
signal finished

const RADIO := preload("res://scenes/ForestRadio.gd")
const VILLAGE := preload("res://scenes/Village.gd")
const DURATION := 12.0
const LINES := [
	["RYS", "ALL SIX FAMILIES?", 1.4],
	["PETRO", "SAFE. TELL YOUR МАМА I'LL BE LATE.", 3.3],
	["RYS", "YOU'RE GOING BACK?", 5.9],
	["PETRO", "BUS GOES BOTH WAYS, RYS.", 8.0],
]

var elapsed := 0.0
var cat_rides := false
var active := false
var _line := -1
var _can_skip := false
var _player: PlayerBase
var _camera: Camera2D
var _sova: AnimatedSprite2D
var _rys: AnimatedSprite2D
var _wave := Node2D.new()
var _speech := AudioStreamPlayer.new()
var _engine := AudioStreamPlayer.new()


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
	_wave.z_index = 2
	_wave.draw.connect(_draw_wave)
	add_child(_wave)
	_speech.bus = &"Effects"
	add_child(_speech)
	_engine.bus = &"Effects"
	_engine.stream = _engine_loop()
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
	if not Input.is_physical_key_pressed(KEY_ENTER) and not Input.is_physical_key_pressed(KEY_KP_ENTER) and not Input.is_action_pressed("ui_accept"):
		_can_skip = true
	if elapsed >= DURATION:
		finish()
		return
	if _line + 1 < LINES.size() and elapsed >= float(LINES[_line + 1][2]):
		_line += 1
		_speech.stream = RADIO.RADIO if LINES[_line][0] == "PETRO" else RADIO.CHIRP
		_speech.pitch_scale = 1.2 if LINES[_line][0] == "RYS" else 1.0
		_speech.play()
	var bus_x := _bus_x()
	var light := 1.0 - clampf(absf(bus_x + 175.0) / 155.0, 0.0, 1.0)
	_sova.modulate = Color.WHITE.lerp(Color(1.35, 1.17, 0.88), light)
	_rys.modulate = _sova.modulate
	var engine_near := 1.0 - clampf(absf(bus_x) / 370.0, 0.0, 1.0)
	_engine.volume_db = lerpf(-29, -14, engine_near) if elapsed < 9.7 else -19
	_engine.pitch_scale = 0.87 + 0.25 * engine_near if elapsed < 9.7 else 0.68
	_wave.queue_redraw()
	queue_redraw()


func try_skip(event: InputEvent) -> bool:
	if not active or not _can_skip or not event is InputEventKey:
		return false
	if event.pressed and not event.echo and (event.keycode in [KEY_ENTER, KEY_KP_ENTER] or event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]):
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


func _bus_x() -> float:
	# Slow beside the Guardians, then make room for Mykola.
	if elapsed < 3.2:
		return lerpf(-436, -146, smoothstep(0.25, 3.2, elapsed))
	if elapsed < 8.7:
		return -146.0 + (elapsed - 3.2) * 14.0
	return lerpf(-69, 310, smoothstep(8.7, 11.2, elapsed))


func _draw() -> void:
	if not active:
		return
	var x := roundf(_bus_x())
	var bounce := roundf(sin(elapsed * 22.0)) if elapsed < 3.2 or elapsed >= 8.7 else 0.0
	# The last exhaust and engine smoke drift away from the wreck.
	for i in 8:
		var rise := elapsed * 12.0 + i * 7.0
		var haze := maxf(0.0, 1.0 - elapsed / 2.2) * (1.0 - i / 9.0)
		draw_circle(Vector2(32 + rise * 0.5, -rise - 10), 5.0 + i * 0.7, Color(0.29, 0.3, 0.39, haze * 0.19))
	# A moving double headlight reaches the heroes before the coach passes.
	var nose := Vector2(x + 162, -20 + bounce)
	for width in [13, 22, 35]:
		draw_colored_polygon(PackedVector2Array([nose, nose + Vector2(126, -width), nose + Vector2(145, 33), nose + Vector2(10, 5)]), Color(1, 0.79, 0.43, 0.055))
	draw_set_transform(Vector2(x, bounce))
	draw_ellipse_shadow(85, 170)
	draw_texture_rect_region(VILLAGE.ART, Rect2(0, -82, 170, 82), VILLAGE.BUS, Color("#c2bdce"))
	# Six warm panes with passenger silhouettes. Retain the teal coach and its luggage.
	for i in 6:
		var px: int = [16, 32, 55, 70, 91, 107][i]
		draw_rect(Rect2(px, -53, 11, 17), Color("#815747aa"))
		draw_rect(Rect2(px + 1, -52, 9, 14), Color("#ffce86cf"))
		draw_rect(Rect2(px + 3, -47, 4, 5), Color("#805973"))
		draw_rect(Rect2(px + 2, -42, 7, 4), Color("#514760"))
	if elapsed > 4.6 and elapsed < 6.7:
		var wave := 2.0 * sin(elapsed * 14.0)
		draw_line(Vector2(116, -40), Vector2(119 + wave, -48), Color("#fff0c5"), 2.0)
		draw_rect(Rect2(116 + wave, -51, 3, 4), Color("#fff0c5"))
	if cat_rides:
		draw_texture_rect_region(VILLAGE.ART, Rect2(140, -53, 11, 15), VILLAGE.CAT)
	# Headlamps and turning spokes on the original wheels.
	draw_rect(Rect2(160, -22, 3, 4), Color("#fff6c9"))
	draw_rect(Rect2(159, -21, 7, 2), Color("#ffcb81"))
	for center: Vector2 in [Vector2(43, -10), Vector2(142, -10)]:
		for i in 4:
			var angle := elapsed * 4.0 + i * PI * 0.5
			draw_line(center, center + Vector2.from_angle(angle) * 4.5, Color("#a4a3a0"), 1)
	draw_set_transform(Vector2.ZERO)
	if elapsed >= 9.6:
		_draw_tractor(roundf(lerpf(-322, 70, (elapsed - 9.6) / 2.4)))
	_draw_dialogue()


func _draw_wave() -> void:
	if elapsed <= 4.6 or elapsed >= 6.7:
		return
	# Rys raises an open hand to the passenger.
	var shoulder := _rys.position + Vector2(1, -1)
	var elbow := shoulder + Vector2(10, -5)
	var palm := elbow + Vector2(3.0 * sin(elapsed * 10), -12)
	_wave.draw_line(shoulder, elbow, Color("#202b38"), 5)
	_wave.draw_line(shoulder, elbow, Color("#5b8b85"), 3)
	_wave.draw_line(elbow, palm, Color("#202b38"), 4)
	_wave.draw_line(elbow, palm, Color("#7fa5a6"), 2)
	_wave.draw_rect(Rect2(palm - Vector2(2, 3), Vector2(5, 5)), Color("#283143"))
	_wave.draw_rect(Rect2(palm - Vector2(1, 3), Vector2(3, 4)), Color("#ce9b69"))


func draw_ellipse_shadow(center: float, width: float) -> void:
	draw_rect(Rect2(center - width * 0.5, -3, width, 3), Color("#151b2b80"))


func _draw_tractor(x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	draw_ellipse_shadow(-30, 116)
	# Mykola's miniature empty trailer, towbar and slow turning tractor wheels.
	draw_rect(Rect2(-93, -24, 37, 17), Color("#202b35"))
	draw_rect(Rect2(-92, -23, 35, 13), Color("#99674e"))
	draw_rect(Rect2(-92, -23, 35, 3), Color("#d3a46c"))
	for dx in [-88, -72, -62]:
		draw_rect(Rect2(dx, -23, 2, 13), Color("#5c483d"))
	draw_line(Vector2(-56, -9), Vector2(-40, -12), Color("#c4ac82"), 3)
	draw_rect(Rect2(-39, -26, 45, 17), Color("#293739"))
	draw_rect(Rect2(-37, -25, 42, 12), Color("#659170"))
	draw_rect(Rect2(-34, -49, 24, 26), Color("#293739"))
	draw_rect(Rect2(-32, -46, 20, 18), Color("#bbb598"))
	draw_rect(Rect2(-30, -44, 16, 13), Color("#657a83"))
	draw_rect(Rect2(-24, -42, 5, 5), Color("#ce9b69"))
	draw_rect(Rect2(-25, -43, 6, 2), Color("#44463f"))
	draw_rect(Rect2(-26, -37, 8, 6), Color("#b07851"))
	draw_rect(Rect2(-32, -46, 20, 2), Color("#dad5ac"))
	draw_rect(Rect2(-37, -50, 31, 4), Color("#a1a177"))
	draw_rect(Rect2(-37, -50, 31, 1), Color("#dad5ac"))
	draw_rect(Rect2(-11, -25, 15, 3), Color("#aac786"))
	draw_rect(Rect2(-15, -15, 20, 3), Color("#435a49"))
	for slot in 5:
		draw_rect(Rect2(-9 + slot * 2, -21, 1, 4), Color("#30494b"))
	draw_rect(Rect2(-4, -35, 3, 10), Color("#292e36"))
	draw_rect(Rect2(3, -24, 4, 4), Color("#ffe1a2"))
	for wheel in [Vector3(-75, -7, 8), Vector3(-29, -11, 12), Vector3(1, -6, 7)]:
		var center := Vector2(wheel.x, wheel.y)
		draw_circle(center, wheel.z, Color("#20222d"))
		draw_circle(center, wheel.z * 0.60, Color("#857f6b"))
		draw_circle(center, wheel.z * 0.28, Color("#c19e69"))
		for i in 6:
			draw_line(center, center + Vector2.from_angle(elapsed * 4.5 + i * TAU / 6) * wheel.z * 0.8, Color("#3c4149"), 1)
	draw_set_transform(Vector2.ZERO)


func _draw_dialogue() -> void:
	# Opening radio typography at a fixed HUD scale, away from the moving bus.
	draw_set_transform(Vector2(0, -104), 0, Vector2.ONE / 2.25)
	if _line >= 0 and elapsed < 9.8:
		var speaker: String = LINES[_line][0]
		var accent := RADIO.TEAL if speaker == "RYS" else RADIO.GOLD
		draw_rect(Rect2(-344, -20, 688, 91), RADIO.INK)
		draw_rect(Rect2(-340, -16, 680, 83), Color("#fff1cc"))
		draw_rect(Rect2(-340, -16, 120, 32), RADIO.INK)
		draw_rect(Rect2(-340, -16, 5, 32), accent)
		draw_string(RADIO.LETTERS, Vector2(-326, 9), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, accent)
		draw_string(RADIO.LETTERS, Vector2(-324, 49), LINES[_line][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 35, RADIO.INK)
	draw_string(RADIO.LETTERS, Vector2(167, 268), "ENTER  SKIP", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#fff1cc"))
	draw_set_transform(Vector2.ZERO)


func _engine_loop() -> AudioStreamWAV:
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
