extends Node2D
## Finite authored forest approach; the existing bridge continues past the trail.

const Prop := preload("res://scenes/ForestProp.gd")
const Supplies := preload("res://scenes/FieldSupplies.gd")
const TRAIL := preload("res://art/night/woodland.png")
const VILLAGE_X := 6100.0
const BRIDGE_X := 7450.0
const VillageScript := preload("res://scenes/Village.gd")
const RelayScript := preload("res://scenes/WorkshopRelay.gd")
const PICKUP_X := 1920.0
const OUTPOST_X := 3890.0
const OUTPOST_HEAVY_X := 3810.0
const OUTPOST_OPERATOR_X := 3630.0
const OUTPOST_GUARDS := [OUTPOST_HEAVY_X, OUTPOST_OPERATOR_X]
const CapsuleScript := preload("res://PowerUpCapsule.gd")
const Feedback := preload("res://scripts/effects/CombatFeedback.gd")
const LOGS := [210.0, 810.0, 1360.0, 2270.0, 2810.0, 3430.0, 3990.0, 4490.0, 5010.0, 5600.0, 6230.0, 7040.0]
const SCOUTS := {
	490.0: "rifle", 950.0: "rifle", 1080.0: "assault", 1680.0: "operator",
	2470.0: "heavy", 2630.0: "operator", 3090.0: "assault", OUTPOST_OPERATOR_X: "operator",
	OUTPOST_HEAVY_X: "heavy", 4240.0: "rifle", 4710.0: "assault", 4830.0: "operator",
	5350.0: "heavy", 5870.0: "heavy",
	6920.0: "rifle", 7250.0: "assault",
}
const ScoutScript := preload("res://scenes/enemies/ForestScout.gd")
const ShotScript := preload("res://scenes/enemies/ForestShot.gd")
const DroneScript := preload("res://scenes/enemies/ForestDrone.gd")
const TRESTLE := preload("res://art/night/trestle.png")
const PLATFORM_WIDTH := 160.0
const RADIO_LOOKOUT := Vector2(-246, -41)
const HIGH_ROUTES := [
	[Vector2(1080, -43), Vector2(1280, -65), Vector2(1480, -43)],
	[Vector2(4580, -45), Vector2(4780, -80), Vector2(4980, -60)],
]

const VILLAGE_ROOFS := [Vector2(6430, -47), Vector2(6630, -84)]
const CAT_X := 6714.0

const HelpingHand := preload("res://scenes/HelpingHand.gd")
var help_stop: HelpingHand
var village: VillageScript
var relay: RelayScript
var cat_notice := 0.0
var cat_approved := false
var _bow_time := 0.0
var player: PlayerBase
var pickup_collected := false
var collected_modules: Array[String] = []
var module_notice := 0.0
var defeated_scouts := 0
var outpost_defeated: Array[float] = []
var active := true
var shield_pickups: Array[Node2D] = []
var shield_notice := 0.0
var _aid: Node2D
var pickup_notice := 0.0
var healed_amount := 0

func _ready() -> void:
	z_index = -1
	_aid = Node2D.new()
	_aid.position = Vector2(PICKUP_X, 19)
	_aid.add_child(Supplies.new(Supplies.AID, Rect2(-9, -1, 18, 17)))
	add_child(_aid)
	for route in HIGH_ROUTES:
		var entry: Vector2 = route[0]
		add_child(Supplies.new(Supplies.SIGN, Rect2(entry.x - 87, -5, 24, 25)))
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
	add_child(Prop.new(Prop.Kind.CARGO, 2470))
	add_child(Prop.new(Prop.Kind.POWER, 3730))
	var cover := Prop.new(Prop.Kind.COVER, 4150)
	add_child(cover)
	player.add_collision_exception_with(cover)
	for x: float in SCOUTS:
		var scout := ScoutScript.new()
		scout.position = Vector2(x, 35)
		scout.role = SCOUTS[x]
		scout.split_burst = scout.role == "heavy" and x >= OUTPOST_HEAVY_X
		scout.player = player
		scout.z_index = 2
		scout.defeated.connect(_on_scout_defeated)
		if x in OUTPOST_GUARDS:
			scout.defeated.connect(_on_outpost_guard_defeated.bind(x))
		add_child(scout)
	_add_platform(RADIO_LOOKOUT)
	for route in HIGH_ROUTES:
		for surface: Vector2 in route:
			_add_platform(surface)
		for index in [1, 2]:
			var surface: Vector2 = route[index]
			var scout := ScoutScript.new()
			scout.position = surface + Vector2(100, 0)
			scout.patrol_radius = 37.0
			scout.elevated = true
			scout.player = player
			scout.z_index = 2
			scout.defeated.connect(_on_scout_defeated)
			add_child(scout)
		var last: Vector2 = route[2]
		_add_shield(last + Vector2(129, -16))
	for surface: Vector2 in VILLAGE_ROOFS:
		_add_platform(surface)
	village = VillageScript.new()
	village.roofs = VILLAGE_ROOFS
	add_child(village)
	help_stop = HelpingHand.new(false)
	help_stop.position = Vector2(6080, 35)
	add_child(help_stop)
	relay = RelayScript.new()
	relay.player = player
	add_child(relay)
	_add_shield(VILLAGE_ROOFS[1] + Vector2(129, -16))

