extends Node
class_name InputControls

signal prompts_changed
signal input_interrupted(device: int)

const ALL_DEVICES := -1
const PAD_CONTROLS := "Left stick / D-pad  Move and crouch\nSouth  Jump    Down + South  Drop    East  Slide\nRT  Fire    West  Signature    North  Partner\nHold LT  Sova glide / release on gold\nTap LT  Rys claws / pounce\nLB  Sova    RB  Rys    Start  Pause\nStick / D-pad  Navigate    South  Select    East  Back"
const TRIGGER_NEUTRAL := 0.12
const FOCUS_ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"crouch", &"jump", &"slide", &"shoot",
	&"hero1", &"hero2", &"switch_partner", &"technique", &"signature", &"assist", &"pause", &"retry", &"skip_scene",
	&"ui_accept", &"ui_cancel", &"ui_up", &"ui_down", &"ui_left", &"ui_right",
]

static var current: InputControls

var using_pad := false
var focused := true
var _pad := ALL_DEVICES
var _trigger_values: Dictionary[int, float] = {}
var _trigger_gate: Dictionary[int, int] = {}
var _web_focus_callback: JavaScriptObject
var _browser: JavaScriptObject


func _enter_tree() -> void:
	current = self


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_connection_changed)
	if OS.has_feature("web"):
		_web_focus_callback = JavaScriptBridge.create_callback(_on_web_focus)
		_browser = JavaScriptBridge.get_interface("window")
		if _browser.owlboysObserveFocus:
			_browser.owlboysObserveFocus(_web_focus_callback)
			return
	get_window().focus_exited.connect(_set_focus.bind(false))
	get_window().focus_entered.connect(_set_focus.bind(true))


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion and event.axis == JOY_AXIS_TRIGGER_LEFT:
		_trigger_values[event.device] = event.axis_value
		if event.axis_value <= TRIGGER_NEUTRAL and _trigger_gate.has(event.device) and _neutral_trigger(event.device):
			_trigger_gate.erase(event.device)
		elif not focused and event.axis_value > TRIGGER_NEUTRAL:
			_trigger_gate[event.device] = 2
	if not focused:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed:
		_use_pad(event.device)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.55:
		_use_pad(event.device)
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		_set_pad_prompts(false)


func _process(_delta: float) -> void:
	if not focused or _trigger_gate.is_empty():
		return
	var connected := Input.get_connected_joypads()
	for device: int in _trigger_gate.keys():
		# Give reconnecting pads a couple of input polls. A neutral device may
		# report no axis event at all if it agrees with the engine's default zero.
		if _trigger_gate[device] > 0:
			_trigger_gate[device] -= 1
		elif device in connected and _neutral_trigger(device):
			_trigger_gate.erase(device)


func _neutral_trigger(device: int) -> bool:
	if _browser and _browser.owlboysReadLT:
		# The browser can sample a newly attached pad before its first axis event
		# reaches the engine. Its default zero does not imply a neutral trigger.
		var value: Variant = _browser.owlboysReadLT(device)
		if value != null:
			return float(value) <= TRIGGER_NEUTRAL
	return Input.get_joy_axis(device, JOY_AXIS_TRIGGER_LEFT) <= TRIGGER_NEUTRAL


func _use_pad(device: int) -> void:
	_pad = device
	_set_pad_prompts(true)


func _set_pad_prompts(enabled: bool) -> void:
	if using_pad != enabled:
		using_pad = enabled
		prompts_changed.emit()


func _on_connection_changed(device: int, connected: bool) -> void:
	if connected:
		_trigger_gate[device] = 2
	else:
		_trigger_values.erase(device)
		_trigger_gate[device] = 2
		input_interrupted.emit(device)
		if device == _pad:
			_reset_button_press()
			_set_pad_prompts(false)


func _on_web_focus(args: Array) -> void:
	_set_focus(bool(args[0]))


func _set_focus(active: bool) -> void:
	if focused == active:
		return
	focused = active
	if not active:
		cancel_gameplay()
		_reset_button_press()
		for action: StringName in FOCUS_ACTIONS:
			Input.action_release(action)


func _reset_button_press() -> void:
	# A button can lose its pending release when the window or pad goes away.
	var owner := get_viewport().gui_get_focus_owner() as BaseButton
	if owner:
		owner.release_focus()
		owner.grab_focus()


func cancel_gameplay() -> void:
	for device: int in _trigger_values:
		if _trigger_values[device] > TRIGGER_NEUTRAL:
			_trigger_gate[device] = 2
	input_interrupted.emit(ALL_DEVICES)


func can_start_technique(event: InputEvent) -> bool:
	return focused and (not event is InputEventJoypadMotion or not _trigger_gate.has(event.device))


func prompt(keyboard: String, pad: String) -> String:
	return pad if using_pad else keyboard
