extends Node2D
## A quiet stop on the road. No collision, input consumption or combat rewards.
const Radio := preload("res://scenes/ForestRadio.gd")
const HOLD := 0.55
const COAT := Color("#cb5261")
const FUR := Color("#efac56")

var helped := false
var _shelter: bool
var _hold := 0.0
var _clock := 0.0
var _after := 0.0
var _partner := AnimatedSprite2D.new()


func _init(shelter: bool, restored := false) -> void:
	_shelter = shelter
	helped = restored
	_after = 3.0 if restored else 0.0
	texture_filter = TEXTURE_FILTER_NEAREST
	_partner.hide()
	add_child(_partner)


func update_help(player: PlayerBase, delta: float) -> void:
	var distance := player.position.distance_to(position)
	if distance > 440 and (_hold == 0 or _after > 2.2):
		return
	_clock += delta
	if helped:
		_after += delta
		_partner.modulate.a = 1.0 - smoothstep(0.25, 0.6, _after)
		_partner.visible = _after < 0.6
	else:
		var kneeling := distance <= 47 and player.is_on_floor() and player.crouching
		_hold = minf(HOLD, _hold + delta) if kneeling else 0.0
		_partner.visible = _hold > 0
		if kneeling:
			_partner.sprite_frames = player.partner_frames()
			_partner.scale = player.anim.scale
			_partner.position.y = player.anim.position.y
			_partner.flip_h = _shelter
			_partner.position.x = (-1 if _shelter else 1) * lerpf(18, 42, smoothstep(0, HOLD, _hold))
			_partner.play("running" if _hold < 0.38 else "crouching")
			helped = _hold >= HOLD
	queue_redraw()


func reply_finished() -> bool:
	return helped and _after >= 2.2


func _draw() -> void:
	if _shelter:
		_draw_shelter()
	else:
		_draw_stop()
	if reply_finished():
		return
	var label := "HOLD DOWN   /   LIGHTS" if _shelter else "HOLD DOWN   /   TEDDY"
	if helped:
		label = "WE CAN SEE THE STEPS!" if _shelter else "TWO SEATS, PLEASE!"
	var width := Radio.LETTERS.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 10
	var x := -roundf(width / 2)
	draw_rect(Rect2(x, -84, width, 19), Radio.INK)
	draw_string(Radio.LETTERS, Vector2(x + 5, -70), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15,
		Radio.TEAL if helped else Radio.GOLD)
	if not helped:
		draw_rect(Rect2(x, -67, width * _hold / HOLD, 2), Radio.TEAL)
		var tip := Vector2(0, -45 + roundf(2 * sin(_clock * 5)))
		for i in 2:
			draw_polyline(PackedVector2Array([tip + Vector2(-4,-4), tip, tip + Vector2(4,-4)]),
				Radio.INK if i == 0 else Radio.GOLD, 4 if i == 0 else 2)


static func teddy(canvas: Node2D, at: Vector2) -> void:
	for side in [-1, 1]:
		canvas.draw_circle(at + Vector2(side * 3, -3), 2, FUR)
	canvas.draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 9)), FUR)
	canvas.draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 2)), Radio.INK)
	canvas.draw_rect(Rect2(at + Vector2(-4, 3), Vector2(9, 2)), Radio.TEAL)


func _draw_stop() -> void:
	var hop := roundf(6 * absf(sin(minf(_after, 0.8) * TAU / 0.8)))
	draw_set_transform(Vector2(69, -hop))
	for side in [-1, 1]:
		draw_rect(Rect2(side * 3 - 2, -9, 4, 9), Radio.INK)
	draw_rect(Rect2(-8, -19, 16, 14), Radio.INK)
	draw_rect(Rect2(-7, -19, 14, 13), COAT)
	draw_rect(Rect2(3, -17, 4, 11), Color("#873859"))
	draw_rect(Rect2(-4, -16, 1, 9), Color("#ff9773"))
	draw_rect(Rect2(1, -13, 4, 2), Radio.GOLD)
	draw_rect(Rect2(-6, -29, 12, 11), Radio.INK)
	draw_rect(Rect2(-6, -26, 9, 7), Color("#ffcd98"))
	draw_rect(Rect2(-5, -25, 2, 2), Radio.INK)
	draw_rect(Rect2(-8, -32, 14, 6), COAT)
	draw_rect(Rect2(-9, -29, 17, 3), Color("#98334c"))
	draw_rect(Rect2(-6, -32, 8, 1), Color("#ff9773"))
	draw_circle(Vector2(0,-33), 3, Radio.GOLD)
	draw_rect(Rect2(-7, -20, 14, 3), Radio.GOLD)
	draw_line(Vector2(-5,-15), Vector2(-13,-14 + (0 if helped else sin(_clock * 6) * 4)), COAT, 4)
	draw_set_transform(Vector2.ZERO)
	var t := smoothstep(0, 0.38, _after)
	teddy(self, Vector2(lerpf(13, 60, t), -6 - 7*t - 22*sin(PI*t) - hop))