func _add_shield(location: Vector2) -> void:
	var pickup := Node2D.new()
	pickup.position = location
	pickup.z_index = 3
	pickup.add_child(Supplies.new(Supplies.SHIELD, Rect2(-7, -4, 14, 20)))
	add_child(pickup)
	shield_pickups.append(pickup)

func _add_platform(surface: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = surface + Vector2(PLATFORM_WIDTH * 0.5, 0)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(PLATFORM_WIDTH, 6)
	var collision := CollisionShape2D.new()
	collision.position.y = 3.0
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 2.0
	body.add_child(collision)
	add_child(body)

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

func _on_outpost_guard_defeated(x: float) -> void:
	if not active:
		return
	outpost_defeated.append(x)
	queue_redraw()
	if outpost_defeated.size() == OUTPOST_GUARDS.size():
		_release_outpost.call_deferred()

func _release_outpost() -> void:
	if not active:
		return
	_add_module("Spread", OUTPOST_X)
	Feedback.burst(self, Vector2(OUTPOST_X, 17), Vector2.UP, "dodge")

func stop() -> void:
	active = false
	if relay:
		relay.stop()
	for child in get_children():
		if child is Prop or child is ScoutScript or child is ShotScript or child is DroneScript:
			child.set_physics_process(false)
			for sound in child.find_children("*", "AudioStreamPlayer2D", true, false):
				(sound as AudioStreamPlayer2D).stop()
			if child is ShotScript:
				child.queue_free()
		elif child is AudioStreamPlayer2D:
			child.stop()
			child.queue_free()

func finish() -> void:
	stop()
	for child in get_children():
		if child is Prop or child is ScoutScript or child is CapsuleScript or child is ShotScript or child is DroneScript:
			child.queue_free()

func beside_cat() -> bool:
	return player.is_on_floor() and absf(player.position.x - CAT_X) < 24.0 \
		and absf(player.position.y - VILLAGE_ROOFS[1].y) < 2.0


func _physics_process(delta: float) -> void:
	if active:
		help_stop.update_help(player, delta)
	cat_notice = maxf(0.0, cat_notice - delta)
	if active and not village.crowned:
		var near_cat := beside_cat()
		if near_cat and not cat_approved:
			cat_approved = true
			village.cat_approved = true
			cat_notice = 4.0
		# A deliberate bow, never a passing slide or low shot.
		var bow := near_cat and player.crouching and absf(player.velocity.x) < 1.0 \
			and not Input.is_action_pressed("shoot")
		_bow_time = _bow_time + delta if bow else 0.0
		if _bow_time >= 0.55:
			village.crowned = true
			cat_notice = 2.4
	shield_notice = maxf(0.0, shield_notice - delta)
	if active and not player.health.shielded:
		for pickup in shield_pickups:
			if pickup.visible and player.is_on_floor() and player.position.distance_to(pickup.position + Vector2(0, 16)) < 23.0:
				player.health.grant_shield()
				pickup.hide()
				shield_notice = 2.5
				break
	pickup_notice = maxf(0.0, pickup_notice - delta)
	module_notice = maxf(0.0, module_notice - delta)
	if active and not pickup_collected and player.health.current < player.health.max_health:
		if player.global_position.distance_to(Vector2(PICKUP_X, 22)) < 25.0:
			var previous := player.health.current
			player.health.heal(25)
			player.play_pickup()
			healed_amount = player.health.current - previous
			pickup_collected = true
			pickup_notice = 2.0
			_aid.hide()

func _draw() -> void:
	# Align the last strip with the bridge seam and the grass with the floor.
	var x_start := int(BRIDGE_X) - 20 - TRAIL.get_width()
	while x_start > -512 - TRAIL.get_width():
		draw_texture(TRAIL, Vector2(x_start, -185))
		x_start -= TRAIL.get_width()
	draw_texture_rect_region(TRESTLE, Rect2(RADIO_LOOKOUT, Vector2(160, 76)), Rect2(0, 0, 160, 76))
	for route in HIGH_ROUTES:
		for surface: Vector2 in route:
			var height := 35.0 - surface.y
			draw_texture_rect_region(TRESTLE, Rect2(surface, Vector2(PLATFORM_WIDTH, height)),
				Rect2(0, 0, PLATFORM_WIDTH, height))
		var entry: Vector2 = route[0]
		var x := entry.x - 75.0
		draw_rect(Rect2(x - 2, 13, 4, 22), Color("#513428"))
		draw_rect(Rect2(x - 1, 13, 1, 21), Color("#a77f56"))
	_draw_outpost()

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
	for x in [115, 740, 1550, 2150, 2970, 3750, 4330, 5050, 5500, 6000, 7150, 7380]:
		draw_rect(Rect2(x, 7, 3, 27), Color("#92724c"))
		draw_rect(Rect2(x - 9, 4, 24, 12), Color("#201c27"))
		draw_rect(Rect2(x - 8, 5, 22, 10), Color("#75452b"))
		draw_rect(Rect2(x - 8, 10, 22, 4), Color("#533225"))
		draw_rect(Rect2(x - 8, 9, 22, 1), Color("#392328"))
		draw_rect(Rect2(x - 6, 6, 7, 1), Color("#945d3a"))
		draw_rect(Rect2(x + 4, 13, 9, 1), Color("#925332"))
		for pin in [-7, 12]:
			draw_rect(Rect2(x + pin, 7, 1, 1), Color("#c9ad85"))
		draw_rect(Rect2(x - 8, 5, 22, 1), Color("#b1875e"))
		draw_colored_polygon(PackedVector2Array([Vector2(x + 3, 6), Vector2(x + 10, 10),
				Vector2(x + 3, 14), Vector2(x + 3, 11), Vector2(x - 5, 11),
				Vector2(x - 5, 9), Vector2(x + 3, 9)]), Color("#ffe394"))

func _draw_outpost() -> void:
	var x := OUTPOST_X
	draw_rect(Rect2(x - 45, -20, 90, 55), Color("#242832"))
	draw_rect(Rect2(x - 43, -18, 86, 50), Color("#49413e"))
	for plank in range(-41, 42, 8):
		draw_rect(Rect2(x + plank, -18, 1, 50), Color("#6c5b4c"))
	draw_rect(Rect2(x - 51, -25, 102, 6), Color("#272d38"))
	draw_rect(Rect2(x - 49, -25, 98, 1), Color("#797266"))
	draw_rect(Rect2(x - 18, -9, 36, 44), Color("#1b222e"))
	if outpost_defeated.size() < OUTPOST_GUARDS.size():
		draw_rect(Rect2(x - 16, -8, 32, 42), Color("#41454c"))
		for rail in [5, 21]:
			draw_rect(Rect2(x - 16, rail, 32, 3), Color("#77726a"))
		for pellet in [-1, 0, 1]:
			draw_rect(Rect2(x + pellet * 4 - 1, 12 + absi(pellet) * 2, 3, 3), Color("#c58d56"))
	else:
		draw_rect(Rect2(x - 16, -9, 32, 5), Color("#77726a"))
	for index in OUTPOST_GUARDS.size():
		var lamp_x := x - 26 + index * 52
		var cleared := outpost_defeated.has(OUTPOST_GUARDS[index])
		draw_rect(Rect2(lamp_x - 4, -5, 8, 7), Color("#242832"))
		draw_rect(Rect2(lamp_x - 2, -3, 4, 3), Color("#83c4ae") if cleared else Color("#b48350"))
