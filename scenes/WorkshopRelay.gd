extends Node2D
## An optional, harmless practice relay which rewards the two signature powers.
const REFLECT_X := 6374.0
const RECEIVER := Vector2(6450, 20)
const LADDER_SURFACE := Vector2(6408, -8)
const WINCH := Vector2(6548, -54)
const CRATE_GROUND := Vector2(6568, 26)
const CRATE_START := Vector2(6568, -34)
const PULSE_SPEED := 145.0
const CYCLE := 2.2
const WARNING := 0.55
const LADDER_TIME := 0.65
const GOLD := Color("#ffd176")
const TEAL := Color("#72e1de")
const INK := Color("#17263b")
const STEEL := Color("#71899a")
const DARK_STEEL := Color("#43566c")

var player: PlayerBase
var powered := false
var released := false
var collected := false
var notice := 0.0
var healed_amount := 0
var pulse_active := false
var pulse_reflected := false
var pulse_position := RECEIVER
var _cycle_elapsed := 0.0
var _ladder_progress := 0.0
var _crate_y := CRATE_START.y
var _crate_velocity := 0.0
var _ladder_step: CollisionShape2D

func _ready() -> void:
	var body := StaticBody2D.new()
	body.position = LADDER_SURFACE + Vector2(0, 3)
	_ladder_step = CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(32, 6)
	_ladder_step.shape = shape
	_ladder_step.one_way_collision = true
	_ladder_step.one_way_collision_margin = 2.0
	_ladder_step.disabled = true
	body.add_child(_ladder_step)
	add_child(body)

func _physics_process(delta: float) -> void:
	notice = maxf(0.0, notice - delta)
	if not powered:
		_update_pulse(delta)
	elif _ladder_progress < 1.0:
		_ladder_progress = minf(1.0, _ladder_progress + delta / LADDER_TIME)
		if _ladder_progress == 1.0:
			_ladder_step.set_deferred("disabled", false)
	if released and not collected:
		if _crate_y < CRATE_GROUND.y:
			_crate_velocity += 240.0 * delta
			_crate_y = minf(CRATE_GROUND.y, _crate_y + _crate_velocity * delta)
		elif player.is_on_floor() and player.global_position.distance_to(CRATE_GROUND + Vector2(0, 9)) < 23.0:
			var previous := player.health.current
			player.health.heal(25)
			healed_amount = player.health.current - previous
			if player.health.shielded:
				player.play_pickup()
			else:
				player.health.grant_shield()
			collected = true
			notice = 3.5
	if absf(player.position.x - RECEIVER.x) < 450.0:
		queue_redraw()

func _update_pulse(delta: float) -> void:
	if absf(player.global_position.x - RECEIVER.x) > 340.0:
		pulse_active = false
		_cycle_elapsed = 0.0
		return
	if not pulse_active:
		_cycle_elapsed += delta
		if _cycle_elapsed >= CYCLE:
			pulse_position = RECEIVER
			pulse_active = true
			pulse_reflected = false
			_cycle_elapsed = 0.0
		return
	var direction := 1.0 if pulse_reflected else -1.0
	var next := pulse_position + Vector2(direction * PULSE_SPEED * delta, 0)
	if not pulse_reflected and player.mirror_intercept(pulse_position, next) > 0:
		pulse_reflected = true
		return
	pulse_position = next
	if pulse_reflected and pulse_position.x >= RECEIVER.x:
		powered = true
		pulse_active = false
		add_to_group("lynx_target")
		player.play_pickup(true)
	elif not pulse_reflected and pulse_position.x < REFLECT_X - 43.0:
		pulse_active = false

# The existing Lynx Strike uses this interface for each target along its swept path.
func lynx_target_center() -> Vector2:
	return WINCH

func lynx_target_radius() -> float:
	return 13.0

func lynx_strike() -> bool:
	if not powered or released or player.hero_id != "Rys":
		return false
	released = true
	remove_from_group("lynx_target")
	return true

func stop() -> void:
	pulse_active = false
	if is_in_group("lynx_target"):
		remove_from_group("lynx_target")
	set_physics_process(false)
	queue_redraw()

