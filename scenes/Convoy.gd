extends "res://scenes/ForestCrossing.gd"
## A fixed camera follows the occupied coach. The other lane is a repeating offer.
signal depot
signal arrived

const Depot := preload("res://scenes/Depot.gd")
const Art := preload("res://scenes/PoltavaStory.gd")
const Radio := preload("res://scenes/ForestRadio.gd")
const Coach := preload("res://scenes/BridgeEpilogue.gd")
const PIT_X := 920
const TAKEOFF := 1.04
const EDGE := 23
const INK := Color("#10182c")
const GOLD := Color("#ffda70")
const NAMES := ["01 PETRO", "02 LIDA", "03 LEVKO", "04 NADIA"]
const STOPS := ["DEPOT", "MILL", "MARKET", "RIDGE"]
const SIGNAL := 1.5
const LEVEL := 2.5
const LEAVE := 6.2
const CYCLE := 7.6
var rolling := false
var inspecting := false
var rising := 0.0
var leg := 0
var driver := 3
var side := -1
var clock := 0.0
var elapsed := 0.0
var pass_number := 0
var caught := false
var last_hero := ""
var outgoing := -1
var _road := StaticBody2D.new()
var _home := StaticBody2D.new()
var _visitor := StaticBody2D.new()
var _engine := AudioStreamPlayer.new()
var _bell := AudioStreamPlayer.new()

func _ready() -> void:
	z_index = -3
	texture_filter = TEXTURE_FILTER_NEAREST
	_platform(_road, 1600, 480)
	_platform(_home, 217, -132)
	_platform(_visitor, 217, 132)
	_home.collision_layer = 0
	_visitor.collision_layer = 0
	for x in [260, 494, 610]:
		var guard := ScoutScript.new()
		guard.position = Vector2(x, 35)
		guard.player = player
		guard.z_index = 4
		guard.defeated.connect(_on_scout_defeated)
		add_child(guard)
	_engine.stream = Coach.engine_loop()
	_engine.bus = &"Effects"
	_engine.volume_db = -21
	add_child(_engine)
	_bell.stream = Radio.CHIRP
	_bell.bus = &"Effects"
	add_child(_bell)

func _platform(body: StaticBody2D, width: int, x: int) -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 80)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.position = Vector2(x, 75)
	body.add_child(collision)
	add_child(body)

func lift() -> void:
	rising = 0.01

func _board_roof() -> void:
	# The normal player physics are suspended from inspection until launch.
	var jump := clampf((rising-TAKEOFF)/0.64,0,1)
	if jump <= 0:
		return
	player.gfx.scale.x = 1
	player.position = Vector2(920 + 115*jump,35 - 97*jump - 156*jump*(1-jump)).round()
	if jump < 1:
		player._play("jumping")
		player.anim.frame = mini(7,int(jump*8))
	else:
		player._play("breathe_idle")
	var camera := player.get_node("Camera2D") as Camera2D
	camera.global_position = Vector2(992,-42).lerp(Vector2(1140,-106),smoothstep(0,1,jump)).round()
	camera.force_update_scroll()

func launch() -> void:
	rolling = true
	inspecting = false
	rising = 0
	_road.collision_layer = 0
	_home.collision_layer = 1
	player.position = Vector2(-105, 34)
	player.velocity = Vector2.ZERO
	player.set_combat_enabled(true)
	player.health.damage_enabled = true
	var camera := player.get_node("Camera2D") as Camera2D
	camera.set_physics_process(false)
	camera.global_position = Vector2(0,-9)
	camera.force_update_scroll()
	for unit in get_children():
		if unit is ScoutScript or unit is ShotScript:
			unit.queue_free()
	_engine.play()

func stop() -> void:
	super.stop()
	_engine.stop()
	_bell.stop()

func offer() -> int:
	if leg == 0:
		return 0
	if leg == 1:
		return 1 + pass_number % 2
	return 3 if pass_number % 2 == 1 else 3 - driver

func level() -> bool:
	return clock >= LEVEL and clock <= LEAVE

