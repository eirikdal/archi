extends "res://scenes/ForestCrossing.gd"
## Work in Petro's frame of reference. Both roofs stay in shot.
signal arrived

const Coach := preload("res://scenes/BridgeEpilogue.gd")
const SIGNS := [3.0, 8.0]
const SPEED := 275.0
const GOLD := Color("#ffd574")
const TEAL := Color("#74ffe2")
const INK := Color("#10182c")
const ROOF := 35
const BEACON := -166
var elapsed := 0.0
var passed := 0
var boarded := false
var departure := 0.0
var _warned := false
var _hit := false
var _sound := AudioStreamPlayer.new()
var _engine := AudioStreamPlayer.new()
var _gantry := Node2D.new()


func _ready() -> void:
	z_index = -1
	texture_filter = TEXTURE_FILTER_NEAREST
	_platform(-30, 220)
	_platform(-215, -76)
	for x in [194, -108, -192]:
		_guard(x)
	_gantry.z_index = 4
	_gantry.draw.connect(_draw_sign)
	add_child(_gantry)
	_sound.stream = preload("res://art/effects/ng_enemy_lock.wav")
	_sound.bus = &"Warnings"
	add_child(_sound)
	_engine.stream = Coach.engine_loop()
	_engine.volume_db = -17
	_engine.bus = &"Effects"
	add_child(_engine)
	_engine.play()


func _guard(x: int) -> void:
	var guard := ScoutScript.new()
	guard.player = player
	guard.position = Vector2(x, ROOF)
	guard.advance_direction = 1 if x > 0 else -1
	guard.firing_lane = ScoutScript.FiringLane.HIGH
	guard.z_index = 2
	guard.defeated.connect(_on_scout_defeated)
	add_child(guard)
	# Both roofs are visible, even past the normal forest wake distance.
	guard.collision_layer = 2


func _platform(left: int, right: int) -> void:
	var roof := StaticBody2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(right - left, 80)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	roof.position = Vector2((left + right) * 0.5, ROOF + 40)
	roof.add_child(collision)
	add_child(roof)


func warning() -> bool:
	return passed < SIGNS.size() and elapsed >= SIGNS[passed] - 1.25


func objective() -> String:
	if departure > 0:
		return "PETRO  •  KYIV AHEAD!"
	if warning():
		return InputControls.current.prompt("S / ↓", "↓") + "   HOLD LOW!"
	if defeated_scouts < (5 if boarded else 3):
		return "PETRO  •  CLEAR ROOFS   %d / %d" % [defeated_scouts, 5 if boarded else 3]
	if not boarded:
		return "←   JUMP TO THE BEACON"
	if player.position.x < -25:
		return "BACK TO PETRO   →"
	return "PETRO  •  WATCH THE SIGNS"


