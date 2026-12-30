extends Node2D
## Right-facing, unarmed cels. Each row has eight 64x56 cells with boots at (32,50).
signal contact(index: int)
enum Move { ASSIST, CROSS, ELBOW, KICK }
enum Cel { READY, REACH, TAG, LOAD, BOOST, PRESS, RELEASE, PERCH,
	LEAP, COCK, ELBOW, SLAM, KNEEL, PULL, WHIP, RUN,
	TUCK, KICK, BOOTS, SKID, JAB, GUARD, SALUTE, EXIT }
const SHEET := preload("res://art/night/tag_team.png")
const RADIUS := 124.0
const HALF_WIDTH := 21.0
const LAUNCH := 0.46
const CONTACT := 0.84
const DRIVE := 0.15
const END := PlayerBase.FINISH_DURATION

var lane := PackedVector2Array()
var _marks: Dictionary[Vector2, float] = {}
var _next := 0
var move: Move
var _player: PlayerBase
var _lead_rys: bool
var _age := 0.0
var _target: Vector2
var _face: float
var _base: Vector2
var _takeoff: Vector2
var _show_lead := false

func start(player: PlayerBase, impact: Vector2, action: Move) -> void:
	_player = player
	_lead_rys = player.hero_id == "Rys"
	move = action
	z_index = 6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_target = impact
	_face = signf(impact.x - player.global_position.x)
	if _face == 0:
		_face = player.gfx.scale.x
	player.begin_team_pose(self)
	_update_lead()

func _update_lead() -> void:
	_base = _player.global_position
	if _age <= LAUNCH:
		_takeoff = _base
	var hold := 0.31 if move == Move.ASSIST else (0.41 if move == Move.CROSS else 1.12)
	_show_lead = _age < hold and _player.pose_for_team(self)

func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.end_team_pose(self)

func _physics_process(delta: float) -> void:
	var previous := _age
	_age += delta
	if not is_instance_valid(_player) or not _player._combat_enabled:
		queue_free()
		return
	if move == Move.ELBOW and previous < CONTACT and _age >= CONTACT:
		contact.emit(-1)
	elif move == Move.KICK and _age >= CONTACT:
		# Resolve each pinned target as the boots reach it, in distance order.
		var reach := _target.distance_to(_boots())
		while _next < lane.size() and _target.distance_to(lane[_next]) <= reach + 0.01:
			contact.emit(_next)
			_next += 1
	_update_lead()
	if not _show_lead:
		_player.end_team_pose(self)
	var end := 0.56 if move == Move.ASSIST else (0.75 if move == Move.CROSS else END)
	if _age >= end or (move < Move.ELBOW and (_player.hero_id == "Rys") != _lead_rys):
		queue_free()
	queue_redraw()

func _cel(rys: bool, frame: Cel, feet: Vector2, facing: float) -> void:
	var cell := Vector2(frame % 8, floori(frame / 8.0) + (3 if rys else 0))
	var size := Vector2(64, 56)
	draw_set_transform(to_local(feet).round(), 0, Vector2(facing, 1))
	draw_texture_rect_region(SHEET, Rect2(Vector2(-32, -50), size), Rect2(cell * size, size))
	draw_set_transform(Vector2.ZERO)

func _lead(frame: Cel) -> void:
	if _show_lead:
		_cel(_lead_rys, frame, _base, _face)

func _partner(frame: Cel, x: float, y := 0.0, turn := false) -> void:
	_cel(not _lead_rys, frame, _base + Vector2(x * _face, y), -_face if turn else _face)

func _draw() -> void:
	if move < Move.ELBOW:
		_quick_tag()
		return
	if _age < 0.12:
		_lead(Cel.REACH)
		_partner(Cel.REACH, 38, 0, true)
	elif _age < 0.27:
		_lead(Cel.TAG)
		_partner(Cel.TAG, 34, 0, true)
	elif move == Move.ELBOW:
		_elbow()
	else:
		_dropkick()
	for point in _marks:
		if _age - _marks[point] < 0.14:
			_mark(point)

func mark_hit(point: Vector2) -> void:
	if _marks.is_empty():
		_player.team_impact()
	_marks[point] = _age

func _boots() -> Vector2:
	if lane.is_empty():
		return _target
	return _target.lerp(lane[-1], clampf((_age - CONTACT) / DRIVE, 0, 1))