func objective() -> String:
	if leg == 4:
		return "FOUR BUSES CLEAR"
	if not rolling:
		return "POLTAVA   •   DEPOT   " + Depot.direction(true) if not inspecting else "TARAS   •   MECHANIC"
	if leg == 3:
		var key := "M/2" if last_hero == "Sova" else "M/1"
		return InputControls.current.prompt(key, "RB" if last_hero == "Sova" else "LB") + "   SWITCH • FREE THE BUS"
	var arrow := Depot.direction(side < 0)
	var target := ["PETRO", "EITHER DRIVER", "NADIA"][leg] as String
	if clock < SIGNAL:
		return "WATCH FOR " + target
	if leg == 2 and offer() != 3:
		return "DUCK   •   WAIT FOR 04 NADIA"
	if not level():
		return "WAIT   •   " + NAMES[offer()]
	return arrow + "   JUMP NOW   •   " + NAMES[offer()]

func _physics_process(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	queue_redraw()
	if not rolling:
		player.position.x = maxf(-60, player.position.x)
		if rising > 0:
			rising += delta
			_board_roof()
			if rising >= 1.8:
				launch()
		elif not inspecting and player.position.x >= PIT_X:
			inspecting = true
			player.position = Vector2(PIT_X,35)
			var camera := player.get_node("Camera2D") as Camera2D
			camera.global_position = Vector2(PIT_X+72,-42)
			camera.force_update_scroll()
			player.health.damage_enabled = false
			finish()
			active = true
			depot.emit()
		return
	player.position.x = clampf(player.position.x, -230, 230)
	clock += delta
	if player.position.y > 78:
		player.position = Vector2(side * 95, 34)
		player.velocity = Vector2.ZERO
		player.health.apply_damage(12)
		player.health.set_invulnerable(0.9)
		return
	if leg == 3:
		if player.hero_id != last_hero:
			leg = 4
			clock = 0
			player.health.damage_enabled = false
			player.position.y = 35
			player.position.x = side * clampf(player.position.x * side, 44, 222)
			player.set_combat_enabled(false)
			player._swap_time = 0
			_bell.pitch_scale = 1.65
			_bell.play()
		return
	if leg == 4:
		if clock > 1.2:
			arrived.emit()
		return
	if clock >= CYCLE:
		clock = 0
		pass_number += 1
		caught = false
	if clock >= SIGNAL and clock - delta < SIGNAL:
		_bell.pitch_scale = 0.8 + offer() * 0.19
		_bell.play()
	# Hold the roof for a jump already in flight.
	if clock > LEAVE and _visitor.collision_layer and not player.is_on_floor() and player.position.x * side < EDGE:
		clock = LEAVE
	_visitor.collision_layer = 1 if level() else 0
	if player.is_on_floor() and player.position.x * side < -10 and level():
		outgoing = driver
		driver = offer()
		clock = 0
		if leg == 2 and driver != 3:
			# The local driver takes you round for another pass.
			pass_number += 1
		else:
			leg += 1
			pass_number = 0
		side *= -1
		_home.position.x = side * 132
		_visitor.position.x = -side * 132
		_visitor.collision_layer = 0
		caught = false
		last_hero = player.hero_id
		player.earn_teamwork(20)
		return
	if not caught and clock >= 5.65:
		caught = true
		if not player.crouching and player.is_on_floor() and absf(player.position.x - side * 140) < 65:
			player.health.apply_damage(18)
			Feedback.burst(player, player.position, Vector2.UP, "hit")

func _draw() -> void:
	var center := (player.get_node("Camera2D") as Camera2D).global_position
	var x := roundi(center.x)

	var offset := roundi(720+100*sin(elapsed*0.16)) if rolling else clampi(roundi(x * 0.89),0,915)
	var road := 105 if rolling else 35
	draw_texture_rect_region(Depot.FIELDS,Rect2(x-256,road-306,512,300),Rect2(offset,0,512,300))
	# Move the foreground independently of the distant ridge.
	var first := x - 256 - posmod(roundi(elapsed*245) if rolling else x,956)
	for i in 2:
		draw_texture_rect_region(Depot.FIELDS,Rect2(first+956*i,road-6,956,84),Rect2(16,300,956,84))
	if not rolling:
		if player.position.y >= 34:
			Depot.shadow(self,Vector2(player.position.x,35),17,2)
		for post in [135,420,720]:
			draw_texture_rect_region(Depot.ROAD,Rect2(post-18,-6,37,40),Rect2(0,90,37,40))
		var lift_y := roundi(14 * smoothstep(0.25,1.1,rising))
		Depot.shadow(self,Vector2(1058,42),116,6)
		for foot in [1022,1086]:
			draw_texture_rect_region(Depot.ROAD,Rect2(foot-26,12-lift_y,52,28+lift_y),
				Rect2(40,98,52,42))
		_bus(1058,-48-lift_y,3,rising > 1.05)
		if rising > 0 and rising < TAKEOFF:
			draw_rect(Rect2(818,-42,118,28),INK)
			_text(818,-24,118,"YIZHAK  /  13",GOLD)
		if rising < TAKEOFF:
			_sign(1060,-92,"43 WAITING / PETRO 12")
		return
	_bus(side*132,35,driver,false)
	if clock < 1.3 and outgoing >= 0:
		_bus(-side*(132+roundi(265*smoothstep(0,1.3,clock))),35,outgoing,false)
	if leg < 3 and clock >= SIGNAL:
		var distance := 132 + roundi(220*(1-smoothstep(SIGNAL,LEVEL,clock)+smoothstep(LEAVE,CYCLE,clock)))
		_bus(-side*distance,35,offer(),not level())
	if leg >= 3 or clock >= 3.7:
		_claw()

func _bus(cx: int, top: int, id: int, tipped: bool) -> void:
	var accent: Color = Art.LIVERY[id]
	if rolling:
		Depot.shadow(self,Vector2(cx,top+86),115,5)
	Depot.coach(self,Vector2(cx-115,top-2),id)
	draw_set_transform(Vector2(cx-16,top+47), -0.045 if tipped else 0)
	Depot.board(self)
	draw_string(Radio.DISPLAY,Vector2(-40,4),NAMES[id]+" / "+STOPS[id],HORIZONTAL_ALIGNMENT_CENTER,80,11,accent)
	draw_set_transform(Vector2.ZERO)

func _sign(cx: int, top: int, words: String) -> void:
	draw_rect(Rect2(cx-94,top,188,22),INK)
	_text(cx-94,top+16,188,words,GOLD)

func _text(x: int,y: int,width: int,words: String,color: Color) -> void:
	draw_string(Radio.DISPLAY,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_CENTER,width,13,color)

func _claw() -> void:
	var cx := side * 140
	var depth := smoothstep(5.1,5.65,clock) - smoothstep(5.85,6.45,clock)
	if leg >= 3:
		depth = 1.0 if leg == 3 else 1.0 - smoothstep(0,0.85,clock)
	# The same crooked arm appears later on Mykola's trailer.
	var tip := roundi(-41+depth*73)
	draw_rect(Rect2(cx-65,30,130,5), Color("#962738"))
	for i in 10:
		draw_line(Vector2(cx-64+i*13,34),Vector2(cx-59+i*13,28),GOLD,3)
	draw_rect(Rect2(cx-5,-160,10,tip+136),INK)
	draw_rect(Rect2(cx-2,-160,4,tip+136),Color("#cc6127"))
	for d in [-1,1]:
		var path := PackedVector2Array([Vector2(cx,tip-34),Vector2(cx+d*54,tip-30),Vector2(cx+d*60,tip),Vector2(cx+d*44,tip-4)])
		draw_polyline(path,INK,11)
		draw_polyline(path,Color("#db5826"),6)
		draw_circle(path[1],5,GOLD)
	draw_circle(Vector2(cx,tip-34),11,INK)
	draw_circle(Vector2(cx,tip-34),6,GOLD)
	if leg < 3 and not caught:
		_sign(cx,-49,"REPO  •  DUCK")
	if leg == 4:
		var t := smoothstep(0, 0.85, clock)
		var at := player.position.lerp(Vector2(cx + 35 * side,35),t)
		at.y -= 16 + 62 * sin(PI*t)
		var frames := player.partner_frames()
		var pose := frames.get_frame_texture("jumping", mini(6, int(t*8))) if t < 1 else frames.get_frame_texture("breathe_idle",0)
		draw_set_transform(at,0,player.anim.scale * Vector2(side,1))
		draw_texture(pose, -pose.get_size() * 0.5)
		draw_set_transform(Vector2.ZERO)
