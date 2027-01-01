extends Node2D
## The route is revealed by distance along the road, independent of frame rate.
const Campaign := preload("res://scripts/Campaign.gd")
const Chart := preload("res://scenes/Ukraine.gd")
const Village := preload("res://scenes/Village.gd")
const Radio := preload("res://scenes/ForestRadio.gd")
const DURATION := 9.9
const ARRIVAL := 5.5
const CARD := 6.8
const RED := Color("#df4331")
const INK := Color("#152439")
const SEA := Color("#163450")
const CREAM := Color("#ffeabe")
const RUST := Color("#d7795e")
const HATCH := Color("#8d382f8c")
const CITIES := {
	"KHARKIV": Vector2(36.23, 49.99), "DNIPRO": Vector2(35.05, 48.46),
	"ODESA": Vector2(30.73, 46.48), "DONETSK": Vector2(37.80, 48.0),
	"SIMFEROPOL": Vector2(34.1, 44.95), "VINNYTSIA": Vector2(28.47, 49.23),
	"POLTAVA": Vector2(34.55, 49.59),
	"UZHHOROD": Vector2(22.3, 48.62), "ZAPORIZHZHIA": Vector2(35.14, 47.84),
}
var border := PackedVector2Array(Chart.BORDER)
var road := Curve2D.new()
var occupied: Array[PackedVector2Array] = []
var destination: int
var time := 0.0
var distance := 0.0
var _paper := Node2D.new()
var _stamp := AudioStreamPlayer.new()


func begin(stop: int) -> void:
	destination = stop
	var target: Dictionary = Campaign.STOPS[stop]
	road.add_point(Chart.project_point(Campaign.STOPS[stop - 1].point))
	for waypoint: Vector2 in target.road:
		road.add_point(Chart.project_point(waypoint))
	road.add_point(Chart.project_point(target.point))
	for zone: Array in Chart.OCCUPIED:
		occupied.append_array(Geometry2D.intersect_polygons(border, PackedVector2Array(zone)))
	_paper.show_behind_parent = true
	_paper.draw.connect(_draw_paper)
	add_child(_paper)
	_stamp.bus = &"Effects"
	_stamp.stream = preload("res://art/effects/ng_pickup.wav")
	add_child(_stamp)
	advance(0.0)


func advance(seconds: float) -> void:
	if time < ARRIVAL and seconds >= ARRIVAL:
		_stamp.play()
	time = seconds
	distance = road.get_baked_length() * smoothstep(0.9, ARRIVAL, time)
	queue_redraw()


func _text(canvas: CanvasItem, at: Vector2, words: String, font_size: int, tint: Color) -> void:
	canvas.draw_string(Radio.LETTERS, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, tint)


func _draw_occupied(area: PackedVector2Array) -> void:
	_paper.draw_colored_polygon(area, RUST)
	# Diagonal ink stays distinct from the solid red bus trail.
	var bounds := Rect2(area[0], Vector2.ZERO)
	for point in area:
		bounds = bounds.expand(point)
	for x in range(int(bounds.position.x), int(bounds.end.x + bounds.size.y), 10):
		var line := PackedVector2Array([Vector2(x, bounds.position.y), Vector2(x - bounds.size.y, bounds.end.y)])
		for stripe in Geometry2D.intersect_polyline_with_polygon(line, area):
			_paper.draw_polyline(stripe, HATCH, 2)