func _physics_process(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	_engine.pitch_scale = 1.03 + sin(elapsed * 3) * 0.04
	queue_redraw()
	_gantry.queue_redraw()
	if departure > 0:
		departure += delta
		if departure >= 1.35:
			active = false
			arrived.emit()
		return
	player.position.x = clampf(player.position.x, -232, 235)
	if player.position.y > 77:
		player.position = Vector2(55, 34)
		player.velocity = Vector2.ZERO
		player.health.apply_damage(15)
		player.health.set_invulnerable(0.9)
		Feedback.burst(player, player.position, Vector2.UP, "dodge")
		return
	if warning():
		if not _warned:
			_warned = true
			_sound.pitch_scale = 0.65
			_sound.play()
		var x := _sign_x()
		if absf(player.position.x - x) <= 27 and not _hit and not player.crouching and not player._is_sliding:
			_hit = true
			player.health.apply_damage(25)
			Feedback.burst(player, player.position + Vector2.UP * 24, Vector2.LEFT, "hit")
		if x < -285:
			passed += 1
			_warned = false
			_hit = false
	if not active or not player.is_on_floor():
		return
	if not boarded and absf(player.position.x - BEACON) < 23:
		boarded = true
		_guard(82)
		_guard(168)
		_sound.pitch_scale = 1.7
		_sound.play()
		Feedback.burst(player, player.position, Vector2.UP, "wing")
	if boarded and player.position.x >= -25 and defeated_scouts == 5 and passed == SIGNS.size():
		departure = delta
		player.health.damage_enabled = false
		player.set_combat_enabled(false)
		# Remove stray tracers while the van falls back.
		for child in get_children():
			if child is ShotScript:
				child.queue_free()


func stop() -> void:
	super.stop()
	_engine.stop()
	_sound.stop()


func _sign_x() -> float:
	return 286.0 - (elapsed - SIGNS[passed]) * SPEED


func _draw_sign() -> void:
	if not active or not warning():
		return
	var x := roundf(_sign_x())
	var flash := GOLD if sin(elapsed * 19) > 0 else Color("#ff8046")
	# Fixed advance warning, then a striped lower edge at crouch clearance.
	if x > 235:
		x = 235
	_gantry.draw_set_transform(Vector2(x, 0))
	for column in [-16, 12]:
		_gantry.draw_rect(Rect2(column,-165,4,139), INK)
		_gantry.draw_rect(Rect2(column,-165,1,139), Color("#677181"))
	_gantry.draw_rect(Rect2(-23,-34,46,48), INK)
	_gantry.draw_rect(Rect2(-21,-32,42,38), Color("#9e3738"))
	_gantry.draw_rect(Rect2(-20,-31,40,36), Color("#391e32"))
	for i in 5:
		_gantry.draw_line(Vector2(-22+i*9,13), Vector2(-16+i*9,7), GOLD, 4)
	for y in [-24, -12]:
		_gantry.draw_polyline(PackedVector2Array([Vector2(-12,y), Vector2(0,y+8), Vector2(12,y)]), flash, 4)
	for side in [-1,1]:
		_gantry.draw_circle(Vector2(side*16,-36), 8, Color(flash,0.22))
		_gantry.draw_circle(Vector2(side*16,-36), 3, flash)


func _wheel(x: int) -> void:
	var center := Vector2(x, 111)
	draw_circle(center, 13, Color("#090f1e"))
	draw_circle(center, 9, Color("#343b50"))
	draw_circle(center, 6, INK)
	for i in 3:
		draw_rect(Rect2(center + Vector2.from_angle(elapsed * 20 + i * TAU / 3) * 4, Vector2(2,2)), Color("#8894a4"))


func _draw() -> void:
	var road := elapsed * SPEED
	draw_rect(Rect2(-256,104,512,62), INK)
	draw_rect(Rect2(-256,107,512,3), Color("#586079"))
	for i in 8:
		var x := roundf(i * 80 - fposmod(road, 80) - 256)
		draw_rect(Rect2(x,89,5,16), INK)
		draw_rect(Rect2(x,90,4,3), GOLD)
		draw_rect(Rect2(x,129,45,3), Color("#b89c78"))
	draw_rect(Rect2(-256,95,512,5), Color("#323d58"))
	var body := VillageScript.BUS
	body.size.y *= 72.0 / 82.0
	draw_texture_rect_region(VillageScript.ART, Rect2(-42,32,272,84), body, VillageScript.NIGHT)
	draw_rect(Rect2(-30,35,250,6), INK)
	draw_rect(Rect2(-30,35,250,1), TEAL)
	draw_rect(Rect2(-28,108,237,4), INK)
	for post in 8:
		draw_rect(Rect2(-23 + post*33,40,3,13), INK)
	# Driver, dashboard and cap inside the front window.
	draw_rect(Rect2(180,73,9,9), Color("#27334a"))
	draw_rect(Rect2(181,68,6,6), Color("#cd9166"))
	draw_rect(Rect2(180,66,9,3), INK)
	draw_rect(Rect2(186,70,1,1), INK)
	draw_line(Vector2(184,76),Vector2(191,79),Color("#ae8467"),2)
	draw_rect(Rect2(193,79,4,1), GOLD)
	_wheel(27)
	_wheel(183)
	draw_colored_polygon(PackedVector2Array([Vector2(215,94),Vector2(256,86),Vector2(256,114),Vector2(215,99)]),Color(GOLD,0.25))
	draw_set_transform(Vector2(-roundf(220 * departure * departure), 0))
	draw_rect(Rect2(-218,35,145,74), INK)
	draw_rect(Rect2(-215,38,139,66), Color("#4a4553"))
	draw_rect(Rect2(-211,43,93,46), Color("#313144"))
	for i in 10:
		draw_rect(Rect2(-208+9*i,46,3,40), Color("#454356"))
	draw_rect(Rect2(-112,44,36,32), Color("#162439"))
	draw_rect(Rect2(-109,46,30,4), Color("#537487"))
	draw_rect(Rect2(-109,51,29,1), Color("#334967"))
	draw_rect(Rect2(-107,79,8,2), INK)
	draw_rect(Rect2(-86,72,10,4), Color("#293240"))
	for vent in 4:
		draw_rect(Rect2(-87,81+vent*3,10,1), INK)
	for i in 5:
		draw_line(Vector2(-155+i*7,90),Vector2(-151+i*7,86),GOLD,3)
	for bolt in 7:
		draw_rect(Rect2(-210+bolt*20,39,2,2),Color("#8392a1"))
	draw_rect(Rect2(-215,94,139,4), Color("#bc543d"))
	draw_rect(Rect2(-215,35,139,2), GOLD)
	draw_rect(Rect2(-78,89,6,6), GOLD)
	draw_rect(Rect2(-218,81,4,10), Color("#fe6548"))
	_wheel(-187)
	_wheel(-103)
	var target := -6 if boarded else BEACON
	var glow := TEAL if boarded else GOLD
	draw_set_transform(Vector2(target, ROOF))
	draw_rect(Rect2(-15,0,30,4), glow)
	draw_rect(Rect2(-13,4,26,5), Color(glow,0.3))
	if departure == 0 and (not boarded or player.position.x < -25):
		var y := -43 + roundf(3 * sin(elapsed * 6))
		draw_polyline(PackedVector2Array([Vector2(-8,y),Vector2(0,y+6),Vector2(8,y)]), glow, 3)