func instruction(x: float, y: float) -> String:
	if notice > 0.0:
		return "CRATE  •  Armor +%d HP" % healed_amount if healed_amount else "CRATE  •  Armor ready"
	if collected or x < REFLECT_X - 80.0 or x > CRATE_GROUND.x + 60.0:
		return ""
	if not powered:
		if y < -24.0 or x > RECEIVER.x - 15.0:
			return ""
		if x < REFLECT_X - 32:
			return "Optional relay  •  Gold arrows →"
		if player.hero_id != "Sova":
			return "1 Sova  •  Face the relay →"
		if player.mirror_active():
			return "Mirror Wing  •  Hold position"
		if not player.signature_ready():
			return "Relay  •  Wait for Q"
		if _cycle_elapsed >= CYCLE - WARNING or (pulse_active and pulse_position.x > x):
			return "Q  •  Reflect now →"
		return "Relay  •  Q on gold →"
	if released:
		if y < 20:
			return "Supply crate  ↓ Street"
		return "← Supply crate" if x > CRATE_GROUND.x else "Supply crate →"
	if absf(y - LADDER_SURFACE.y) < 2 and player.is_on_floor():
		return "2 Rys  •  Jump to roof →"
	if y > -28.0:
		return "← Ladder  •  2 Rys" if x > LADDER_SURFACE.x + 16 else "2 Rys  •  Jump to ladder ↑"
	if player.signature_ready():
		return "2 Rys  •  Q Dash → Winch" if x < WINCH.x else "2 Rys  •  Q Dash ← Winch"
	return "Winch powered  •  Wait for Q"

func _draw() -> void:
	var signal_color := TEAL if powered else DARK_STEEL
	if not powered and (pulse_active or _cycle_elapsed > CYCLE - WARNING):
		signal_color = GOLD
	# Follow the cable from the receiver up the workshop wall to the winch.
	var cable := PackedVector2Array([RECEIVER + Vector2(0, -7), Vector2(6469, 2),
		Vector2(6469, -38), Vector2(6480, -50), WINCH])
	draw_polyline(cable, INK, 4.0)
	draw_polyline(cable, signal_color, 2.0)
	for joint in [Vector2(6469, 2), Vector2(6469, -38), Vector2(6480, -50)]:
		draw_rect(Rect2(joint - Vector2(2, 2), Vector2(4, 4)), STEEL)
	_draw_ladder(signal_color)
	_draw_sentry(signal_color)
	_draw_winch(signal_color)
	if not collected:
		_draw_crate()
	if not powered:
		_draw_reflect_mark()
		if not pulse_active and _cycle_elapsed > CYCLE - WARNING:
			for x in range(int(REFLECT_X) - 4, int(RECEIVER.x) - 5, 11):
				draw_line(Vector2(x, RECEIVER.y), Vector2(x + 6, RECEIVER.y), GOLD, 1.0)
		if pulse_active:
			var trail := Vector2(-10 if pulse_reflected else 10, 0)
			var color := TEAL if pulse_reflected else GOLD
			draw_circle(pulse_position, 7.0, Color(color, 0.18))
			draw_circle(pulse_position, 3.5, color)
			draw_line(pulse_position + trail, pulse_position, color, 3.0)
			draw_line(pulse_position + trail * 0.7, pulse_position, Color("#fffeef"), 1.0)

func _draw_ladder(signal_color: Color) -> void:
	var top := Vector2(LADDER_SURFACE.x, -45)
	var bottom := top.lerp(LADDER_SURFACE, _ladder_progress)
	draw_rect(Rect2(top + Vector2(12, -5), Vector2(17, 5)), INK)
	draw_rect(Rect2(top + Vector2(12, -4), Vector2(17, 2)), STEEL)
	draw_rect(Rect2(top + Vector2(-16, -5), Vector2(32, 5)), INK)
	draw_rect(Rect2(top + Vector2(-14, -4), Vector2(28, 2)), signal_color)
	if _ladder_progress <= 0.0:
		return
	for side in [-10, 10]:
		draw_line(top + Vector2(side, 0), bottom + Vector2(side, 0), INK, 4.0)
		draw_line(top + Vector2(side, 0), bottom + Vector2(side, 0), STEEL, 2.0)
	for y in range(int(top.y + 4), int(bottom.y), 7):
		draw_rect(Rect2(top.x - 10, y, 20, 2), DARK_STEEL)
		draw_rect(Rect2(top.x - 9, y, 18, 1), signal_color)
	draw_rect(Rect2(bottom + Vector2(-16, 0), Vector2(32, 4)), INK)
	draw_rect(Rect2(bottom + Vector2(-16, 0), Vector2(32, 2)), signal_color)

