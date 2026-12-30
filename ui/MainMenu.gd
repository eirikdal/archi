extends Control

const Story := preload("res://scenes/StoryCutscene.gd")
const GAME_SCENE_PATH := "res://scenes/Game.tscn"
const Campaign := preload("res://scripts/Campaign.gd")
const Gear := preload("res://scripts/Gear.gd")
const BusTrip := preload("res://scenes/BusTrip.gd")
@onready var continue_button: Button = %ContinueButton
@onready var board: VBoxContainer = %Board
@onready var start_button: Button = %StartButton
@onready var options_button: Button = %OptionsButton
@onready var quit_button: Button = %QuitButton
@onready var options_panel: PanelContainer = %OptionsPanel
@onready var fullscreen_check: CheckBox = %FullscreenCheck
@onready var master_volume: HSlider = %MasterVolume
@onready var back_button: Button = %BackButton

var _leaving := false
var _clock := 0.0
@onready var backdrop: TextureRect = $BG

func _ready() -> void:
	get_window().title = "Owlboys: Night Shift"
	backdrop.draw.connect(_draw_night)
	%PadControls.text = "CONTROLLER\n" + InputControls.PAD_CONTROLS
	quit_button.visible = not OS.has_feature("web")
	var actions: Array[Button] = [start_button, options_button]
	Gear.load_profile()
	if Gear.last_cleared >= 0:
		var stop := mini(Gear.last_cleared + 1, Campaign.STOPS.size() - 1)
		var action := "CONTINUE" if Gear.last_cleared < stop else "REPLAY"
		continue_button.text = action + "   •   " + Campaign.STOPS[stop].city
		continue_button.show()
		continue_button.pressed.connect(_continue.bind(stop))
		actions.push_front(continue_button)
	if quit_button.visible:
		actions.append(quit_button)
	for i in actions.size():
		var button := actions[i]
		button.mouse_entered.connect(button.grab_focus)
		button.focus_neighbor_top = button.get_path_to(actions[i - 1])
		button.focus_neighbor_bottom = button.get_path_to(actions[(i + 1) % actions.size()])
		button.focus_neighbor_left = button.focus_neighbor_top
		button.focus_neighbor_right = button.focus_neighbor_bottom
	start_button.pressed.connect(_on_start_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_on_back_pressed)
	fullscreen_check.set_pressed_no_signal(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	fullscreen_check.visible = not OS.has_feature("web")
	master_volume.set_value_no_signal(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	master_volume.value_changed.connect(_on_master_volume_changed)
	actions.front().grab_focus()

func _continue(stop: int) -> void:
	if _leaving:
		return
	_leaving = true
	BusTrip.depart(self, stop)

func _process(delta: float) -> void:
	_clock += delta
	backdrop.queue_redraw()

func _draw_night() -> void:
	# Map glints to the moonlit river and the handheld radio in the illustration.
	var source := backdrop.texture.get_size()
	var fit := maxf(size.x / source.x, size.y / source.y)
	backdrop.draw_set_transform((size - source * fit) / 2, 0, Vector2.ONE * fit)
	for i in 12:
		var t := _clock * 1.6 + i * 4.3
		var pos := Vector2(348 + (i * 113) % 240 + sin(t) * 6, 648 + (i * 31) % 52)
		backdrop.draw_rect(Rect2(pos, Vector2(6 + i % 4 * 3, 2)), Color(0.75, 0.88, 1, 0.4 * pow(maxf(0, sin(t)), 4)))
	# Two brief pulses between calls.
	var phase := fmod(_clock, 4.6)
	var light := 1.0 - smoothstep(0.04, 0.16, minf(absf(phase - 0.45), absf(phase - 0.83)))
	var led := Vector2(923, 764)
	backdrop.draw_circle(led, 9, Color(0.15, 0.035, 0.06, 0.90 * (1.0 - light)))
	backdrop.draw_circle(led, 17, Color(1, 0.13, 0.03, light * 0.17))
	backdrop.draw_circle(led, 4, Color(1, 0.8, 0.55, light))

func _on_start_pressed() -> void:
	if _leaving:
		return
	_leaving = true
	board.hide()
	get_viewport().gui_release_focus()
	var prologue := Story.play(self, true)
	prologue.finished.connect(func(): get_tree().change_scene_to_file.call_deferred(GAME_SCENE_PATH))

func _on_options_pressed() -> void:
	board.hide()
	$BoardCenter.anchor_top = 0.36
	$BoardCenter.anchor_right = 0.63
	options_panel.show()
	if fullscreen_check.visible:
		fullscreen_check.grab_focus()
	else:
		master_volume.grab_focus()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_back_pressed() -> void:
	options_panel.hide()
	$BoardCenter.anchor_top = 0.78
	$BoardCenter.anchor_right = 0.45
	board.show()
	start_button.grab_focus()

func _on_fullscreen_toggled(pressed: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if pressed else DisplayServer.WINDOW_MODE_WINDOWED)

func _on_master_volume_changed(db_value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), db_value)

func _input(event: InputEvent) -> void:
	if InputControls.current.focused and event.is_action_pressed("ui_cancel") and options_panel.visible:
		get_viewport().set_input_as_handled()
		_on_back_pressed()
