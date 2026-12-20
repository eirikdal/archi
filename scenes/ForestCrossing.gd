extends Node2D
## Finite authored forest approach; the existing bridge continues past the trail.

const TRAIL := preload("res://art/night/woodland.png")
const BRIDGE_X := 6100.0
const PICKUP_X := 1920.0
const SPREAD_X := 650.0
const FREEZE_X := 3200.0
const CapsuleScript := preload("res://PowerUpCapsule.gd")
const LOGS := [210.0, 810.0, 1360.0, 2270.0, 2810.0, 3430.0, 3990.0, 4490.0, 5010.0, 5600.0]
const SCOUTS := [490.0, 950.0, 1190.0, 1680.0, 2470.0, 2630.0, 3090.0, 3630.0, 3810.0, 4240.0, 4710.0, 4830.0, 5350.0, 5870.0]
const ScoutScript := preload("res://scenes/enemies/ForestScout.gd")

var player: PlayerBase
var pickup_collected := false
var collected_modules: Array[String] = []
var module_notice := 0.0
var defeated_scouts := 0
var active := true
var _aid := Node2D.new()
var pickup_notice := 0.0
var healed_amount := 0

func _ready() -> void:
	z_index = -1
	_aid.position = Vector2(PICKUP_X, 19)
	_aid.draw.connect(_draw_first_aid)
	add_child(_aid)
	_add_module("Spread", SPREAD_X)
	_add_module("Freeze", FREEZE_X)
	# Keep the finite trail behind the start marker, with room to turn around.
	var boundary := StaticBody2D.new()
	boundary.position = Vector2(-205.0, -44.0)
	var wall := RectangleShape2D.new()
	wall.size = Vector2(10, 220)
	var wall_collision := CollisionShape2D.new()
	wall_collision.shape = wall
	boundary.add_child(wall_collision)
	add_child(boundary)
	for x in LOGS:
		var body := StaticBody2D.new()
		body.position = Vector2(x, 28)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(22, 14)
		var collision := CollisionShape2D.new()
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	for x in SCOUTS:
		var scout := ScoutScript.new()
		scout.position = Vector2(x, 35)
		scout.player = player
		scout.z_index = 2
		scout.defeated.connect(_on_scout_defeated)
		add_child(scout)

func _add_module(kind: String, x: float) -> void:
	var capsule := CapsuleScript.new()
	capsule.power_type = kind
	capsule.position = Vector2(x, 19)
	capsule.z_index = 3
	capsule.collected.connect(_on_module_collected)
	add_child(capsule)

func _on_module_collected(kind: String) -> void:
	collected_modules.append(kind)
	module_notice = 2.5

func _on_scout_defeated() -> void:
	defeated_scouts += 1

func stop() -> void:
	active = false
	for child in get_children():
		if child is ScoutScript:
			child.set_physics_process(false)

func finish() -> void:
	stop()
	for child in get_children():
		if child is ScoutScript or child is CapsuleScript:
			child.queue_free()

func _physics_process(delta: float) -> void:
	if not pickup_collected:
		_aid.position.y = 19.0 + roundf(2.0 * sin(Time.get_ticks_msec() * 0.003))
	pickup_notice = maxf(0.0, pickup_notice - delta)
	module_notice = maxf(0.0, module_notice - delta)
	if active and not pickup_collected and player.health.current < player.health.max_health:
		if player.global_position.distance_to(Vector2(PICKUP_X, 22)) < 25.0:
			var previous := player.health.current
			player.health.heal(25)
			healed_amount = player.health.current - previous
			pickup_collected = true
			pickup_notice = 2.0
			_aid.hide()

func _draw_first_aid() -> void:
	_aid.draw_rect(Rect2(-10, -10, 20, 20), Color("#6eedc9"))
	_aid.draw_rect(Rect2(-9, -9, 18, 18), Color("#102235"))
	_aid.draw_rect(Rect2(-7, -7, 14, 14), Color("#2f7b75"))
	_aid.draw_rect(Rect2(-2, -5, 4, 10), Color("#fcf9d2"))
	_aid.draw_rect(Rect2(-5, -2, 10, 4), Color("#fcf9d2"))


func _draw() -> void:
	# Align the last strip with the bridge seam and the grass with the floor.
	var x_start := int(BRIDGE_X) - 20 - TRAIL.get_width()
	while x_start > -512 - TRAIL.get_width():
		draw_texture(TRAIL, Vector2(x_start, -185))
		x_start -= TRAIL.get_width()
	for x in LOGS:
		draw_rect(Rect2(x - 12, 20, 24, 15), Color("#201c27"))
		draw_rect(Rect2(x - 11, 21, 22, 13), Color("#794533"))
		draw_rect(Rect2(x - 10, 21, 19, 2), Color("#e59652"))
		draw_rect(Rect2(x - 8, 24, 9, 1), Color("#aa6942"))
		draw_rect(Rect2(x - 11, 29, 17, 3), Color("#492c2c"))
		draw_rect(Rect2(x - 7, 27, 8, 1), Color("#542e27"))
		draw_rect(Rect2(x + 4, 22, 7, 11), Color("#ffca76"))
		draw_rect(Rect2(x + 5, 23, 5, 9), Color("#aa5831"))
		draw_rect(Rect2(x + 6, 25, 3, 5), Color("#ffc273"))
		draw_rect(Rect2(x + 7, 26, 1, 3), Color("#a25830"))
	for x in [115, 740, 1550, 2150, 2970, 3750, 4330, 5050, 5500, 6000]:
		draw_rect(Rect2(x, 7, 3, 27), Color("#92724c"))
		draw_rect(Rect2(x - 9, 4, 24, 12), Color("#201c27"))
		draw_rect(Rect2(x - 8, 5, 22, 10), Color("#55403a"))
		draw_rect(Rect2(x - 8, 5, 22, 1), Color("#b1875e"))
		draw_colored_polygon(PackedVector2Array([Vector2(x + 3, 6), Vector2(x + 10, 10),
				Vector2(x + 3, 14), Vector2(x + 3, 11), Vector2(x - 5, 11),
				Vector2(x - 5, 9), Vector2(x + 3, 9)]), Color("#ffe394"))
