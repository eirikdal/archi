extends Control
## A single caption below the playfield. Both voices stay up for the punchline.
const Radio := preload("res://scenes/ForestRadio.gd")
const Crossing := preload("res://scenes/ForestCrossing.gd")
const BOOTS := ["RYS", "QUIET LANDING, EH?", "SOVA", "LEFT BOOT SQUEAKS."]
const BEAR := ["SOVA", "BEAR ACCOUNTED FOR.", "RYS", "GOOD HUG. STRONG GRIP."]
const ROOFS := ["RYS", "NICE ROOFS.", "SOVA", "WE HAVE A ROAD."]
const BUS := ["RYS", "DIBS ON THE INSIDE."]
const DAWN := ["RYS", "FIXED THE SQUEAK.", "SOVA", "I MISS IT."]
const LIGHTS := ["RYS", "LIT THE STEPS.", "SOVA", "TRY USING THEM."]
const FONT_SIZE := 24
const ROW := 30
var lines: Array = []
var remaining := 0.0
var _furthest := 0.0
# Reloading a mission for Retry keeps its heard beats. A fresh Start clears them.
static var _heard: Array[int] = []


func _init(retry: bool) -> void:
	if not retry:
		_heard.clear()
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func advance(delta: float, route: Crossing, west: bool, departing: bool, busy: bool) -> void:
	var progress := route.player.position.x * (-1 if west else 1)
	_furthest = maxf(_furthest, progress)
	if visible:
		remaining -= delta
		if remaining <= 0 or busy or _danger(route):
			hide()
		return
	if busy or (not departing and progress < _furthest):
		return
	# Only start in the first part of a gap, leaving room before the next patrol.
	if departing:
		_offer(0, BUS, route)
	elif west:
		if progress >= 410 and progress < 565:
			_offer(1, DAWN, route)
		elif progress >= 3840 and progress < 4060 and route.help_stop.reply_finished():
			_offer(2, LIGHTS, route)
	elif progress >= 1560 and progress < 1870:
		_offer(1, BOOTS, route)
	elif progress >= 6380 and progress < 6420:
		# The village stop and its reply have scrolled off the left edge.
		_offer(2, BEAR if route.help_stop.helped else ROOFS, route)


func _offer(beat: int, words: Array, route: Crossing) -> void:
	if beat in _heard or _danger(route):
		return
	_heard.append(beat)
	lines = words
	remaining = 3.25
	show()
	queue_redraw()


func _danger(route: Crossing) -> bool:
	# On a fast drop the camera can trail the boots into the caption area.
	if route.player.get_global_transform_with_canvas().origin.y > get_viewport_rect().size.y - 104:
		return true
	for actor in route.get_children():
		if not (actor is Crossing.ScoutScript or actor is Crossing.DroneScript or actor is Crossing.ShotScript):
			continue
		if absf(actor.position.x - route.player.position.x) > Crossing.ScoutScript.WAKE_DISTANCE:
			continue
		if actor is Crossing.ScoutScript and not actor.collision_layer:
			continue
		if actor is Crossing.ShotScript and actor.reflected:
			continue
		return true
	return false


func _draw() -> void:
	var width := 0
	for i in range(1, lines.size(), 2):
		width = maxi(width, ceili(Radio.LETTERS.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x))
	var height := ROW * (lines.size() / 2) + 12
	var origin := Vector2(-(width + 108) * 0.5, -height - 18).round()
	draw_rect(Rect2(origin, Vector2(width + 108, height)), Color("#0b122aef"))
	for i in range(0, lines.size(), 2):
		var accent := Radio.TEAL if lines[i] == "RYS" else Radio.GOLD
		var row := origin + Vector2(0, 6 + ROW * (i / 2))
		draw_rect(Rect2(row + Vector2(0, 3), Vector2(4, ROW - 6)), accent)
		draw_string(Radio.LETTERS, row + Vector2(14, 23), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, accent)
		draw_string(Radio.LETTERS, row + Vector2(92, 23), lines[i + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color("#fff1cc"))
