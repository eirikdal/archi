# res://scripts/components/Health.gd
extends Node
class_name Health

signal health_changed(current: int, max: int)
signal damaged(amount: int)
signal died
signal shield_changed

var shielded := false

@export var max_health: int = 100 : set = _set_max
var current: int

@export var invuln_time: float = 0.0 # seconds
var damage_enabled: bool = true
var _invulnerable_remaining: float = 0.0
var _dead: bool = false

func _ready() -> void:
	current = max_health
	emit_signal("health_changed", current, max_health)

func _set_max(v: int) -> void:
	max_health = max(1, v)
	if current > max_health:
		current = max_health
	emit_signal("health_changed", current, max_health)

func _physics_process(delta: float) -> void:
	_invulnerable_remaining = maxf(0.0, _invulnerable_remaining - delta)

func apply_damage(amount: int) -> bool:
	if amount <= 0 or not damage_enabled or _dead or _invulnerable_remaining > 0.0:
		return false
	if shielded:
		shielded = false
		set_invulnerable(invuln_time)
		shield_changed.emit()
		return true
	current = clamp(current - amount, 0, max_health)
	_dead = current == 0
	if not _dead and invuln_time > 0.0:
		set_invulnerable(invuln_time)
	emit_signal("damaged", amount)
	emit_signal("health_changed", current, max_health)
	if _dead:
		emit_signal("died")
	return true

func grant_shield() -> void:
	if not shielded and not _dead:
		shielded = true
		shield_changed.emit()

func heal(amount: int) -> void:
	if amount <= 0 or _dead or current == max_health:
		return
	current = clamp(current + amount, 0, max_health)
	emit_signal("health_changed", current, max_health)

func set_invulnerable(duration: float) -> void:
	_invulnerable_remaining = maxf(_invulnerable_remaining, duration)