func _draw_paper() -> void:
	var river := PackedVector2Array(Chart.DNIPRO)
	_paper.draw_rect(Rect2(0, 0, 1152, 648), SEA)
	for x in range(0, 1152, 36):
		_paper.draw_line(Vector2(x, 0), Vector2(x, 648), Color("#80cacc17"), 1)
	for y in range(0, 648, 36):
		_paper.draw_line(Vector2(0, y), Vector2(1152, y), Color("#80cacc17"), 1)
	_paper.draw_rect(Rect2(20, 20, 1112, 608), Color("#90c0c2"), false, 2)
	_paper.draw_rect(Rect2(26, 26, 1100, 596), Color("#588094"), false, 1)
	for x in [20, 1132]:
		for y in [20, 628]:
			_paper.draw_rect(Rect2(x-5,y-5,10,10), Radio.GOLD)
	_paper.draw_polyline(border, Color("#315569"), 22)
	_paper.draw_polyline(border, INK, 12)
	_paper.draw_colored_polygon(border, Color("#e6bf80"))
	for area in occupied:
		_draw_occupied(area)
	_paper.draw_polyline(border, Color("#fff1be"), 3)
	var random := RandomNumberGenerator.new()
	random.seed = 218
	for i in 2200:
		var p := Vector2(random.randi_range(155, 1008), random.randi_range(45, 590))
		if not Geometry2D.is_point_in_polygon(p, border):
			continue
		_paper.draw_rect(Rect2(p, Vector2(random.randi_range(2, 8), 2)), Color("#8653231b") if i % 2 else Color("#fff4bd44"))
	# Printed clusters of forest and the Carpathian foothills.
	for i in 115:
		var p := Vector2(random.randi_range(170, 900), random.randi_range(90, 370))
		if not Geometry2D.is_point_in_polygon(p, border) or (p.y > 168 and p.x > 330 and p.x < 610):
			continue
		for j in 3:
			var a := p + Vector2(7 * j, -4 if j == 1 else 0)
			_paper.draw_polyline(PackedVector2Array([a, a+Vector2(3,-6), a+Vector2(6,0)]), Color("#86663744"), 1.8)
	_paper.draw_polyline(river, Color("#698d90"), 4)
	_paper.draw_polyline(river, Color("#aad0c2"), 1.5)
	for place: String in CITIES:
		if place == Campaign.STOPS[destination].city:
			continue
		var pos := Chart.project_point(CITIES[place])
		_paper.draw_circle(pos, 3.5, INK)
		var offset := Vector2(8, 6)
		if place in ["KHARKIV", "DONETSK", "ZAPORIZHZHIA"]:
			# Set these names west of their markers, clear of the hatching.
			offset.x = -12 - Radio.LETTERS.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		if place == "SIMFEROPOL":
			_paper.draw_line(pos, pos + Vector2(43, 30), INK, 2)
			_paper.draw_rect(Rect2(pos + Vector2(35, 18), Vector2(93, 26)), INK)
			_text(_paper, pos + Vector2(41, 37), place, 21, CREAM)
			continue
		if place == "ODESA":
			offset = Vector2(-22, -22)
		_text(_paper, pos + offset, place, 21, INK)
	_text(_paper, Vector2(525, 573), "B L A C K   S E A", 21, Color("#8ab3c6"))
	_paper.draw_rect(Rect2(56, 54, 48, 14), Color("#358ee0"))
	_paper.draw_rect(Rect2(56, 68, 48, 14), Radio.GOLD)
	_text(_paper, Vector2(117, 80), "UKRAINE", 43, CREAM)
	_draw_occupied(PackedVector2Array([Vector2(56, 104), Vector2(91, 104), Vector2(91, 124), Vector2(56, 124)]))
	_text(_paper, Vector2(102, 123), "OCCUPIED", 26, CREAM)
	_draw_compass(Vector2(1035, 106))
	# A punched ticket identifies the incoming mission.
	var stop: Dictionary = Campaign.STOPS[destination]
	_paper.draw_rect(Rect2(55, 482, 363, 116), INK)
	_paper.draw_rect(Rect2(51, 477, 363, 115), CREAM)
	_paper.draw_rect(Rect2(51, 477, 76, 115), RED)
	for y in range(483, 589, 9):
		_paper.draw_rect(Rect2(126, y, 3, 5), INK)
	for y in [477, 592]:
		_paper.draw_circle(Vector2(127, y), 8, SEA)
	_text(_paper, Vector2(66, 512), "STOP", 23, CREAM)
	_text(_paper, Vector2(64, 566), "%02d" % (destination + 1), 60, CREAM)
	_text(_paper, Vector2(146, 524), stop.title, 36, INK)
	_paper.draw_line(Vector2(146, 537), Vector2(394, 537), Color("#a57759"), 2)
	_text(_paper, Vector2(146, 570), "%s   >   %s" % [Campaign.STOPS[destination - 1].city, stop.city], 28, INK)
	_text(_paper, Vector2(970, 596), InputControls.current.prompt("ENTER   SKIP", "SOUTH   SKIP"), 25, CREAM)


func _draw_compass(center: Vector2) -> void:
	_paper.draw_arc(center, 37, 0, TAU, 48, Color("#799ca8"), 2)
	for i in 8:
		var axis := Vector2.from_angle(i * TAU / 8)
		var side := axis.orthogonal() * 6
		var tip := center + axis * (43 if i % 2 == 0 else 24)
		_paper.draw_colored_polygon(PackedVector2Array([center-side, tip, center]), RED if i == 6 else CREAM)
		_paper.draw_colored_polygon(PackedVector2Array([center+side, tip, center]), Color("#719aab"))
	_paper.draw_circle(center, 6, INK)
	_text(_paper, center + Vector2(-6, -46), "N", 23, CREAM)


func _draw() -> void:
	if time >= CARD:
		draw_rect(Rect2(0, 0, 1152, 648), Radio.INK)
		draw_string(Radio.DISPLAY, Vector2(0, 336), Campaign.STOPS[destination].arrival,
			HORIZONTAL_ALIGNMENT_CENTER, 1152, 44, Radio.GOLD)
		_text(self, Vector2(970, 596), InputControls.current.prompt("ENTER   SKIP", "SOUTH   SKIP"), 25, CREAM)
		return
	var start := road.get_point_position(0)
	var end := road.get_point_position(road.point_count - 1)
	var bus := road.sample_baked(distance)
	var route := PackedVector2Array([start])
	for i in range(2, int(distance), 2):
		route.append(road.sample_baked(i))
	if distance > 1:
		route.append(bus)
		draw_polyline(route, Color("#852b2a"), 8)
		draw_polyline(route, RED, 5)
		for i in range(10, int(distance), 14):
			draw_circle(road.sample_baked(i), 1.6, CREAM)
	for i in 2:
		var p := start if i == 0 else end
		var label: String = Campaign.STOPS[destination - 1 + i].city
		var pos := p + (Vector2(-47, 17) if i == 0 else Vector2(22, 4))
		var width := Radio.LETTERS.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 24
		draw_rect(Rect2(pos, Vector2(width, 41)), INK)
		_text(self, pos + Vector2(12, 32), label, 34, CREAM)
		draw_circle(p, 11, INK)
		draw_circle(p, 8, Color("#fff6cd"))
		draw_circle(p, 5, RED)
	if time < ARRIVAL:
		var size := Vector2(78, 42)
		var pos := bus - Vector2(39, 51 + roundf(1.4 * sin(time * 21)))
		draw_rect(Rect2(bus - Vector2(26, 8), Vector2(52, 5)), Color("#442c2780"))
		draw_texture_rect_region(Village.ART, Rect2(pos, size), Village.BUS)
	else:
		var t := clampf((time - ARRIVAL) / (CARD - ARRIVAL), 0, 1)
		draw_arc(end, 12 + t * 30, 0, TAU, 44, Color(RED, 1.0 - t), 4)
	var fade := maxf(1.0 - smoothstep(0, 0.32, time), smoothstep(CARD - 0.28, CARD, time))
	draw_rect(Rect2(0, 0, 1152, 648), Color(Radio.INK, fade))
