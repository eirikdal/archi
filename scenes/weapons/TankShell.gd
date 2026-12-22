extends Area2D
class_name TankShell

const DEFAULT_SPEED := 360.0
@export var speed: float = DEFAULT_SPEED
@export var damage: int = 25
@export var lifetime: float = 2.5
@export var knockback: float = 0.0

# Assign these in the Inspector (WAV/OGG)
@export var launch_stream: AudioStream
@export var flight_stream: AudioStream     # loopable "whoosh" (optional)
@export var impact_stream: AudioStream

signal resolved(hit_player: bool)

var _resolved: bool = false
var _player: Node2D
var _dir: Vector2
var _alive: bool = true

@onready var col: CollisionShape2D = $CollisionShape2D
@onready var lifetime_timer: Timer = $Lifetime
@onready var trail: AnimatedSprite2D = $Trail
@onready var boom: AnimatedSprite2D = $Explosion
@onready var sfx_launch: AudioStreamPlayer2D = $SfxLaunch
@onready var sfx_flight: AudioStreamPlayer2D = $SfxFlight
@onready var sfx_impact: AudioStreamPlayer2D = $SfxImpact

func _ready() -> void:
	# Direction
	_dir = Vector2.RIGHT.rotated(rotation)
	_player = get_tree().get_first_node_in_group("player") as Node2D

	# VFX
	trail.visible = true
	trail.play("trail")
	boom.visible = false
	if not boom.animation_finished.is_connected(_on_boom_finished):
		boom.animation_finished.connect(_on_boom_finished)

	# Lifetime
	lifetime_timer.wait_time = lifetime
	if not lifetime_timer.timeout.is_connected(_on_Lifetime_timeout):
		lifetime_timer.timeout.connect(_on_Lifetime_timeout)
	lifetime_timer.start()

	# Collisions
	monitoring = true
	monitorable = true
	if not body_entered.is_connected(_on_body_hit):
		body_entered.connect(_on_body_hit)
	if not area_entered.is_connected(_on_area_hit):
		area_entered.connect(_on_area_hit)

	# --- Audio ---
	# Launch
	if launch_stream:
		# Leave the report at the barrel even when the shell is removed on impact.
		sfx_launch.reparent(get_tree().current_scene)
		sfx_launch.finished.connect(sfx_launch.queue_free)
		sfx_launch.stream = launch_stream
		sfx_launch.pitch_scale = randf_range(0.98, 1.03)
		sfx_launch.play()

	# Flight (optional)
	if flight_stream:
		sfx_flight.stream = flight_stream
		# ensure your asset is looped, or set stream.loop = true on import
		sfx_flight.pitch_scale = randf_range(0.97, 1.02)
		sfx_flight.play()

func _physics_process(delta: float) -> void:
	if _alive:
		global_position += _dir * speed * delta
		if not _resolved and is_instance_valid(_player):
			if (global_position.x - _player.global_position.x) * signf(_dir.x) > 17.0:
				_resolve(false)
				set_deferred("monitoring", false)

func _on_body_hit(body: Node) -> void:
	# Defer to exit the in/out signal lock
	call_deferred("_hit", body)

func _on_area_hit(a: Area2D) -> void:
	if a == self: return
	# Defer to exit the in/out signal lock
	call_deferred("_hit", a)

func _hit(target: Node) -> void:
	if not _alive or _resolved or is_queued_for_deletion(): return
	_alive = false

	# Damage/knockback
	if is_instance_valid(target):
		var health := target.get_node_or_null("Health") as Health
		var damaged := health.apply_damage(damage) if health else false
		if damaged and target is CharacterBody2D and health.current > 0:
			(target as CharacterBody2D).velocity += _dir * knockback
		_resolve(damaged)
	else:
		_resolve(false)

	# Stop further collisions & visuals (defer physics-state changes)
	col.set_deferred("disabled", true)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	trail.visible = false

	# Audio: stop flight, play impact
	if sfx_flight.playing:
		sfx_flight.stop()
	if impact_stream:
		sfx_impact.stream = impact_stream
		sfx_impact.pitch_scale = randf_range(0.97, 1.03)
		sfx_impact.play()

	# Explosion anim
	boom.visible = true
	boom.play("explosion")

func _on_boom_finished() -> void:
	queue_free()

func _on_Lifetime_timeout() -> void:
	_resolve(false)
	queue_free()


func _resolve(hit_player: bool) -> void:
	if _resolved:
		return
	_resolved = true
	resolved.emit(hit_player)
