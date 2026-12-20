extends Camera2D

## Keep the bridge steady through jumps. Frame both fighters when they are close.
@export var opponent: Node2D
@export var max_lead := 78.0
@export var follow_speed := 8.0
@onready var player := get_parent() as Node2D

func _ready() -> void:
	top_level = true
	global_position = Vector2(_target_x(), -42)

func _target_x() -> float:
	var x := player.global_position.x
	if is_instance_valid(opponent):
		x += clampf((opponent.global_position.x - x) * 0.5, -max_lead, max_lead)
	return x

func _physics_process(delta: float) -> void:
	if player.is_physics_processing():
		global_position.x = lerpf(global_position.x, _target_x(), 1.0 - exp(-follow_speed * delta))
