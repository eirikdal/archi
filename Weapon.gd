# scripts/weapons/Weapon.gd
extends Node2D
class_name Weapon

signal fired
signal power_changed(power: String)

@export var bullet_scene: PackedScene
@export var fire_rate: float = 7.0
@export var muzzle_path: NodePath = ^"Muzzle"
@export var spawn_forward_px: float = 6.0
@export var shooter_root_path: NodePath    # optional: set to Player in Inspector

# --- Burst timing ---
@export var burst_on: float = 1.4
@export var burst_off: float = 0.2

var power := "Rifle"
var visual_offset := Vector2.ZERO:
	set(value):
		if visual_offset != value:
			visual_offset = value
			queue_redraw()
var _cooldown := 0.0
var _muzzle: Marker2D
var _shooter: CollisionObject2D            # the body to ignore (Player)
var _trigger_held := false
var _burst_phase: float = 0.0

const SHOT_SOUNDS := {
	"Rifle": preload("res://art/effects/ng_rifle.wav"),
	"Spread": preload("res://art/effects/ng_spread.wav"),
	"Freeze": preload("res://art/effects/ng_freeze.wav"),
	"PermaFrostFan": preload("res://art/effects/ng_fusion.wav"),
}
var _sound_rng := RandomNumberGenerator.new()
@onready var _sfx: AudioStreamPlayer2D = $SFX_MachineGun

func _ready() -> void:
	_resolve_shooter()
	_resolve_muzzle()

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
	if _trigger_held:
		var cycle := burst_on + burst_off
		if cycle > 0.0:
			_burst_phase = fmod(_burst_phase + delta, cycle)

func set_shooter(node: Node) -> void:
	# Call this from Player.gd for 100% correctness
	if node is CollisionObject2D:
		_shooter = node

func set_trigger(held: bool) -> void:
	if held == _trigger_held:
		return
	_trigger_held = held
	_burst_phase = 0.0
	if not held:
		# Clear cooldown so the next press feels snappy.
		_cooldown = 0.0

func _in_burst_window() -> bool:
	if not _trigger_held:
		return false
	return _burst_phase < burst_on

func try_fire() -> void:
	# The gameplay clock drives the burst independently of audio playback.
	if not _in_burst_window():
		return

	# --- your existing fire-rate throttle ---
	if _cooldown > 0.0 or bullet_scene == null:
		return
	_cooldown = 1.0 / max(fire_rate, 0.001)

	_fire_volley(power, [0.0, -12.0, 12.0] if power in ["Spread", "PermaFrostFan"] else [0.0])

func fire_wing_burst() -> void:
	if bullet_scene != null:
		_fire_volley("WingBurst", [0.0, -10.0, 10.0, -20.0, 20.0])

func _fire_volley(kind: String, angles: Array) -> void:
	var basis_x := (_muzzle.global_transform.x if _muzzle else global_transform.x).normalized()
	var spawn_pos := (_muzzle.global_position if _muzzle else global_position) + basis_x * spawn_forward_px
	# Pellets from one trigger pulse share their hit record. Even at point-blank
	# range, each target takes the same single hit as it would from the rifle.
	var volley_hits := {}
	for angle: float in angles:
		var bullet := bullet_scene.instantiate() as Bullet
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = spawn_pos
		bullet.configure_power(kind, volley_hits)
		bullet.setup(basis_x.rotated(deg_to_rad(angle)), _shooter)
		bullet.align_launch(to_global(visual_offset) - global_position)
	var report: AudioStream = SHOT_SOUNDS.get("Spread" if kind == "WingBurst" else kind, SHOT_SOUNDS["Rifle"])
	if _sfx.stream != report:
		_sfx.stream = report
	_sfx.pitch_scale = _sound_rng.randf_range(0.94, 1.06)
	_sfx.play()
	fired.emit()

func stop_sound() -> void:
	_sfx.stop()

func set_power(new_power: String) -> void:
	power = new_power
	queue_redraw()
	power_changed.emit(power)

static func power_color(kind: String) -> Color:
	match kind:
		"Spread": return Color("#ffbe65")
		"WingBurst": return Color("#ffd275")
		"Freeze": return Color("#8ae9ff")
		"PermaFrostFan": return Color("#b8fff1")
		_: return Color("#ffac38")

func _draw() -> void:
	if power == "Rifle":
		return
	draw_set_transform(visual_offset)
	var color := power_color(power)
	draw_rect(Rect2(-7, -2, 12, 4), Color("#16283d"))
	draw_rect(Rect2(-4, -2, 7, 2), color)
	draw_rect(Rect2(3, -1, 4, 2), color)
	if power in ["Spread", "PermaFrostFan"]:
		draw_rect(Rect2(3, -4, 4, 2), color)
		draw_rect(Rect2(3, 2, 4, 2), color)

func _resolve_muzzle() -> void:
	_muzzle = null
	if String(muzzle_path) != "" and has_node(muzzle_path):
		_muzzle = get_node(muzzle_path) as Marker2D
	if _muzzle == null:
		var found := find_child("Muzzle", true, false)
		if found and found is Marker2D:
			_muzzle = found
	if _muzzle == null:
		push_warning('Weapon: No Muzzle found; using Weapon transform.')

func _resolve_shooter() -> void:
	# 1) Inspector override
	if shooter_root_path != NodePath() and has_node(shooter_root_path):
		var n := get_node(shooter_root_path)
		if n is CollisionObject2D:
			_shooter = n
			return

	# 2) Walk up to find the first CollisionObject2D (Player, usually)
	var p := get_parent()
	while p:
		if p is CollisionObject2D:
			_shooter = p
			return
		p = p.get_parent()

	# 3) If nothing found, warn (bullets may hit the weapon)
	_shooter = null
	push_warning("Weapon: Shooter not resolved; set shooter_root_path or call set_shooter(self) from Player.")
