extends Control
## Plays between a packed garage and the next playable stop.
const Campaign := preload("res://scripts/Campaign.gd")
const Radio := preload("res://scenes/ForestRadio.gd")
const Map := preload("res://scenes/TravelMap.gd")
const Garage := preload("res://art/night/garage.png")
const Coach := preload("res://scenes/BridgeEpilogue.gd")
const Crew := preload("res://scenes/Player.tscn")
const BOARD_TIME := 1.65

var destination: int
var elapsed := 0.0
var line := -1
var remaining := 0.0
var call: Array
var chart: Map
var _leaving := false
var _crew: Array[AnimatedSprite2D] = []
var _speech := AudioStreamPlayer.new()
var _engine := AudioStreamPlayer.new()


static func depart(host: Node, stop: int) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 30
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	host.process_mode = Node.PROCESS_MODE_DISABLED
	host.get_viewport().gui_release_focus()
	host.add_child(layer)
	var trip := new()
	trip.name = "BusTrip"
	trip.destination = stop
	layer.add_child(trip)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	call = Campaign.STOPS[destination].call
	var source := Crew.instantiate()
	var sova := (source.get_node("GFX/AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
	source.free()
	for frames: SpriteFrames in [sova, PlayerBase.make_rys_frames(sova)]:
		var hero := AnimatedSprite2D.new()
		hero.sprite_frames = frames
		add_child(hero)
		hero.play("breathe_idle")
		_crew.append(hero)
	for sound in [_speech, _engine]:
		sound.bus = &"Effects"
		add_child(sound)
	_engine.stream = Coach.engine_loop()
	_engine.volume_db = -20
	_next_line()
	_update_crew()


func _next_line() -> void:
	line += 1
	if line == call.size():
		_engine.play()
		remaining = BOARD_TIME
		for hero in _crew:
			hero.play("running")
		return
	remaining = call[line][2]
	_speech.stream = Radio.RADIO if call[line][0] == "OLHA" else Radio.CHIRP
	_speech.pitch_scale = 1.2 if call[line][0] == "RYS" else 1.0
	_speech.play()


func _physics_process(delta: float) -> void:
	if _leaving:
		return
	elapsed += delta
	if chart:
		chart.advance(elapsed)
		_engine.pitch_scale = 0.96 + 0.12 * sin(elapsed * 3.0)
		_engine.volume_db = -19.0 - 22.0 * smoothstep(Map.DURATION - 1.0, Map.DURATION, elapsed)
		if elapsed >= Map.DURATION:
			_arrive()
		return
	remaining -= delta
	if remaining <= 0:
		if line == call.size():
			_show_map()
			return
		_next_line()
	_update_crew()
	queue_redraw()


func _update_crew() -> void:
	for i in _crew.size():
		var t := smoothstep(0.0, BOARD_TIME - 0.2, BOARD_TIME - remaining - i * 0.16) if line == call.size() else 0.0
		var hero := _crew[i]
		hero.position = Vector2(388 + i * 192, 489 + i * 14).lerp(Vector2(733, 283), t)
		hero.scale = Vector2.ONE * lerpf(0.5, 0.14, t)
		hero.modulate.a = 1.0 - smoothstep(0.8, 1.0, t)


func _show_map() -> void:
	elapsed = 0.0
	_speech.stop()
	if not _engine.playing:
		_engine.play()
	for hero in _crew:
		hero.hide()
	chart = Map.new()
	add_child(chart)
	chart.begin(destination)
	queue_redraw()


func _arrive() -> void:
	_leaving = true
	start_ride(get_tree(), destination)


static func start_ride(tree: SceneTree, stop: int) -> void:
	var scene := load(Campaign.STOPS[stop].scene) as PackedScene
	var game := scene.instantiate()
	game.on_bus = stop == 1
	tree.change_scene_to_node.call_deferred(game)


func _input(event: InputEvent) -> void:
	if _leaving or not InputControls.current.focused:
		return
	if event.is_action_pressed("ui_cancel"):
		_leaving = true
		get_tree().change_scene_to_file.call_deferred("res://ui/MainMenu.tscn")
	elif event.is_action_pressed("skip_scene"):
		if chart:
			_arrive()
		else:
			_show_map()
	else:
		return
	get_viewport().set_input_as_handled()


func _draw() -> void:
	if chart:
		return
	draw_texture_rect(Garage, Rect2(Vector2.ZERO, size), false)
	_draw_radio()
	var lit := smoothstep(0.0, 0.4, elapsed) if line == call.size() or call[line][0] == "PETRO" else 0.0
	for x in [810, 855]:
		draw_circle(Vector2(x, 285), 15, Color(1, 0.75, 0.3, 0.16 * lit))
		draw_circle(Vector2(x, 285), 4, Color(1, 0.9, 0.6, lit))
		draw_colored_polygon(PackedVector2Array([Vector2(x, 285), Vector2(x-65, 421), Vector2(x+10, 421)]),
			Color(1, 0.75, 0.42, 0.09 * lit))
	for hero in _crew:
		var radius := 114.0 * hero.scale.x
		draw_rect(Rect2(hero.position.x - radius, hero.position.y + 123 * hero.scale.y, radius * 2, 8), Color("#1011277d"))
	if line < call.size():
		var speaker: String = call[line][0]
		var origin := Vector2(478, 94)
		var tail := -238.0
		if speaker == "RYS":
			origin = Vector2(554, 230)
			tail = 20.0
		elif speaker == "PETRO":
			origin = Vector2(746, 63)
			tail = 76.0
		Radio.draw_speech(self, origin, call[line], remaining, tail, 1.08)
	draw_rect(Rect2(0, 589, 1152, 59), Radio.INK)
	draw_string(Radio.DISPLAY, Vector2(40, 628), "%s   /   PETRO'S GARAGE" % Campaign.STOPS[destination-1].city,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 31, Radio.GOLD)
	draw_string(Radio.LETTERS, Vector2(958, 626), InputControls.current.prompt("ENTER   SKIP", "SOUTH   SKIP"), HORIZONTAL_ALIGNMENT_RIGHT, 156, 25, Color("#fff1cc"))


func _draw_radio() -> void:
	draw_set_transform(Vector2(220, 336))
	draw_rect(Rect2(-32, -33, 64, 34), Radio.INK)
	draw_rect(Rect2(-29, -30, 58, 26), Color("#445662"))
	draw_rect(Rect2(-25, -26, 30, 12), Radio.INK)
	draw_rect(Rect2(-22, -23, 24, 6), Radio.GOLD)
	for i in 4:
		draw_rect(Rect2(9 + 4*i, -27, 2, 19), Radio.INK)
	draw_line(Vector2(-24, -31), Vector2(-36, -66), Radio.INK, 4)
	if line < call.size() and call[line][0] == "OLHA":
		for i in 3:
			var t := fposmod(elapsed * 1.6 + i / 3.0, 1.0)
			draw_arc(Vector2(-36,-66), 6 + 36*t, -2.8, -1.3, 14, Color(Radio.GOLD, 1.0-t), 3)
	draw_set_transform(Vector2.ZERO)
