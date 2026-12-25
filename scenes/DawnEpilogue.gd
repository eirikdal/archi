extends "res://scenes/BridgeEpilogue.gd"
## Olha boards with the same portable radio that started the call.
const Rescue := preload("res://scenes/DawnRescue.gd")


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
	dialogue = [
		["PETRO", "NICE SHORTCUT. WHO OPENED THE GATE?" if shortcut else "STREET IS CLEAR. ONE PASSENGER?", 0.6],
		["OLHA", "LYNX. CAME THROUGH THE ROOF." if shortcut else "TWO. RADIO GETS WINDOW SEAT.", 3.2],
		["PETRO", "ANY MORE CALLS?", 5.9],
		["OLHA", "GIVE ME A MINUTE. I'M ON THE BUS.", 7.9],
	]


func _advance_coach() -> void:
	var boarding := smoothstep(3.5, 5.4, elapsed)
	_olha.position = Vector2(lerpf(-20, -38, boarding), -absf(sin(boarding * 13)) * 2 - 6 * boarding)
	_olha.modulate.a = 1 - smoothstep(0.82, 1, boarding)
	_engine.volume_db = -17.0 - 15.0 * smoothstep(9.8, DURATION, elapsed)
	_engine.pitch_scale = 0.8 + 0.4 * smoothstep(8.8, 11.0, elapsed)
	for i in 2:
		var hero := _sova if i == 0 else _rys
		var t := smoothstep(6.0 + i * 0.6, 7.5 + i * 0.6, elapsed)
		if t > 0.0:
			hero.play("running")
			hero.position.x = lerpf(80 + 37*i, -35, t)
			hero.modulate.a = 1 - smoothstep(0.8, 1, t)


func _bus_x() -> float:
	return -161.0 - 46.0 * pow(minf(0.0, elapsed - 2.6), 2) + 54.0 * pow(maxf(0.0, elapsed - 9.0), 2)


func _draw() -> void:
	if not active:
		return
	_draw_coach(_bus_x())
	_draw_dialogue()


func _draw_passengers() -> void:
	if elapsed > 5.35:
		draw_rect(Rect2(108, -52, 10, 15), Color("#ffcd7e66"))
		draw_rect(Rect2(110, -47, 6, 6), Color("#f2ba80"))
		draw_rect(Rect2(109, -49, 7, 3), Color("#563440"))
		draw_rect(Rect2(109, -42, 8, 5), Color("#bd543b"))
		draw_rect(Rect2(109, -42, 8, 1), RADIO.GOLD)
	for i in 2:
		if elapsed > 7.35 + 0.6 * i:
			var x := 73 - i*15
			draw_rect(Rect2(x,-48,7,10), RADIO.INK)
			draw_rect(Rect2(x+1,-46,6,2), RADIO.TEAL if i else RADIO.GOLD)
