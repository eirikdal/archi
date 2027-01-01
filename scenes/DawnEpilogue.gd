extends "res://scenes/BridgeEpilogue.gd"
## Olha boards with the same portable radio that started the call.
const Rescue := preload("res://scenes/DawnRescue.gd")


var lights := false
var wreck_x := 0.0
var _olha: Sprite2D


func begin(player: PlayerBase, camera: Camera2D, stop_x: float, shortcut: bool) -> void:
	super.begin(player, camera, stop_x - 145, false)
	_olha = Rescue.make_olha()
	_olha.flip_h = true
	_olha.offset.x = -51
	add_child(_olha)
	_sova.position.x = 80
	_rys.position.x = 117
	_sova.flip_h = true
	_rys.flip_h = true
	duration = 16.0
	captions_end = 14.8
	dialogue = pickup_lines(shortcut, lights)


static func pickup_lines(shortcut: bool, lit: bool) -> Array:
	return [
		["PETRO", "THAT SHORTCUT STILL OPEN?" if shortcut else "YOU CLEAR THE STREET?", 0.60],
		["RYS", "ROOF'S CLEAR. SKY TOO." if shortcut else "STREET'S CLEAR. SKY TOO.", 3.2],
		["OLHA", "KEEP A SEAT FOR THE RADIO.", 5.8],
		["PETRO", "WINDOW SEAT. ONE WAY?", 8.6],
		["OLHA", "SHELTER LIT. WHO NEEDS A LIFT?" if lit else "OLHA HERE. WHO NEEDS A LIFT?", 12.0],
	]


func _advance_coach() -> void:
	var boarding := smoothstep(3.5, 5.4, elapsed)
	_olha.position = Vector2(lerpf(-20, -38, boarding), -absf(sin(boarding * 13)) * 2 - 6 * boarding)
	_olha.modulate.a = 1 - smoothstep(0.82, 1, boarding)
	_engine.volume_db = -17.0 - 15.0 * smoothstep(13.8, duration, elapsed)
	_engine.pitch_scale = 0.8 + 0.4 * smoothstep(12.8, 15.0, elapsed)
	for i in 2:
		var hero := _sova if i == 0 else _rys
		var t := smoothstep(6.0 + i * 0.6, 7.5 + i * 0.6, elapsed)
		if t > 0.0:
			hero.play("running")
			hero.position.x = lerpf(80 + 37*i, -35, t)
			hero.modulate.a = 1 - smoothstep(0.8, 1, t)


func _bus_x() -> float:
	return -161.0 - 46.0 * pow(minf(0.0, elapsed - 2.6), 2) + 54.0 * pow(maxf(0.0, elapsed - 13.0), 2)


func _draw() -> void:
	if not active:
		return
	var source := wreck_x - global_position.x
	for i in 5:
		var rise := fmod(elapsed * 0.48 + float(i) / 5.0, 1.0)
		var tint := Color(0.24, 0.24, 0.29, (1.0 - rise) * 0.18)
		draw_circle(Vector2(source - 18.0 - rise * 18.0, -28.0 - rise * 36.0), 2.0 + rise * 7.0, tint)
	_draw_coach(_bus_x())
	_draw_dialogue()


func _draw_passengers() -> void:
	if elapsed > 5.35:
		draw_rect(Rect2(108, -52, 10, 15), Color("#ffcd7e66"))
		draw_rect(Rect2(110, -47, 6, 6), Color("#f2ba80"))
		draw_rect(Rect2(109, -49, 7, 3), Color("#563440"))
		draw_rect(Rect2(109, -42, 8, 5), Color("#bd543b"))
		draw_rect(Rect2(109, -42, 8, 1), RADIO.GOLD)
	# She raises the set to the window before she opens the channel.
	if elapsed >= 5.8:
		var y := -42 - roundi(5 * smoothstep(10.8, 11.6, elapsed))
		draw_rect(Rect2(97, y, 8, 6), RADIO.INK)
		draw_rect(Rect2(98, y + 1, 6, 2), RADIO.GOLD)
		draw_rect(Rect2(98, y - 8, 1, 8), Color("#c6e4ec"))
		draw_rect(Rect2(104, y + 3, 6, 3), Color("#bd543b"))
		draw_rect(Rect2(103, y + 2, 3, 3), Color("#f2ba80"))
		if elapsed >= 11.8:
			for bar in 3:
				draw_rect(Rect2(90 + bar * 2, y - bar * 2, 1, 2 + bar * 2), RADIO.GOLD)
	for i in 2:
		if elapsed > 7.35 + 0.6 * i:
			var x := 73 - i*15
			draw_rect(Rect2(x,-48,7,10), RADIO.INK)
			draw_rect(Rect2(x+1,-46,6,2), RADIO.TEAL if i else RADIO.GOLD)
