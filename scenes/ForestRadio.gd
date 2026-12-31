extends Node2D
## The first call plays at the trailhead while the player has control.
signal finished

const LETTERS := preload("res://art/fonts/OwlRadio-Regular.ttf")
const DISPLAY := preload("res://art/fonts/OwlRadioDisplay-Regular.ttf")
const TEXT_SIZE := 35
const RADIO := preload("res://art/effects/ng_radio.wav")
const CHIRP := preload("res://art/effects/ng_page.wav")
const INK := Color("#0b0b24")
const GOLD := Color("#ffd27b")
const TEAL := Color("#72e1de")
const CALLERS := preload("res://art/night/callers.png")
const PARTNERS := preload("res://art/night/partners.png")
const HERO_COLORS := {"SOVA": Color("#74baff"), "RYS": Color("#ffdf54")}
const PORTRAIT_ROWS := {"PETRO": 0, "OLHA": 1}
const RADIO_X := 46.0
# A fourth field marks an off-screen caller. Positive seconds cue a reaction.
const LINES := [
	["PETRO", "АЛЛО, OWLBOYS. SMALL PROBLEM.\nSIX FAMILIES ON BOARD. TANK ON BRIDGE.", 6.2, 0.0],
	["RYS", "YOU GOT МАМА OUT THAT FIRST NIGHT.\nSIX TRIPS BACK. I KEPT COUNT!", 5.8],
	["PETRO", "SEVEN. BUS GOES BOTH WAYS, RYS.", 3.4, 0.72],
	["SOVA", "YOU CALL, WE COME.\nWE'LL CLEAR THE BRIDGE.", 4.2],
	["PETRO", "MYKOLA'S HERE WITH HIS TRACTOR.\nLEAVE THE TANK IN ONE PIECE, ТАК?", 6.0, 2.65],
	["SOVA", "ОЙ. HE'LL NEED A TRAILER.", 3.0],
]

var dialogue: Array = LINES
var direction := 1.0
var active := false
var line := 0
var partner := AnimatedSprite2D.new()
var sound := AudioStreamPlayer.new()
var _player: PlayerBase
var _camera: Camera2D
var _normal_zoom: Vector2
var _elapsed := 0.0
var _remaining := 0.0

func begin(player: PlayerBase, camera: Camera2D) -> void:
	_player = player
	_camera = camera
	_normal_zoom = camera.zoom
	camera.zoom = Vector2(3, 3)
	active = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	partner.sprite_frames = player._rys_frames
	partner.scale = player.anim.scale
	partner.position = Vector2(-107, -57) if direction > 0 else Vector2(54, 19)
	partner.flip_h = direction < 0
	add_child(partner)
	partner.play("breathe_idle")
	sound.bus = &"Effects"
	add_child(sound)
	_speak()

func _speak() -> void:
	_remaining = dialogue[line][2]
	var speaker: String = dialogue[line][0]
	sound.stream = RADIO if speaker == "PETRO" else CHIRP
	sound.pitch_scale = 1.2 if speaker == "RYS" else 1.0
	sound.play()

func _physics_process(delta: float) -> void:
	if absf(_player.position.x) > 95.0 or _player.hero_id != "Sova":
		finish()
		return
	_elapsed += delta
	_remaining -= delta
	if _remaining <= 0.0:
		line += 1
		if line == dialogue.size():
			finish()
			return
		_speak()
	_update_partner(delta)
	var pull_back := absf(_player.position.x) / 95.0
	if line == dialogue.size() - 1:
		pull_back = maxf(pull_back, 1.0 - _remaining)
	_camera.zoom = Vector2(3, 3).lerp(_normal_zoom, smoothstep(0.0, 1.0, pull_back))
	queue_redraw()

func _update_partner(delta: float) -> void:
	# Rys drops from the lookout when the receiver crackles.
	if _elapsed > 0.55 and partner.position.y < 19.0:
		var t := minf((_elapsed - 0.55) / 0.72, 1.0)
		partner.position = Vector2(lerpf(-107, -52, t), -57 - 94 * t + 170 * t * t)
		partner.play("jumping")
		partner.frame = roundi(t * 7)
		if t == 1.0:
			partner.play("breathe_idle")
	elif line == dialogue.size() - 1 and _remaining < 1.4:
		# Head down the actual trail as Sova gives the all-clear to move.
		partner.play("running")
		partner.position.x += direction * delta * 165.0
		partner.modulate.a = clampf(_remaining / 0.3, 0, 1)

func finish() -> void:
	if not active:
		return
	active = false
	set_physics_process(false)
	sound.stop()
	_camera.zoom = _normal_zoom
	partner.queue_free()
	queue_redraw()
	finished.emit()

func _draw() -> void:
	_draw_receiver()
	if not active:
		return
	var speaker: String = dialogue[line][0]
	var anchor := Vector2(RADIO_X * direction, -21)
	if speaker == "RYS":
		anchor = partner.position - Vector2(0, 24)
	elif speaker == "SOVA":
		anchor = _player.position - Vector2(0, 40)
	anchor.y = minf(anchor.y, _player.position.y - 40)
	_draw_bubble(anchor)