func _quick_tag() -> void:
	if _age < 0.13:
		_lead(Cel.TAG)
		_partner(Cel.TAG, 34, 0, true)
	elif move == Move.ASSIST:
		_lead(Cel.GUARD)
		if _age < 0.32:
			_partner(Cel.JAB if _lead_rys else Cel.WHIP, 30)
		else:
			_partner(Cel.EXIT, 30 - 20 * smoothstep(0.32, 0.56, _age), 0, true)
	else:
		_lead(Cel.LOAD if _age < 0.34 else Cel.READY)
		var arc := smoothstep(0.13, 0.59, _age)
		var pose := Cel.LEAP if arc < 0.45 else (Cel.TUCK if arc < 0.85 else Cel.KNEEL)
		_partner(pose if _age < 0.61 else Cel.GUARD, 34 - 69 * arc, -36 * sin(PI * arc), arc < 0.55)

func _elbow() -> void:
	if _age < 0.37:
		_lead(Cel.LOAD)
		_partner(Cel.PERCH, 18, -11)
		return
	if _age < LAUNCH:
		_lead(Cel.BOOST)
		_partner(Cel.PERCH, 16, -22)
		return
	_lead(Cel.PRESS if _age < 0.65 else (Cel.RELEASE if _age < CONTACT else Cel.SALUTE))
	var start := _takeoff + Vector2(_face * 9, -39)
	var top := Vector2(lerpf(start.x, _target.x, 0.73), minf(start.y - 24, _target.y - 55))
	var land := _target + Vector2(-12 * _face, 5)
	if _age < 0.63:
		_cel(false, Cel.LEAP, start.lerp(top, smoothstep(LAUNCH, 0.63, _age)), _face)
	elif _age < 0.71:
		_cel(false, Cel.COCK, top, _face)
	elif _age < CONTACT:
		var t := inverse_lerp(0.71, CONTACT, _age)
		_cel(false, Cel.ELBOW, top.lerp(land, t * t), _face)
	else:
		_recover(Cel.SLAM, land)

func _dropkick() -> void:
	if _age < 0.38:
		_lead(Cel.PULL)
		_partner(Cel.REACH, 26, -3, true)
		return
	if _age < LAUNCH:
		_lead(Cel.WHIP)
		_partner(Cel.RUN, 30)
		return
	_lead(Cel.RELEASE if _age < 0.66 else (Cel.GUARD if _age < CONTACT else Cel.SALUTE))
	var start := _takeoff + Vector2(_face * 31, 0)
	var land := _target + Vector2(-19 * _face, 13)
	var coil := start.lerp(land, 0.36) + Vector2(0, -21)
	if _age < 0.61:
		_cel(true, Cel.TUCK, start.lerp(coil, smoothstep(LAUNCH, 0.61, _age)), _face)
	elif _age < 0.70:
		_cel(true, Cel.TUCK, coil, _face)
	elif _age < CONTACT:
		_cel(true, Cel.KICK, coil.lerp(land, inverse_lerp(0.70, CONTACT, _age)), _face)
	else:
		_recover(Cel.BOOTS, land)

func _recover(frame: Cel, land: Vector2) -> void:
	var finish := _boots()
	var rest := finish + Vector2(-21 * _face, 14)
	if _age < 1.00:
		land += finish - _target
		_cel(not _lead_rys, frame, land, _face)
	elif _age < 1.18:
		_cel(not _lead_rys, Cel.SKID if move == Move.KICK else Cel.KNEEL, rest, _face)
	else:
		var t := smoothstep(1.21, END, _age)
		var retreat := rest.lerp(_base, t) + Vector2(0, -20 * sin(PI * t))
		var frame_back := Cel.READY if t == 0 else (Cel.EXIT if t < 0.32 else Cel.RUN)
		_cel(not _lead_rys, frame_back, retreat, signf(_base.x - rest.x) if _base.x != rest.x else -_face)

func _mark(point: Vector2) -> void:
	var offset := 6 if _age - _marks[point] < 0.07 else 9
	for side in [-1, 1]:
		var corner := to_local(point).round() + Vector2(offset * side, -offset)
		draw_rect(Rect2(corner, Vector2(3, 3)), Color("#fff1b2"))
		draw_rect(Rect2(corner + Vector2(2 * side, -2), Vector2(2, 2)), Color("#ff9053"))
