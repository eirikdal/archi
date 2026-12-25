extends "res://scenes/ForestCrossing.gd"
## Westbound through the village. Either route lets the bus through the checkpoint.
signal rescued

const INTRO := [
	["PETRO", "KYIV OUTSKIRTS. END OF THE ROAD.\nINVADERS HAVE THE CHECKPOINT.", 3.6],
	["RYS", "SEE THE WINCH ON THAT ROOF?\nONE LYNX STRIKE OPENS THE BACK GATE.", 4.0],
	["SOVA", "OR WE CLEAR THE STREET.\nSTAY ON THE RADIO, OLHA. WE'RE COMING.", 4.0],
]
const STOP_X := -1490.0
const GATE_X := -1150.0
const WINCH := Vector2(-797, -61)
const ROOFS := [Vector2(-638, -9), Vector2(-818, -48), Vector2(-1005, -42)]
const FOOTBRIDGE := Vector2(-1165, -42)
const PATROL := {-360.0: "rifle", -589.0: "assault", -878.0: "heavy", -1002.0: "rifle", -1330.0: "operator"}
const INK := Color("#192036")
const TEAL := Color("#73f5d1")
const GOLD := Color("#ffce71")
var shortcut := false
var guards := 2
var _gate: CollisionShape2D
var _lift := 0.0
var _clock := 0.0
var _olha: Sprite2D


func _ready() -> void:
	z_index = -1
	_olha = make_olha()
	_olha.position = Vector2(STOP_X - 20, 35)
	add_child(_olha)
	texture_filter = TEXTURE_FILTER_NEAREST
	for roof: Vector2 in ROOFS:
		_add_platform(roof)
	_wall(212, 330)
	_wall(STOP_X - 150, 330)
	_gate = _wall(GATE_X, 235)
	_add_module("Spread", -205)
	_add_shield(Vector2(-940, -58))
	for x: float in PATROL:
		var unit := ScoutScript.new()
		unit.player = player
		unit.position = Vector2(x, 35)
		unit.role = PATROL[x]
		unit._facing = 1.0
		unit.z_index = 2
		if x in [-878.0, -1002.0]:
			unit.defeated.connect(_guard_down)
		add_child(unit)
	add_to_group("lynx_target")


func _wall(x: float, height: float) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x, 35 - height / 2)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, height)
	var hit := CollisionShape2D.new()
	hit.shape = shape
	body.add_child(hit)
	add_child(body)
	return hit


func _guard_down() -> void:
	guards -= 1
	if guards == 0 and not shortcut:
		_open_gate()


func _open_gate() -> void:
	_gate.set_deferred("disabled", true)
	remove_from_group("lynx_target")
	player.play_pickup(true)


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


func objective() -> String:
	if shortcut or guards == 0:
		return "←  PICK UP OLHA   •   BUS STOP"
	if player.position.x > -420:
		return "←  KYIV   •   REACH OLHA"
	if player.position.y < -6:
		return "←  ROOF WINCH   •   RYS + Q"
	return "←  CLEAR GUARDS   •   %d LEFT   /   ROOFS ↑" % guards


func _physics_process(delta: float) -> void:
	if not active:
		return
	_clock += delta
	if _gate.disabled:
		_lift = move_toward(_lift, 1.0, delta * 2.5)
	if not player.health.shielded and shield_pickups[0].visible and player.is_on_floor() and player.position.distance_to(Vector2(-940, -42)) < 23:
		player.health.grant_shield()
		shield_pickups[0].hide()
	if _gate.disabled and player.position.x <= STOP_X + 22 and player.is_on_floor():
		_olha.hide()
		rescued.emit()
	queue_redraw()


func stop() -> void:
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	super.stop()
	queue_redraw()


