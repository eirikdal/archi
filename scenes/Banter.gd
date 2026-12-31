extends Control
## One overhead voice at a time. A radio badge replaces the pointer when offscreen.
const Radio := preload("res://scenes/ForestRadio.gd")
const Crossing := preload("res://scenes/ForestCrossing.gd")
const BOOTS := ["RYS", "SILENT AS EVER.", "SOVA", "LEFT BOOT SQUEAKS."]
const BEAR := ["SOVA", "BEAR ACCOUNTED FOR.", "RYS", "GOOD HUG. STRONG GRIP."]
const ROOFS := ["RYS", "I FOUND A SHORTCUT.", "SOVA", "THAT'S A CHIMNEY."]
const BUS := ["RYS", "DIBS ON THE INSIDE."]
const DAWN := ["RYS", "FIXED THE SQUEAK.", "SOVA", "I MISS IT."]
const LIGHTS := ["RYS", "LIT THE STEPS.", "SOVA", "TRY USING THEM."]
const FONT_SIZE := 24
const SOVA := Color("#74baff")
const RYS := Color("#ffdf54")
const OPEN := 1.35
const GAP := 0.20
const REPLY := 1.55
const HEIGHT := 36
const BADGE_WIDTH := 46
const TEXT_X := BADGE_WIDTH + 13
var speaker := ""
var words := ""
var on_radio := false
var _tip := 0.0
var _width := 0.0
var lines: Array = []
var remaining := 0.0
var _furthest := 0.0
# Reloading a mission for Retry keeps its heard beats. A fresh Start clears them.
static var _heard: Array[int] = []


func _init(retry: bool) -> void:
	if not retry:
		_heard.clear()
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	hide()


func advance(delta: float, route: Crossing, west: bool, departing: bool, busy: bool) -> void:
	var progress := route.player.position.x * (-1 if west else 1)
	_furthest = maxf(_furthest, progress)
	if visible:
		var before_reply := remaining > REPLY
		remaining -= delta
		var answering := before_reply and remaining <= REPLY
		if remaining <= 0 or busy or _danger(route, answering):
			hide()
		else:
			_follow(route)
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
	elif progress >= 6260 and progress < 6420:
		# Start once the stop is clear of the overhead text, before the last patrol.
		_offer(2, BEAR if route.help_stop.helped else ROOFS, route)


func _offer(beat: int, words: Array, route: Crossing) -> void:
	if beat in _heard or _danger(route):
		return
	_heard.append(beat)
	lines = words
	remaining = OPEN + GAP + REPLY if lines.size() == 4 else OPEN
	show()
	_follow(route)


func _follow(route: Crossing) -> void:
	# Keep the exchange running through a silent beat. Never queue a late reply.
	var pair := lines.size() == 4
	if pair and remaining > REPLY and remaining <= REPLY + GAP:
		speaker = ""
		words = ""
		queue_redraw()
		return
	var index := 2 if pair and remaining <= REPLY else 0
	speaker = lines[index]
	words = lines[index + 1]
	var hero := route.player
	var anchor := hero.get_global_transform_with_canvas()
	# Stay above the burst recovery bar, including when crouched.
	var head := Vector2(0, -47)
	if (hero.crouching or hero._is_sliding) and hero._weapon.burst_pause_remaining() <= 0:
		head.y += 8
	on_radio = speaker != hero.hero_id.to_upper()
	if on_radio and hero._swap_time > 0 and hero._swap_duration == hero.SWAP_DURATION:
		head += hero.swap_offset()
		on_radio = false
	elif on_radio and route.help_stop and route.help_stop._partner.is_visible_in_tree():
		anchor = route.help_stop.get_global_transform_with_canvas()
		head = route.help_stop._partner.position + Vector2(0, -25)
		on_radio = false
	var point := anchor * head
	_width = TEXT_X + 11 + ceilf(Radio.LETTERS.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x)
	var screen := get_viewport_rect().size
	# Give way if the speaker jumps into the space reserved for objectives.
	if point.y < 74 + HEIGHT + 10:
		hide()
		return
	var y := minf(point.y - HEIGHT - 10, screen.y - HEIGHT - 12)
	# Leave the upper-left status panel and the top-right objective unobstructed.
	var x := safe_left(point.x, y, _width, screen.x)
	position = Vector2(x, y).round()
	_tip = clampf(roundf(point.x - position.x), 9, _width - 9)
	queue_redraw()


static func safe_left(center: float, y: float, width: float, screen_width: float) -> float:
	return clampf(center - width * 0.5, 330 if y < 240 else 12, screen_width - width - 12)


func _danger(route: Crossing, answering := false) -> bool:
	for actor in route.get_children():
		if not (actor is Crossing.ScoutScript or actor is Crossing.DroneScript or actor is Crossing.ShotScript):
			continue
		var dx: float = actor.position.x - route.player.position.x
		# Skip a reply that would flash for less than a second at our current pace.
		if answering and actor is Crossing.ScoutScript \
				and absf(dx - route.player.velocity.x) < Crossing.ScoutScript.WAKE_DISTANCE:
			return true
		if absf(dx) > Crossing.ScoutScript.WAKE_DISTANCE:
			continue
		if actor is Crossing.ScoutScript and not actor.collision_layer:
			continue
		if actor is Crossing.ShotScript and actor.reflected:
			continue
		return true
	return false


func _draw() -> void:
	if speaker.is_empty():
		return
	var accent := SOVA if speaker == "SOVA" else RYS
	draw_rect(Rect2(0, 0, _width, HEIGHT), Color("#0b122af5"))
	var face := Rect2(5, 3, 30, 30)
	draw_rect(face.grow(2), accent)
	draw_texture_rect_region(Radio.PARTNERS, face, Radio.hero_region(speaker))
	if on_radio:
		for bar in 3:
			draw_rect(Rect2(40 + 4 * bar, 20 - bar * 4, 3, 5 + bar * 4), accent)
	else:
		for step in 3:
			var half := 7 - 2 * step
			draw_rect(Rect2(_tip - half, HEIGHT + 3 * step, half * 2, 3), accent)
	draw_string(Radio.LETTERS, Vector2(TEXT_X, 26), words, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, accent)