func _draw_shelter() -> void:
	draw_rect(Rect2(-121,-62,78,62), Color("#39384c"))
	draw_rect(Rect2(-124,-65,84,5), Radio.INK)
	draw_rect(Rect2(-124,-65,84,1), Color("#b89b86"))
	for row in 7:
		var y := -59 + row * 9
		draw_rect(Rect2(-121,y,78,1), Color("#202239"))
		for col in 3:
			draw_rect(Rect2(-119 + col*24 + (row%2)*10,y,1,9), Color("#29293d"))
	draw_rect(Rect2(-105,-48,46,48), Color("#777488"))
	draw_rect(Rect2(-102,-46,40,46), Radio.INK)
	for side in [-1, 1]:
		var rail: int = -82 + side * 24
		draw_line(Vector2(rail,-26), Vector2(rail + side*5,-10), Radio.INK, 3)
		draw_rect(Rect2(rail + side*5-1,-10,3,10), Radio.INK)
	for i in 4:
		draw_rect(Rect2(-102-i*2,-16+i*4,40+i*4,3), Color("#777488"))
	draw_line(Vector2(-82,-54), Vector2(-8,-54), Radio.INK, 2)
	draw_line(Vector2(-8,-54), Vector2(-8,-12), Radio.INK, 2)
	draw_rect(Rect2(-17,-19,18,19), Radio.INK)
	draw_rect(Rect2(-14,-16,12,5), Radio.TEAL if helped else COAT)
	for i in 3:
		var bulb := Vector2(-34 - i*24, -54)
		var lit := helped and _after >= i * 0.09
		draw_circle(bulb, 4, Radio.GOLD if lit else Radio.INK)
		if lit:
			draw_circle(bulb, 13, Color("#ffd37038"))
			draw_colored_polygon(PackedVector2Array([bulb, bulb + Vector2(-21,54),
				bulb + Vector2(21,54)]), Color("#ffd37034"))
	for i in 2:
		var t := smoothstep(0.15 + i*0.2, 1.0 + i*0.2, _after)
		var feet := Vector2(-149 - 19*i + 69*t, -roundf(t*15 + absf(sin(t*PI*5))*2))
		var coat := COAT if i else Color("#339caa")
		for side in [-1, 1]:
			var stride := roundf(side * sin(t*TAU*3) * 3)
			draw_rect(Rect2(feet + Vector2(side*3-2+stride,-9), Vector2(4,9)), Radio.INK)
		draw_rect(Rect2(feet - Vector2(7,21), Vector2(14,16)), Radio.INK)
		draw_rect(Rect2(feet - Vector2(6,20), Vector2(12,14)), coat)
		draw_rect(Rect2(feet - Vector2(6,17), Vector2(4,11)), Color("#27163477"))
		draw_rect(Rect2(feet - Vector2(3,17), Vector2(4,8)), coat.lightened(0.2))
		draw_rect(Rect2(feet - Vector2(6,21), Vector2(13,3)), Radio.GOLD if i else Radio.TEAL)
		draw_rect(Rect2(feet - Vector2(4,27), Vector2(8,7)), Color("#ffca96"))
		draw_rect(Rect2(feet + Vector2(2,-25), Vector2(2,2)), Radio.INK)
		draw_rect(Rect2(feet - Vector2(5,27), Vector2(3,6)), Color("#533847"))
		draw_rect(Rect2(feet - Vector2(5,32), Vector2(8,3)), Radio.INK)
		draw_rect(Rect2(feet - Vector2(6,30), Vector2(11,5)), Radio.INK)
		draw_rect(Rect2(feet - Vector2(5,28), Vector2(11,2)), coat)
