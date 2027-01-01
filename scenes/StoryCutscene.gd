extends Control
## Rooftop and residence interludes. The world runs at three screen pixels per stage pixel.
signal finished

const Radio := preload("res://scenes/ForestRadio.gd")
const Stage := preload("res://scenes/StoryStage.gd")
const PROLOGUE := [
	["roof", 3.0, "LVIV, UKRAINE", "THE NIGHT THE PHONE LINES WENT QUIET"],
	["roof", 2.5, "RYS", "HOW LONG DO WE STAY UP HERE?", "ask"],
	["roof", 2.0, "SOVA", "TILL SOMEBODY CALLS.", "listen"],
	["roof", 3.3, "RYS", "AND IF THEY CALL FROM THE OTHER\nSIDE OF THE COUNTRY?", "far"],
	["roof", 1.6, "SOVA", "WE GO.", "go"],
	["roof", 3.6, "RYS", "GOOD. I TOLD THEM WE WOULD.", "promise"],
	["signal", 1.2, "", ""],
]
const TABLE := [
	["later", 3.7, "", "MEANWHILE, SOMEWHERE IN RUSSIA...\nAT AN UNDISCLOSED LOCATION"],
	["desk", 3.4, "THE PRESIDENTIAL RESIDENCE", "PREVIOUSLY DISCLOSED BY SEVERAL ARCHITECTS.", "back"],
	["desk", 1.5, "VELIKIN", "GENERAL?"],
	["across", 6.5, "GERASIMKIN", "YES, MR PRESIDENT."],
	["staff", 4.7, "GERASIMKIN", "BRIDGE INTACT. FINAL EVACUATION VEHICLE\nDESTROYED TWENTY MINUTES AGO."],
	["staff", 1.5, "BLINOV", "GENERAL.", "interrupt"],
	["staff", 2.2, "GERASIMKIN", "I AM BRIEFING THE PRESIDENT.", "briefing"],
	["staff", 2.5, "BLINOV", "THEN THIS IS AN EXCELLENT TIME.", "offer"],
	["staff", 2.1, "GERASIMKIN", "WHEN WAS THIS TAKEN?", "inspect"],
	["staff", 1.8, "BLINOV", "EIGHT MINUTES AGO.", "eight"],
	["staff", 1.7, "GERASIMKIN", "ARE YOU SURE?", "doubt"],
	["staff", 1.9, "BLINOV", "ABOUT THE PHOTOGRAPH?", "clarify"],
	["staff", 3.2, "GERASIMKIN", "ABOUT MATHEMATICS.", "math"],
	["desk", 1.9, "VELIKIN", "MAY I SEE IT?", "point"],
	["walk", 3.4, "", "", "depart"],
	["later", 2.1, "", "ELEVEN MINUTES LATER"],
	["approach", 2.5, "", ""],
	["photo", 1.9, "VELIKIN", "WHO ARE THEY?"],
	["photo", 2.4, "BLINOV", "SO FAR WE HAVE 'LEFT' AND 'RIGHT'."],
	["bus", 1.7, "VELIKIN", "AND THIS?"],
	["bus", 1.4, "BLINOV", "A BUS."],
	["arrival", 1.6, "", ""],
	["arrival", 3.0, "BLINOV", "ALLEGEDLY.", "allegedly"],
	["arrival", 2.6, "VELIKIN", "THOSE TWO STOPPED A TANK?", "point"],
	["arrival", 2.4, "VELIKIN", "GENERAL, FIND ME LEFT AND RIGHT.", "point"],
	["again", 1.6, "", ""],
	["flowers", 2.6, "VELIKIN", "NEVER MIND. GET ME THE CHEF.", "dismiss"],
	["flowers", 2.3, "VELIKIN", "HE CAN FIND ANYONE."],
	["kitchen", 2.1, "GRUBOV", "THESE ARE NOT ROASTED!"],
	["kitchen", 2.7, "GRUBOV", "THESE ARE BOILED WITH AMBITION!", "boiled"],
	["ring", 1.3, "", ""],
	["answer", 4.5, "GRUBOV", "GOOD EVENING. HOW MANY IN YOUR PARTY?"],
]
# Hard cuts between the ends of the table. The audience knows the distance.
const BREAKFAST := [
	["staff", 2.7, "BLINOV", "KYIV. LEFT AND RIGHT AGAIN.", "offer"],
	["staff", 2.1, "GERASIMKIN", "LEFT IS ON THE RIGHT.", "inspect"],
	["staff", 2.3, "BLINOV", "I'VE STARTED A SECOND FILE.", "clarify"],
	["staff", 2.8, "BLINOV", "SAME BUS. SAME PLATE.", "math"],
	["desk", 3.0, "VELIKIN", "I SIGNED THE REPORT THAT SAID\nWE DESTROYED IT.", "back"],
	["staff", 3.25, "BLINOV", "A VERY COMMON PLATE.", "clarify"],
	["staff", 2.6, "BLINOV", "THE CHEF'S BILL FOR FINDING THEM.", "offer"],
	["desk", 2.4, "VELIKIN", "PAY HIM WHEN HE STOPS THEM.", "page"],
]
# Optional at the parked bus. Only Olha speaks into the set.
const DISPATCH := [
	["dispatch", 4.5, "NADIA", "POLTAVA DEPOT. ROOM FOR A FEW?", "loose"],
	["dispatch", 3.5, "OLHA", "OLHA HERE. HOW MANY IS A FEW?", "answer"],
	["dispatch", 3.0, "NADIA", "FORTY-THREE. WHO'S DRIVING?", "count"],
	["dispatch", 3.0, "OLHA", "PETRO. TWELVE SEATS.", "seats"],
	["dispatch", 3.2, "NADIA", "DID HE COUNT HIS OWN AGAIN?", "look"],
	["dispatch", 3.0, "PETRO", "I WAS SITTING DOWN.", "protest"],
	["dispatch", 3.6, "NADIA", "I'LL RING THE OTHER DRIVERS.", "drivers"],
]
# Keep actor IDs for staging, sound and color. Officials speak by office.
const TITLES := {
	"VELIKIN": "PRESIDENT", "GERASIMKIN": "GENERAL",
	"BLINOV": "SECRETARY", "FOREIGN MINISTER": "MINISTER", "GRUBOV": "CHEF",
}
const COLORS := {
	"OLHA": Color("#ffa271"), "NADIA": Color("#ceb4ff"), "PETRO": Radio.GOLD,
	"SOVA": Color("#80c6ff"), "RYS": Color("#ffdf62"), "BLINOV": Color("#ceb4ff"),
	"GERASIMKIN": Color("#98e2c4"), "GRUBOV": Color("#ffa271"), "VELIKIN": Color("#ff9691"),
}
var _stick_held := false
var pit := preload("res://scenes/PoltavaStory.gd").new()
var beats: Array
var index := -1
var _hold := 0.0
var elapsed := 0.0
var stage := Stage.new()
const TOOL_CLICK := preload("res://art/effects/depot_steel.wav")
const POLISH_REVEAL := 1.6
var _sound := AudioStreamPlayer.new()
var _opening := false
var _held := true
var _done := false
var _paused := false