func _draw_sentry(signal_color: Color) -> void:
	var receiver := RECEIVER
	# The receiver collar is integrated into the front of the practice emitter.
	draw_rect(Rect2(receiver + Vector2(10, 3), Vector2(12, 12)), INK)
	draw_rect(Rect2(receiver + Vector2(7, 8), Vector2(17, 3)), DARK_STEEL)
	draw_rect(Rect2(receiver + Vector2(-4, -12), Vector2(30, 18)), INK)
	draw_rect(Rect2(receiver + Vector2(0, -11), Vector2(24, 13)), DARK_STEEL)
	draw_rect(Rect2(receiver + Vector2(2, -11), Vector2(22, 2)), STEEL)
	draw_rect(Rect2(receiver + Vector2(-5, -5), Vector2(9, 10)), STEEL)
	draw_rect(Rect2(receiver + Vector2(-6, -3), Vector2(5, 6)), signal_color)
	draw_rect(Rect2(receiver + Vector2(11, -8), Vector2(8, 5)), INK)
	draw_rect(Rect2(receiver + Vector2(12, -7), Vector2(6, 3)), signal_color)
	for i in 4:
		draw_rect(Rect2(receiver + Vector2(2 + i * 2, -7), Vector2(1, 6)), INK)
	for dx in [11, 15, 19]:
		draw_rect(Rect2(receiver + Vector2(dx, 0), Vector2(2, 1)), GOLD if _cycle_elapsed > CYCLE - WARNING else STEEL)

func _draw_winch(signal_color: Color) -> void:
	draw_rect(Rect2(WINCH + Vector2(-11, -15), Vector2(22, 22)), INK)
	draw_rect(Rect2(WINCH + Vector2(-10, -14), Vector2(20, 19)), DARK_STEEL)
	draw_rect(Rect2(WINCH + Vector2(-8, -12), Vector2(16, 15)), STEEL)
	draw_circle(WINCH + Vector2(0, -4), 7.5, INK)
	draw_arc(WINCH + Vector2(0, -4), 5, -2.4, 0.5 if released else 3.5, 9, signal_color, 2.0)
	if powered and not released:
		for offset in [0, 6]:
			var p := WINCH + Vector2(-24 + offset, -4)
			draw_polyline(PackedVector2Array([p + Vector2(-3, -4), p, p + Vector2(-3, 4)]), TEAL, 2.0)

func _draw_crate() -> void:
	var center := Vector2(CRATE_START.x, _crate_y)
	if not released:
		draw_line(WINCH + Vector2(10, -5), Vector2(center.x, center.y - 9), INK, 2.0)
	var rect := Rect2(center - Vector2(10, 9), Vector2(20, 18))
	draw_rect(rect, INK)
	draw_rect(rect.grow(-1), Color("#79543a"))
	draw_rect(rect.grow(-3), Color("#ba8f57"))
	for row in [-4, 0, 4]:
		draw_rect(Rect2(center + Vector2(-8, row), Vector2(16, 1)), Color("#674535"))
	for dx in [-8, 6]:
		draw_rect(Rect2(center + Vector2(dx, -8), Vector2(2, 16)), DARK_STEEL)
		for dy in [-7, 5]:
			draw_rect(Rect2(center + Vector2(dx, dy), Vector2(2, 1)), STEEL)
	draw_rect(Rect2(center - Vector2(5, 6), Vector2(10, 12)), INK)
	var light := TEAL if released else Color("#aba58a")
	draw_line(center + Vector2(-3, 0), center + Vector2(3, 0), light, 2.0)
	draw_line(center + Vector2(0, -3), center + Vector2(0, 3), light, 2.0)

func _draw_reflect_mark() -> void:
	for i in 3:
		var point := Vector2(REFLECT_X - 12 + i * 8, 32)
		draw_line(point + Vector2(-3, -3), point, GOLD, 2.0)
		draw_line(point, point + Vector2(-3, 3), GOLD, 2.0)