func _draw_receiver() -> void:
	# A battery set on a wooden crate with a striped aerial and a signal lamp.
	draw_set_transform(Vector2(RADIO_X * direction, 35))
	draw_rect(Rect2(-13, -15, 26, 15), INK)
	draw_rect(Rect2(-12, -14, 24, 13), Color("#694334"))
	for y in [-14, -8, -3]:
		draw_rect(Rect2(-12, y, 24, 2), Color("#ac7350"))
	draw_line(Vector2(-10, -13), Vector2(10, -2), Color("#cb9361"), 2)
	draw_rect(Rect2(-10, -26, 20, 11), INK)
	draw_rect(Rect2(-9, -25, 18, 8), Color("#4e6162"))
	draw_rect(Rect2(-7, -24, 8, 3), GOLD if active else Color("#283447"))
	for x in [3, 5, 7]:
		draw_rect(Rect2(x, -24, 1, 6), INK)
	draw_rect(Rect2(7, -42, 1, 16), INK)
	draw_rect(Rect2(7, -41, 9, 3), Color("#4185cb"))
	draw_rect(Rect2(7, -38, 9, 3), GOLD)
	if active and has_portrait(dialogue[line]):
		for i in 3:
			var pulse := fposmod(_elapsed * 1.2 + i / 3.0, 1.0)
			draw_arc(Vector2(8, -43), 3 + pulse * 12, -1.45, -0.1, 8, Color(GOLD, 1 - pulse), 1.2)
	draw_set_transform(Vector2.ZERO)

func _draw_bubble(anchor: Vector2) -> void:
	# Reserve another 36 world pixels at the left edge for the receiver portrait.
	var remote := has_portrait(dialogue[line])
	var left := 46 if remote else 82
	# Leave the lookout clear as Rys jumps down beside the first call.
	var lookout := remote and direction > 0
	var offset := 36 if lookout else 0
	var center := clampf(anchor.x + offset, _camera.global_position.x - left, _camera.global_position.x + 82)
	var tail := (anchor.x - center) * 3
	var top := maxf(anchor.y - (84 if lookout else 60), _camera.global_position.y - 94)
	draw_speech(self, Vector2(center, top), dialogue[line], _remaining, tail, 1.0 / 3.0)

static func hero_region(speaker: String) -> Rect2:
	return Rect2(0 if speaker == "SOVA" else 48, 0, 48, 48)

static func has_portrait(beat: Array) -> bool:
	return beat.size() > 3 and beat[0] in PORTRAIT_ROWS

static func portrait_region(beat: Array, remaining: float) -> Rect2:
	if not has_portrait(beat):
		return Rect2()
	var cue: float = beat[3]
	var reaction := cue > 0.0 and float(beat[2]) - remaining >= cue
	return Rect2(48 * int(reaction), 48 * PORTRAIT_ROWS[beat[0]], 48, 48)

static func draw_speech(canvas: CanvasItem, origin: Vector2, beat: Array, remaining: float, tail: float, zoom: float) -> void:
	var speaker: String = beat[0]
	var words: String = beat[1]
	var accent: Color = HERO_COLORS.get(speaker, GOLD)
	canvas.draw_set_transform(origin, 0, Vector2.ONE * zoom)
	var bubble := PackedVector2Array([
		Vector2(-300, 34), Vector2(300, 34), Vector2(300, 44), Vector2(310, 44),
		Vector2(310, 130), Vector2(300, 130), Vector2(300, 140),
		Vector2(tail + 30, 140), Vector2(tail, 169), Vector2(tail - 6, 140),
		Vector2(-300, 140), Vector2(-300, 130), Vector2(-310, 130),
		Vector2(-310, 44), Vector2(-300, 44), Vector2(-300, 34),
	])
	canvas.draw_colored_polygon(bubble, Color("#fff1cc"))
	canvas.draw_polyline(bubble, INK, 5)
	var source := portrait_region(beat, remaining)
	if source.has_area():
		canvas.draw_rect(Rect2(-415, 31, 110, 112), INK)
		canvas.draw_rect(Rect2(-410, 37, 100, 100), accent)
		canvas.draw_texture_rect_region(CALLERS, Rect2(-408, 39, 96, 96), source)
	var local_hero := speaker in HERO_COLORS
	var extra := 36 if local_hero else 0
	canvas.draw_rect(Rect2(-284, 4, 114 + extra, 42), INK)
	canvas.draw_rect(Rect2(-284, 4, 5, 42), accent)
	if local_hero:
		canvas.draw_texture_rect_region(PARTNERS, Rect2(-276, 7, 36, 36), hero_region(speaker))
	canvas.draw_string(DISPLAY, Vector2(-268 + extra, 36), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 31, accent)
	var baseline := 86 if words.contains("\n") else 105
	canvas.draw_multiline_string(LETTERS, Vector2(-284, baseline), words, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, -1, INK)
	canvas.draw_set_transform(Vector2.ZERO)
