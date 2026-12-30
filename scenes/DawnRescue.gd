extends "res://scenes/ForestCrossing.gd"
## Westbound through Kyiv. The checkpoint and rail-yard rewards leave room for a second approach.

signal rescued

const Helicopter := preload("res://scenes/enemies/ExtractionHelicopter.gd")
const KyivArt := preload("res://scenes/KyivArt.gd")
const FreezeRelay := preload("res://scenes/KyivFreezeRelay.gd")
const INTRO := [
	["PETRO", "KYIV OUTSKIRTS. I'LL BRING THE BUS AROUND.
MEET ME WEST OF THE WARNING STATION.", 4.0, 0.0],
	["OLHA", "STILL HERE. THE SIREN'S ON BATTERIES.
I CAN GIVE THEM ONE MORE WARNING.", 4.0, 0.0],
	["SOVA", "KEEP THE RADIO PACKED, OLHA.
WE'LL GET YOU TO THE STOP.", 3.8],
]
const STOP_X := -7380.0
const HELICOPTER_X := -7430.0
const HELICOPTER_TRIGGER_X := -7260.0
const GATE_X := -2200.0
const WINCH := Vector2(-1847, -61)
const ROOFS := [Vector2(-1688, -9), Vector2(-1868, -48), Vector2(-2055, -42)]
const FOOTBRIDGE := Vector2(-2215, -42)
const WEST_RAIL_DECK := Vector2(-4555, -20)
const DECK_WATCH_X := -4530.0
const RAIL_DECKS := [Vector2(-2912, -12), Vector2(-3102, -47), Vector2(-3300, -44),
	FreezeRelay.ROOF, WEST_RAIL_DECK]
const BARRIERS := [Rect2(-872, 18, 30, 17), Rect2(-1409, 16, 33, 19),
	Rect2(-2615, 22, 29, 13), Rect2(-4460, 18, 28, 17), Rect2(-6765, 20, 37, 15)]
const SPREAD_CACHE_X := -3465.0
const CHECKPOINT_X := -4750.0
const STATION_X := -5715.0
const SIGNAL_GATE_X := -6040.0
const CHECKPOINT_GUARDS := {-1928.0: "heavy", -2052.0: "rifle"}
const SPREAD_SQUAD := {-3125.0: "assault", -3265.0: "heavy", -3398.0: "operator"}
const APPROACH := {-475.0: "rifle", -1080.0: "assault", -1194.0: "marksman", -1580.0: "assault",
	-2440.0: "rifle", -2755.0: "operator", -4485.0: "assault", -4585.0: "rifle"}
const STATION_APPROACH := {-5160.0: "shield", -5320.0: "assault"}
const INCOMING := [
	{-5855.0: "rifle", -5600.0: "assault"},
	{-5880.0: "operator", -5585.0: "rifle"},
	{-5920.0: "marksman", -5605.0: "shield"},
]
const EXTRACTION := {-6425.0: "rifle", -6620.0: "operator"}
const FIRING_LANES := {
	-475.0: ScoutScript.FiringLane.HIGH,
	-2440.0: ScoutScript.FiringLane.LOW,
	DECK_WATCH_X: ScoutScript.FiringLane.HIGH,
	-5855.0: ScoutScript.FiringLane.ALTERNATING,
}
const INK := Color("#192036")
const TEAL := Color("#73f5d1")
const GOLD := Color("#ffce71")
const STEEL := Color("#727989")

var shortcut := false
var guards := 2
var spread_guards := 3
var checkpoint_reached := false
var defense_wave := 0
var defense_remaining := 0
var defense_complete := false
var freeze_relay: FreezeRelay
var retry_state: Dictionary = {}
var _gate: CollisionShape2D
var _signal_gate: CollisionShape2D
var _extraction_gate: CollisionShape2D
var _extraction_rear: CollisionShape2D
var helicopter: Helicopter
var helicopter_defeated := false
var _lift := 0.0
var _clock := 0.0
var _wave_gap := 0.0
var _wave_units: Array[Node2D] = []
var _checkpoint_notice := 0.0
var _olha: Sprite2D
var _aids: Array[Node2D] = []
var _spread_case: Supplies


func _ready() -> void:
	z_index = -1
	texture_filter = TEXTURE_FILTER_NEAREST
	var scenery := Node2D.new()
	scenery.z_index = -2
	scenery.draw.connect(func(): _draw_scenery(scenery))
	add_child(scenery)
	_olha = make_olha()
	_olha.position = Vector2(STATION_X - 65, 35)
	_olha.hide()
	add_child(_olha)
	for roof: Vector2 in ROOFS + RAIL_DECKS:
		_add_platform(roof)
	for barrier: Rect2 in BARRIERS:
		_solid(barrier)
	_wall(212, 235)
	_wall(STOP_X - 180, 235)
	_gate = _wall(GATE_X, 235)
	_signal_gate = _wall(SIGNAL_GATE_X, 235)
	_extraction_gate = _wall(STOP_X + 8.0, 235)
	_extraction_rear = _wall(HELICOPTER_TRIGGER_X + 38.0, 235)
	_extraction_rear.disabled = true
	_restore_route()
	help_stop = HelpingHand.new(true, retry_state.get("lights", false))
	help_stop.position = Vector2(-3740, 35)
	add_child(help_stop)
	for x in [-728.0, -2255.0, -3660.0, -4788.0, -6180.0, -7170.0]:
		if not checkpoint_reached or x < CHECKPOINT_X:
			_add_aid(x)
	_add_shield(Vector2(-1990, -58))
	_add_shield(Vector2(-3240, -60))
	freeze_relay = FreezeRelay.new()
	freeze_relay.player = player
	freeze_relay.powered = retry_state.get("freeze_powered", false)
	freeze_relay.released = retry_state.get("freeze_released", false)
	freeze_relay.case_released.connect(_release_freeze_case)
	add_child(freeze_relay)
	if freeze_relay.released and "Freeze" not in collected_modules:
		_add_module("Freeze", FreezeRelay.CASE_X)
	if defense_complete:
		_olha.position = Vector2(STOP_X - 20, 35)
	else:
		_spawn_patrol(STATION_APPROACH)
		_spawn_patrol(EXTRACTION)


func _restore_route() -> void:
	if not retry_state.is_empty():
		checkpoint_reached = true
		shortcut = retry_state.shortcut
		guards = 0
		_gate.disabled = true
		_lift = 1.0
		if retry_state.get("extraction", false):
			defense_complete = true
			defense_wave = INCOMING.size()
			_signal_gate.disabled = true
		if shortcut:
			_add_platform(FOOTBRIDGE)
		collected_modules.assign(retry_state.modules)
		spread_guards = 0 if retry_state.spread_unlocked else SPREAD_SQUAD.size()
	else:
		_spawn_patrol(APPROACH)
		_spawn_patrol({DECK_WATCH_X: "rifle"}, Callable(), WEST_RAIL_DECK.y)
		_spawn_patrol(CHECKPOINT_GUARDS, _guard_down)
		add_to_group("lynx_target")
	if spread_guards > 0:
		_spread_case = Supplies.new(Supplies.SPREAD, Rect2(SPREAD_CACHE_X - 10, 17, 20, 18))
		_spread_case.set_collectible(false)
		_spread_case.modulate = Color("#97857f")
		add_child(_spread_case)
		_spawn_patrol(SPREAD_SQUAD, _spread_guard_down)
	elif "Spread" not in collected_modules:
		_add_module("Spread", SPREAD_CACHE_X)


func _solid(rect: Rect2) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var hit := CollisionShape2D.new()
	hit.shape = shape
	body.add_child(hit)
	add_child(body)
	return hit


func _wall(x: float, height: float) -> CollisionShape2D:
	return _solid(Rect2(x - 4, 35 - height, 8, height))


func _spawn_patrol(lineup: Dictionary, on_defeat := Callable(), feet_y := 35.0) -> void:
	for x: float in lineup:
		var unit := ScoutScript.new()
		unit.player = player
		unit.position = Vector2(x, feet_y)
		unit.firing_lane = FIRING_LANES.get(x, ScoutScript.FiringLane.STANDARD)
		unit.role = lineup[x]
		unit._facing = 1.0
		unit.advance_direction = -1.0
		unit.split_burst = unit.role == "heavy" and x != -1928.0
		unit.z_index = 2
		unit.defeated.connect(_on_scout_defeated)
		if on_defeat == _defender_down:
			_wave_units.append(unit)
		if on_defeat.is_valid():
			unit.defeated.connect(on_defeat)
		add_child(unit)
		if on_defeat == _spread_guard_down:
			var beacon := Node2D.new()
			beacon.position.y = -51 if unit.role == "heavy" else -46
			beacon.draw.connect(_draw_guard_beacon.bind(beacon))
			unit.add_child(beacon)
			var blink := beacon.create_tween().set_loops()
			blink.tween_property(beacon, "modulate:a", 0.45, 0.65)
			blink.tween_property(beacon, "modulate:a", 1.0, 0.65)


func _guard_down() -> void:
	guards = maxi(0, guards - 1)
	if guards == 0 and not shortcut:
		_open_gate()


func _open_gate() -> void:
	_gate.set_deferred("disabled", true)
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	player.play_pickup(true)
	queue_redraw()


func _draw_guard_beacon(beacon: Node2D) -> void:
	beacon.draw_circle(Vector2.ZERO, 3.5, INK)
	beacon.draw_circle(Vector2.ZERO, 2, Color("#f18c5c"))


func _spread_guard_down() -> void:
	spread_guards -= 1
	queue_redraw()
	if spread_guards == 0 and active:
		_spread_case.queue_free()
		_add_module.call_deferred("Spread", SPREAD_CACHE_X)


func _release_freeze_case() -> void:
	var capsule := CapsuleScript.new()
	capsule.power_type = "Freeze"
	capsule.position = Vector2(FreezeRelay.CASE_X, -66)
	capsule.monitoring = false
	capsule.z_index = 3
	capsule.collected.connect(_on_module_collected)
	add_child(capsule)
	var drop := capsule.create_tween()
	drop.tween_property(capsule, "position:y", 19.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_callback(capsule.set_deferred.bind("monitoring", true))


func lynx_target_center() -> Vector2:
	return WINCH


func lynx_target_radius() -> float:
	return 14.0


func lynx_strike() -> bool:
	if not active or shortcut or guards == 0:
		return false
	shortcut = true
	_add_platform.call_deferred(FOOTBRIDGE)
	_open_gate()
	return true


func _add_aid(x: float) -> void:
	var aid := Supplies.new(Supplies.AID, Rect2(-9, -9, 18, 17))
	aid.position = Vector2(x, 26)
	add_child(aid)
	_aids.append(aid)


func _collect_supplies() -> void:
	if player.is_on_floor() and not player.health.shielded:
		for pickup in shield_pickups:
			if pickup.visible and player.position.distance_to(pickup.position + Vector2(0, 16)) < 23.0:
				player.health.grant_shield()
				pickup.hide()
				shield_notice = 2.2
	if player.health.current < player.health.max_health:
		for aid in _aids:
			if aid.visible and player.position.distance_to(aid.position + Vector2(0, 9)) < 23.0:
				var previous := player.health.current
				player.health.heal(35)
				player.play_pickup()
				healed_amount = player.health.current - previous
				aid.hide()
				pickup_notice = 2.2


func get_retry_state() -> Dictionary:
	return {
		"lights": help_stop.helped,
		"shortcut": shortcut,
		"extraction": is_instance_valid(helicopter),
		"power": player._weapon.power,
		"modules": collected_modules.duplicate(),
		"spread_unlocked": spread_guards == 0,
		"freeze_powered": freeze_relay.powered,
		"freeze_released": freeze_relay.released,
	}


func objective() -> String:
	if is_instance_valid(helicopter) and not helicopter_defeated:
		if helicopter.state == Helicopter.State.CRASH:
			return "EXTRACTION   •   ROTORCRAFT DOWN"
		var phase_name := ["", "STRAFING RUN", "MISSILE PAIR", "GROUNDED"][helicopter.phase] as String
		return "EXTRACTION   •   %s   %d / 3" % [phase_name, helicopter.phase]
	if defense_wave > 0 and not defense_complete:
		var direction := ""
		for unit in _wave_units:
			if is_instance_valid(unit) and absf(unit.position.x - player.position.x) > 195:
				direction = "←  " if unit.position.x < player.position.x else "→  "
				break
		return "%sON AIR   •   HOLD THE STATION   %d / %d" % [direction, defense_wave, INCOMING.size()]
	if _checkpoint_notice > 0.0:
		return "SIGNAL BOX   •   CHECKPOINT"
	if pickup_notice > 0.0:
		return "+%d HP" % healed_amount
	if module_notice > 0.0:
		return "PERMAFROST FAN" if collected_modules.size() == 2 else collected_modules.back().to_upper()
	if shield_notice > 0.0:
		return "ARMOR"
	var x := player.position.x
	if defense_complete and x <= STATION_X:
		return "←  OLHA   •   LAST STOP"
	if x <= CHECKPOINT_X:
		return "←  WARNING STATION"
	if x <= GATE_X:
		return "←  RAIL YARD"
	if x <= -1450:
		return "←  CHECKPOINT"
	return "←  KYIV   •   OUTSKIRTS"


func _physics_process(delta: float) -> void:
	if not active:
		return
	help_stop.update_help(player, delta)
	_clock += delta
	module_notice = maxf(0.0, module_notice - delta)
	shield_notice = maxf(0.0, shield_notice - delta)
	pickup_notice = maxf(0.0, pickup_notice - delta)
	_checkpoint_notice = maxf(0.0, _checkpoint_notice - delta)
	_collect_supplies()
	if _gate.disabled:
		_lift = move_toward(_lift, 1.0, delta * 2.5)
	if not checkpoint_reached and player.position.x <= CHECKPOINT_X:
		checkpoint_reached = true
		_checkpoint_notice = 2.0
		player.play_pickup()
		queue_redraw()
	if not defense_complete:
		_update_defense(delta)
	if defense_complete and player.position.x <= HELICOPTER_TRIGGER_X and not is_instance_valid(helicopter):
		_start_extraction_fight()
	if helicopter_defeated and player.position.x <= STOP_X + 22 and player.is_on_floor():
		_olha.hide()
		rescued.emit()
		queue_redraw()
	elif spread_guards > 0 and absf(player.position.x - SPREAD_CACHE_X) < 285:
		queue_redraw()
	elif absf(player.position.x - GATE_X) < 500 or absf(player.position.x - STATION_X) < 600:
		queue_redraw()


func _start_extraction_fight() -> void:
	_extraction_rear.set_deferred("disabled", false)
	_olha.hide()
	helicopter = Helicopter.new()
	helicopter.player = player
	helicopter.position = Vector2(HELICOPTER_X, -98)
	helicopter.crashing.connect(_clear_aircraft_fire)
	helicopter.defeated.connect(_open_extraction)
	add_child(helicopter)

func _open_extraction() -> void:
	helicopter_defeated = true
	_olha.show()
	_extraction_gate.set_deferred("disabled", true)
	_extraction_rear.set_deferred("disabled", true)
	player.play_pickup(true)
	queue_redraw()

func _clear_aircraft_fire() -> void:
	player.clear_tag()
	for child in get_children():
		if child is ShotScript and child.shooter == helicopter:
			child.set_physics_process(false)
			child.queue_free()

func _update_defense(delta: float) -> void:
	if defense_wave == 0:
		if player.position.x <= STATION_X:
			_olha.show()
			_start_wave()
	elif defense_remaining == 0:
		_wave_gap -= delta
		if _wave_gap > 0.0:
			return
		if defense_wave < INCOMING.size():
			_start_wave()
		else:
			defense_complete = true
			_signal_gate.set_deferred("disabled", true)
			_olha.position = Vector2(STOP_X - 20, 35)
			player.play_pickup(true)
			queue_redraw()


func _start_wave() -> void:
	var lineup: Dictionary = INCOMING[defense_wave]
	defense_wave += 1
	defense_remaining = lineup.size()
	_wave_units.clear()
	_spawn_patrol(lineup, _defender_down)
	_wave_gap = 1.45


func _defender_down() -> void:
	defense_remaining = maxi(0, defense_remaining - 1)


func stop() -> void:
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	freeze_relay.stop()
	if is_instance_valid(helicopter):
		helicopter.stop()
	super.stop()
	queue_redraw()


func _draw() -> void:
	for barrier: Rect2 in BARRIERS:
		draw_rect(barrier, INK)
		draw_rect(barrier.grow(-2), STEEL)
		for offset in range(4, int(barrier.size.x) - 5, 10):
			draw_line(barrier.position + Vector2(offset, 4), barrier.position + Vector2(offset + 4, 4), GOLD, 2)
	for sign in [-118, -1360, -2350, -3790, -5505, -6255, -7240]:
		_draw_waymark(sign)
	if spread_guards > 0:
		draw_rect(Rect2(SPREAD_CACHE_X - 15, 9, 30, 7), INK)
		var lamp := Color("#f18c5c").lerp(GOLD, 0.5 - 0.5 * cos(_clock * TAU / 1.3))
		for i in SPREAD_SQUAD.size():
			draw_circle(Vector2(SPREAD_CACHE_X - 7 + i * 7, 12), 2,
				lamp if i < spread_guards else TEAL)
	_draw_gate()
	_draw_checkpoint()
	_draw_station()
	if defense_complete and not helicopter_defeated:
		var edge := STOP_X + 8.0
		draw_rect(Rect2(edge - 4, 5, 8, 30), INK)
		draw_rect(Rect2(edge - 4, 7, 8, 4), GOLD)
		draw_rect(Rect2(edge - 4, 17, 8, 4), GOLD)


func _draw_scenery(canvas: Node2D) -> void:
	KyivArt.paint(canvas, STOP_X)
	for roof: Vector2 in ROOFS:
		KyivArt.deck(canvas, roof, true)
	for deck: Vector2 in RAIL_DECKS:
		KyivArt.deck(canvas, deck)
	canvas.draw_set_transform(Vector2(195, 35), 0, Vector2(-1, 1))
	canvas.draw_texture_rect_region(VillageScript.ART, Rect2(0, -82, 151, 82), VillageScript.BUS)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect_region(VillageScript.ART, Rect2(STOP_X - 56, -39, 112, 74), VillageScript.STOP)


func _draw_checkpoint() -> void:
	var x := CHECKPOINT_X
	draw_rect(Rect2(x - 6, -39, 12, 74), INK)
	draw_rect(Rect2(x - 4, -11, 3, 45), STEEL)
	draw_rect(Rect2(x - 15, -41, 30, 24), INK)
	draw_rect(Rect2(x - 12, -38, 24, 18), STEEL)
	draw_circle(Vector2(x, -29), 6, TEAL if checkpoint_reached else GOLD)
	draw_circle(Vector2(x, -29), 2, Color("#fff3d6"))
	for side in [-1, 1]:
		draw_line(Vector2(x + 12 * side, 33), Vector2(x + 25 * side, 33), GOLD, 2)


func _draw_waymark(x: float) -> void:
	draw_rect(Rect2(x - 2, 8, 4, 27), Color("#815542"))
	draw_rect(Rect2(x - 12, 4, 24, 15), INK)
	draw_line(Vector2(x - 8, 11), Vector2(x + 8, 11), GOLD, 2)
	draw_polyline(PackedVector2Array([Vector2(x - 3, 6), Vector2(x - 9, 11), Vector2(x - 3, 16)]), GOLD, 2)


func _draw_gate() -> void:
	var live := TEAL if _gate and _gate.disabled else GOLD
	if shortcut:
		KyivArt.deck(self, FOOTBRIDGE)
	var cable := PackedVector2Array([WINCH, Vector2(-1924, -45), Vector2(-2024, -48), Vector2(GATE_X, -26)])
	draw_polyline(cable, INK, 3)
	draw_polyline(cable, live, 1)
	draw_rect(Rect2(WINCH - Vector2(15, 13), Vector2(30, 26)), INK)
	draw_circle(WINCH, 10, STEEL)
	draw_arc(WINCH, 8, -2.7, 2.7, 12, live, 2)
	for i in 3:
		var pos := WINCH + Vector2(24 + i * 8 + sin(_clock * 4) * 2, 0)
		draw_polyline(PackedVector2Array([pos + Vector2(4, -4), pos, pos + Vector2(4, 4)]), live, 2)
	var lamp := Vector2(GATE_X, -26)
	draw_rect(Rect2(lamp - Vector2(7, 6), Vector2(14, 67)), INK)
	draw_rect(Rect2(lamp - Vector2(4, 4), Vector2(8, 8)), live)
	for i in 2:
		draw_circle(Vector2(GATE_X, -41 - i * 9), 3, Color("#ee604d") if guards > i and not shortcut else TEAL)
	draw_set_transform(Vector2(GATE_X, 13), _lift * -PI * 0.5)
	draw_rect(Rect2(0, -4, 64, 8), INK)
	draw_rect(Rect2(0, -2, 62, 4), Color("#ffebbe"))
	for i in 5:
		draw_rect(Rect2(12 * i + 3, -2, 6, 4), Color("#e2503a"))
	draw_set_transform(Vector2.ZERO)


func _draw_station() -> void:
	var tip := Vector2(STATION_X - 65, -94)
	for side in [-1, 1]:
		draw_line(tip, tip + Vector2(15 * side, 129), INK, 2)
		for i in range(1, 8):
			draw_line(tip + Vector2(i * 1.8 * side, i * 16), tip + Vector2(-(i + 1) * 1.8 * side, (i + 1) * 16), STEEL)
	var transmitting := defense_wave > 0 and not defense_complete
	var light := TEAL if defense_complete else GOLD
	draw_circle(tip, 3, light)
	if transmitting:
		var wave := fmod(_clock, 1.3) / 1.3
		for side in [-1, 1]:
			var angle := 0.0 if side == 1 else PI
			draw_arc(tip, 6 + wave * 24, angle - 0.75, angle + 0.75, 12, Color(light, 1 - wave), 2)
	draw_rect(Rect2(SIGNAL_GATE_X - 5, -92, 10, 127), INK)
	draw_circle(Vector2(SIGNAL_GATE_X, -74), 4, light)
	if not defense_complete:
		for y in range(-66, 34, 13):
			draw_rect(Rect2(SIGNAL_GATE_X - 9, y, 18, 3), STEEL)
		draw_line(Vector2(SIGNAL_GATE_X - 8, -68), Vector2(SIGNAL_GATE_X - 8, 35), INK, 2)
		draw_line(Vector2(SIGNAL_GATE_X + 8, -68), Vector2(SIGNAL_GATE_X + 8, 35), INK, 2)


static func make_olha() -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/night/olha.png")
	sprite.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.offset = Vector2(51, -636)
	sprite.scale = Vector2.ONE * (39.0 / 1290.0)
	return sprite