static func play(host: Node, opening: bool, residence: Array = TABLE) -> Control:
	var layer := CanvasLayer.new()
	layer.layer = 22
	host.add_child(layer)
	var scene := new()
	scene.name = "StoryCutscene"
	scene._opening = opening
	scene.beats = PROLOGUE if opening else residence
	layer.add_child(scene)
	scene.finished.connect(layer.queue_free)
	return scene


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	var screen := SubViewport.new()
	screen.size = Vector2i(384, 168)
	screen.disable_3d = true
	screen.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(screen)
	screen.add_child(stage)
	_sound.bus = &"Effects"
	add_child(_sound)
	_advance()


# The authored time directs the action. Give readers the final pose for any extra time.
static func hold_seconds(beat: Array) -> float:
	var words: String = beat[3]
	if words.is_empty():
		return beat[1]
	var reading := maxf(3.0, 1.0 + words.length() / 13.0)
	return maxf(beat[1], reading)


func _advance() -> void:
	index += 1
	if index == beats.size():
		_finish()
		return
	var beat: Array = beats[index]
	elapsed = 0
	_hold = hold_seconds(beat)
	stage.shot = beat[0]
	stage.time = 0
	stage.voice = beat[2]
	stage.action = beat[4] if beat.size() > 4 else ""
	stage.queue_redraw()
	queue_redraw()
	if stage.action in ["accept","shine"]:
		return
	if stage.shot in ["ring", "signal"]:
		_sound.stream = Radio.RADIO
		_sound.pitch_scale = 1.55 if stage.shot == "ring" else 1.0
	elif stage.voice in COLORS:
		_sound.stream = Radio.CHIRP
		_sound.pitch_scale = 0.78 if stage.voice in ["VELIKIN", "GRUBOV"] else 1.15
	else:
		return
	_sound.volume_db = -9
	_sound.play()


