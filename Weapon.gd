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
@export var burst_on: float = 1.10
@export var burst_off: float = 0.38

var power := "Rifle"
var slug := false
var visual_offset := Vector2.ZERO:
	set(value):
		if visual_offset != value:
			visual_offset = value
			queue_redraw()
var flash := 0.0:
	set(value):
		if flash != value:
			flash = value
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
	texture_filter = TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_resolve_shooter()
	_resolve_muzzle()

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
	if burst_on <= 0.0 or burst_off <= 0.0:
		_burst_phase = 0.0
	elif _burst_phase >= burst_on:
		# Once overheated, the full pause runs even if the trigger is released.
		_burst_phase += delta
		if _burst_phase >= burst_on + burst_off:
			_burst_phase = 0.0
	elif _trigger_held:
		_burst_phase = minf(burst_on, _burst_phase + delta)
	else:
		# Brief releases cannot reset a nearly exhausted burst for free.
		_burst_phase = maxf(0.0, _burst_phase - delta * burst_on / burst_off)

func set_shooter(node: Node) -> void:
	# Call this from Player.gd for 100% correctness
	if node is CollisionObject2D:
		_shooter = node

func set_trigger(held: bool) -> void:
	if held == _trigger_held:
		return
	_trigger_held = held

func burst_pause_remaining() -> float:
	if _burst_phase < burst_on or burst_off <= 0.0:
		return 0.0
	return 1.0 - (_burst_phase - burst_on) / burst_off

func _in_burst_window() -> bool:
	if not _trigger_held:
		return false
	return _burst_phase < burst_on

func precision_ready() -> bool:
	return _cooldown <= 0.0 and burst_pause_remaining() <= 0.0

func fire_precision() -> void:
	if not precision_ready():
		return
	_cooldown = 0.36
	_sfx.stream = SHOT_SOUNDS["Rifle"]
	_sfx.pitch_scale = 0.72
	_sfx.play()
	fired.emit()

func try_fire() -> void:
	# The gameplay clock drives the burst independently of audio playback.
	if not _in_burst_window():
		return

	# --- your existing fire-rate throttle ---
	if _cooldown > 0.0 or bullet_scene == null:
		return
	_cooldown = 1.0 / max(fire_rate, 0.001)

	_fire_volley(power, [0.0, -12.0, 12.0] if power in ["Spread", "PermaFrostFan"] else [0.0])

func _fire_volley(kind: String, angles: Array) -> void:
	var basis_x := (_muzzle.global_transform.x if _muzzle else global_transform.x).normalized()
	var spawn_pos := to_global(barrel_tip())
	# Pellets from one trigger pulse share their hit record. Even at point-blank
	# range, each target takes the same single hit as it would from the rifle.
	var volley_hits := {}
	for angle: float in angles:
		var bullet := bullet_scene.instantiate() as Bullet
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = spawn_pos
		bullet.configure_power(kind, volley_hits, slug)
		bullet.setup(basis_x.rotated(deg_to_rad(angle)), _shooter)
	var report: AudioStream = SHOT_SOUNDS.get(kind, SHOT_SOUNDS["Rifle"])
	if _sfx.stream != report:
		_sfx.stream = report
	_sfx.pitch_scale = _sound_rng.randf_range(0.76, 0.83) if slug else _sound_rng.randf_range(0.97, 1.05)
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
		"Freeze": return Color("#8ae9ff")
		"PermaFrostFan": return Color("#b8fff1")
		_: return Color("#ffac38")

const GEAR := preload("res://art/night/gear.png")
const MODULES := {
	"Spread": Rect2(684, 475, 522, 150),
	"Freeze": Rect2(684, 651, 530, 135),
	"PermaFrostFan": Rect2(684, 814, 532, 185),
}

func barrel_tip() -> Vector2:
	var origin := to_local(_muzzle.global_position) if _muzzle else Vector2.ZERO
	var extension := 3.0 if MODULES.has(power) else 0.0
	return origin + visual_offset + Vector2(spawn_forward_px + extension, 0)

func _draw() -> void:
	# Leave the original steel rifle visible until a module is fitted.
	draw_set_transform(visual_offset + Vector2(spawn_forward_px, 0))
	var color := power_color(power)
	if MODULES.has(power):
		var region: Rect2 = MODULES[power]
		var height := 6.0 if power == "PermaFrostFan" else 5.0
		draw_texture_rect_region(GEAR, Rect2(-10, -height * 0.5, 13, height), region, Color(1.35, 1.35, 1.4))
		draw_rect(Rect2(-7, -1, 2.5, 0.8), color)
		var ports := 3 if power == "Spread" else (2 if power == "PermaFrostFan" else 1)
		for i in ports:
			var y := (i - (ports - 1) * 0.5) * (1.4 if ports == 3 else 2.4)
			draw_rect(Rect2(1, y - 0.5, 1.1, 1), color)
	elif slug:
		draw_rect(Rect2(-7, -2, 8, 4), Color("#26333e"))
		draw_rect(Rect2(-6, -2, 5, 1), Color("#77c7b9"))
	if flash <= 0.0:
		return
	draw_set_transform(barrel_tip())
	var intensity := clampf(flash / (0.095 if slug else 0.065), 0.0, 1.0)
	var reach := roundf((16 if slug else 12) * sqrt(intensity))
	var width := 3 if slug else 2
	draw_circle(Vector2(3, 0), reach * 0.65, Color(color, intensity * 0.18))
	draw_rect(Rect2(0, -width, reach * 0.55, width * 2), Color(color, intensity))
	draw_rect(Rect2(1, -1, reach, 2), Color("#fff9dc"))
	for side in [-1, 1]:
		var offset := roundf((1.0 - intensity) * 8.0)
		var spark := Vector2(4 + offset, side * (width + offset * 0.6))
		draw_line(spark, spark + Vector2(3, side), Color(color, intensity), 1.0)
		if power in ["Spread", "PermaFrostFan"]:
			draw_line(Vector2.ZERO, Vector2(reach, side * reach * 0.32), color, 1.5)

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
