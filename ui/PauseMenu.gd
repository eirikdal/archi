extends CanvasLayer

signal leave_requested

@onready var resume: Button = %Resume
@onready var menu: Button = %Menu


func _ready() -> void:
	resume.pressed.connect(_close)
	menu.pressed.connect(_leave)


func open() -> void:
	InputControls.current.cancel_gameplay()
	show()
	resume.grab_focus()
	get_tree().paused = true


func _close() -> void:
	hide()
	get_tree().paused = false


func _leave() -> void:
	_close()
	leave_requested.emit()


func _input(event: InputEvent) -> void:
	if visible and InputControls.current.focused and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_close()
