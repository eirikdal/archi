extends Node2D

enum RoundState { ACTIVE, TANK_FALLING, PLAYER_FALLING, RESULTS, LEAVING }

const MENU_SCENE := "res://ui/MainMenu.tscn"

@onready var player: PlayerBase = $Player
@onready var tank: SteamTankBoss = $SteamTankBoss
@onready var player_health: Health = $Player/Health
@onready var tank_health: Health = $SteamTankBoss/Health
@onready var result: CanvasLayer = $RoundResult
@onready var title: Label = $RoundResult/%ResultTitle
@onready var detail: Label = $RoundResult/%ResultDetail
@onready var retry_button: Button = $RoundResult/%RetryButton
@onready var menu_button: Button = $RoundResult/%MenuButton

var _round_state: RoundState = RoundState.ACTIVE
var _result_input_ready: bool = false
var _fall_tween: Tween


func _ready() -> void:
	Engine.time_scale = 1.0
	player_health.died.connect(_on_player_died)
	tank_health.died.connect(_on_tank_died)
	tank.defeated.connect(_on_tank_defeated)
	retry_button.pressed.connect(_retry)
	menu_button.pressed.connect(_return_to_menu)
	result.hide()


func _stop_combat() -> void:
	# Both health components are disabled immediately, including for deferred hits.
	player_health.damage_enabled = false
	tank_health.damage_enabled = false
	player.set_combat_enabled(false)
	for child in get_children():
		if child is Bullet or child is TankShell:
			child.set_physics_process(false)
			child.hide()
			for sound in child.find_children("*", "AudioStreamPlayer2D", true, false):
				(sound as AudioStreamPlayer2D).stop()
			child.queue_free()


func _on_tank_died() -> void:
	if _round_state != RoundState.ACTIVE:
		return
	_round_state = RoundState.TANK_FALLING
	_stop_combat()


func _on_tank_defeated() -> void:
	if _round_state == RoundState.TANK_FALLING:
		_show_result(true)


func _on_player_died() -> void:
	if _round_state != RoundState.ACTIVE:
		return
	_round_state = RoundState.PLAYER_FALLING
	_stop_combat()
	tank.stop_combat()
	var graphics: Node2D = player.get_node("GFX")
	_fall_tween = create_tween().set_ignore_time_scale(true).set_parallel()
	_fall_tween.tween_property(graphics, "rotation_degrees", -70.0 * signf(graphics.scale.x), 0.35)
	_fall_tween.tween_property(graphics, "modulate", Color(0.55, 0.52, 0.65, 0.8), 0.35)
	_fall_tween.chain().tween_callback(_on_player_fall_finished)


func _on_player_fall_finished() -> void:
	_fall_tween = null
	if _round_state == RoundState.PLAYER_FALLING:
		_show_result(false)


func _show_result(won: bool) -> void:
	_round_state = RoundState.RESULTS
	Engine.time_scale = 1.0
	title.text = "Victory" if won else "Defeat"
	title.modulate = Color("#e7bd68") if won else Color("#fa8e7d")
	detail.text = "Steam tank destroyed" if won else "Sova has fallen"
	result.show()
	retry_button.disabled = true
	menu_button.disabled = true
	_enable_result_input_if_released()


func _process(_delta: float) -> void:
	if _round_state == RoundState.RESULTS and not _result_input_ready:
		_enable_result_input_if_released()


func _enable_result_input_if_released() -> void:
	if Input.is_action_pressed("ui_accept") or Input.is_physical_key_pressed(KEY_R):
		return
	_result_input_ready = true
	retry_button.disabled = false
	menu_button.disabled = false
	retry_button.grab_focus()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return_to_menu()
	elif _round_state == RoundState.RESULTS and _result_input_ready and event is InputEventKey:
		if event.pressed and not event.echo and (event.physical_keycode == KEY_R or event.keycode == KEY_R):
			get_viewport().set_input_as_handled()
			_retry()


func _retry() -> void:
	if _round_state != RoundState.RESULTS or not _result_input_ready:
		return
	_round_state = RoundState.LEAVING
	Engine.time_scale = 1.0
	get_tree().reload_current_scene.call_deferred()


func _return_to_menu() -> void:
	if _round_state == RoundState.LEAVING:
		return
	_round_state = RoundState.LEAVING
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)


func _exit_tree() -> void:
	if _fall_tween:
		_fall_tween.kill()
		_fall_tween = null
	Engine.time_scale = 1.0