func _draw() -> void:
	var x := 440
	while x > STOP_X - 570:
		x -= TRAIL.get_width()
		draw_texture(TRAIL, Vector2(x, -185), Color("#ffcfaa"))
	var art := VillageScript.ART
	draw_set_transform(Vector2(206, 35), 0, Vector2(-1, 1))
	draw_texture_rect_region(art, Rect2(0, -82, 151, 82), VillageScript.BUS)
	draw_set_transform(Vector2.ZERO)
	for pos in [-228, -448, -1312]:
		draw_texture_rect_region(art, Rect2(pos, -54, 112, 89), VillageScript.COTTAGE, Color("#ffdbba"))
	for i in ROOFS.size():
		var roof: Vector2 = ROOFS[i]
		draw_texture_rect_region(art, Rect2(roof, Vector2(160, 35 - roof.y)), VillageScript.FACADES[mini(i, 1)], Color("#ffdabd"))
		draw_rect(Rect2(roof, Vector2(160, 2)), GOLD)
	draw_texture_rect_region(art, Rect2(STOP_X - 52, -39, 112, 74), VillageScript.STOP)
	_draw_tower()
	for sign in [-116, -452, -710, -1092, -1388]:
		if not _olha.visible and sign == -1388:
			continue
		draw_rect(Rect2(sign-2, 8, 4, 27), Color("#815542"))
		draw_rect(Rect2(sign-14, 4, 28, 15), INK)
		draw_line(Vector2(sign-8,11), Vector2(sign+9,11), GOLD, 2)
		draw_polyline(PackedVector2Array([Vector2(sign-3,6), Vector2(sign-9,11), Vector2(sign-3,16)]), GOLD, 2)
	_draw_gate()


func _draw_gate() -> void:
	var live := TEAL if _gate.disabled else GOLD
	if shortcut:
		draw_texture_rect_region(TRESTLE, Rect2(FOOTBRIDGE, Vector2(160, 17)), Rect2(0, 0, 160, 17))
	var cable := PackedVector2Array([WINCH, Vector2(-874,-45), Vector2(-974,-48), Vector2(GATE_X,-26)])
	draw_polyline(cable, INK, 3)
	draw_polyline(cable, live, 1)
	draw_rect(Rect2(WINCH-Vector2(15,13),Vector2(30,26)), INK)
	draw_circle(WINCH, 10, Color("#58616e"))
	draw_arc(WINCH, 8, -2.7, 2.7, 12, live, 2)
	for i in 3:
		var pos := WINCH + Vector2(24 + i*8 + sin(_clock*4)*2, 0)
		draw_polyline(PackedVector2Array([pos + Vector2(4,-4),pos,pos+Vector2(4,4)]), live, 2)
	var lamp := Vector2(GATE_X,-26)
	draw_rect(Rect2(lamp-Vector2(7,6), Vector2(14,67)), INK)
	draw_rect(Rect2(lamp-Vector2(4,4), Vector2(8,8)), live)
	for i in 2:
		var tint := Color("#ee604d") if guards > i and not shortcut else TEAL
		draw_circle(Vector2(GATE_X, -41-i*9), 3, tint)
	draw_set_transform(Vector2(GATE_X, 13), _lift * -PI * 0.5)
	draw_rect(Rect2(0,-4,64,8), INK)
	draw_rect(Rect2(0,-2,62,4), Color("#ffebbe"))
	for i in 5:
		draw_rect(Rect2(12*i+3,-2,6,4), Color("#e2503a"))
	draw_set_transform(Vector2.ZERO)


func _draw_tower() -> void:
	var tip := Vector2(STOP_X - 66, -97)
	for side in [-1, 1]:
		draw_line(tip, tip+Vector2(13*side,132), INK, 2)
	for i in range(1, 8):
		var w := 1.6*i
		for side in [-1, 1]:
			draw_line(tip+Vector2(w*side,i*16), tip+Vector2(-(w+1.6)*side,(i+1)*16), INK, 1)
	draw_circle(tip, 3, Color("#ff7148"))
	var wave := fmod(_clock, 1.3) / 1.3
	for side in [-1, 1]:
		var angle := 0.0 if side == 1 else PI
		draw_arc(tip, 6+wave*21, angle-0.75, angle+0.75, 12, Color(GOLD,1-wave), 2)


static func make_olha() -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/night/olha.png")
	sprite.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.offset = Vector2(51, -636)
	sprite.scale = Vector2.ONE * (39.0 / 1290.0)
	return sprite