func _finish() -> void:
	_done = true
	_sound.stop()
	# South also jumps. Let its press leave the input buffer before spawning Sova.
	if _opening:
		await get_tree().physics_frame
		await get_tree().physics_frame
	hide()
	finished.emit()


func _physics_process(delta: float) -> void:
	if _done or _paused or not InputControls.current.focused:
		return
	if not Input.is_action_pressed("skip_scene"):
		_held = false
	if stage.action in ["accept","shine"]:
		for cue: float in [0.62,1.98]:
			if elapsed < cue and elapsed + delta >= cue and (cue < 1 or stage.action == "shine"):
				_sound.stream = TOOL_CLICK
				_sound.pitch_scale = 1.14 if stage.action == "shine" else 1.0
				_sound.volume_db = -16
				_sound.play()
	elapsed += delta
	stage.time = minf(elapsed, beats[index][1])
	stage.clock += delta
	stage.queue_redraw()
	if elapsed >= _hold and stage.action != "choose":
		_advance()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if _done or not InputControls.current.focused:
		return
	if stage.action == "choose" and event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_X:
		if absf(event.axis_value) < 0.24:
			_stick_held = false
		elif absf(event.axis_value) > 0.55 and not _stick_held:
			_stick_held = true
			pit.select_tool(self, signi(int(event.axis_value * 10)))
		return
	if event.is_action_pressed("ui_cancel") and _opening:
		get_tree().reload_current_scene.call_deferred()
	elif event.is_action_pressed("pause") and _opening:
		_paused = not _paused
		queue_redraw()
	elif _paused:
		pass
	elif stage.action == "choose" and (event.is_action_pressed("move_left") or event.is_action_pressed("move_right")):
		pit.select_tool(self, -1 if event.is_action_pressed("move_left") else 1)
	elif stage.action == "loose" and event.is_action_pressed("ui_down"):
		stage.wedged = true
	elif event.is_action_pressed("skip_scene") and not _held:
		_finish()
	elif (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_SPACE
			or event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_X):
		if stage.action == "choose":
			pit.select_tool(self, 0)
		elif elapsed > 0.18:
			_advance()
	else:
		return
	get_viewport().set_input_as_handled()


func _draw() -> void:
	if _done:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Radio.INK)
	var beat: Array = beats[index]
	var speaker: String = beat[2]
	var words: String = beat[3]
	if stage.action == "shine" and elapsed < POLISH_REVEAL:
		words = ""
		speaker = ""
	var color: Color = COLORS.get(speaker, Radio.GOLD)
	if stage.shot == "later" or _paused:
		var card := "PAUSED" if _paused else words
		var lines := card.split("\n")
		for i in lines.size():
			var y := 336 + 60 * i - 30 * (lines.size() - 1)
			draw_string(Radio.DISPLAY, Vector2(0, y), lines[i], HORIZONTAL_ALIGNMENT_CENTER, 1152, 44, Radio.GOLD)
	else:
		draw_texture_rect(stage.get_viewport().get_texture(), Rect2(0, 0, 1152, 504), false)
		draw_rect(Rect2(0, 504, 1152, 3), Color("#664635"))
		draw_string(Radio.LETTERS, Vector2(48, 544), TITLES.get(speaker, speaker), HORIZONTAL_ALIGNMENT_LEFT, -1, 29, color)
		var y := 590
		for text in words.split("\n"):
			draw_string(Radio.LETTERS, Vector2(48, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#fff1d6"))
			y += 40
	pit.overlay(self, stage.action)
	if stage.action == "loose" and not stage.wedged:
		draw_string(Radio.LETTERS, Vector2(0, 466), "RYS   /   DOWN   WEDGE LID WITH NUT", HORIZONTAL_ALIGNMENT_CENTER, 1152, 27, Radio.GOLD)
	var hint := InputControls.current.prompt("SPACE  NEXT    ENTER  SKIP", "WEST  NEXT    SOUTH  SKIP")
	if stage.action == "choose":
		var directions := "LEFT / RIGHT" if OS.has_feature("web") else "← →"
		hint = directions + InputControls.current.prompt("  CHOOSE    SPACE  USE    ENTER  SKIP", "  CHOOSE    WEST  USE    SOUTH  SKIP")
	draw_string(Radio.LETTERS, Vector2(0, 542), "START  RESUME" if _paused else hint, HORIZONTAL_ALIGNMENT_RIGHT, 1104, 23, Color("#abc1d3"))
