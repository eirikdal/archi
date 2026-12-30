extends Node2D
## A world-space partner performance. No movement or collision changes on the player.
signal contact

const RADIUS := 124.0
const HALF_WIDTH := 21.0
const CONTACT := PlayerBase.TEAM_CONTACT
const END := 0.51
var hits := PackedVector2Array()
var _frames: SpriteFrames
var _scale: Vector2
var _ice: bool
var _gold: bool
var squad := false
var _age := 0.0
var _target: Vector2
var _face: float
var _color: Color

func start(player: PlayerBase, impact: Vector2, ice: bool, gold: bool) -> void:
	global_position = player.anim.global_position
	z_index = 6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_target = impact - global_position
	_face = signf(_target.x) if absf(_target.x) > 0.1 else player.gfx.scale.x
	_scale = player.anim.scale * Vector2(_face, 1)
	_frames = player.partner_frames()
	_ice = ice
	_gold = gold
	_color = Color("#72f7ff") if ice else Color("#ffce64")

func _physics_process(delta: float) -> void:
	var before := _age
	_age += delta
	if _gold and before < CONTACT and _age >= CONTACT:
		contact.emit()
	if _age >= END:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var wind := smoothstep(0, 0.05, _age)
	var launch := clampf((_age - 0.05) / (CONTACT - 0.05), 0, 1)
	var recover := clampf((_age - CONTACT) / (END - CONTACT), 0, 1)
	var fade := 1.0 - smoothstep(0.46, 1.0, recover)
	var back := Vector2(-_face * (16 + 11 * wind), 2)
	# Rys skims the ground on a call, then vaults over Sova's second shot on gold.
	# Sova takes a short covering hop or fires down from the top of a high arc.
	var lynx := _ice != _gold
	var aim := _target - Vector2(_face * 16, 0)
	if not lynx:
		aim = Vector2(_target.x * 0.55, minf(0, _target.y) - 66) if _gold else Vector2(_face * 16, -36)
	elif _gold:
		aim.y -= 38
	var pos := back.lerp(aim, launch)
	var height := 40.0 if lynx and _gold else (9.0 if lynx else 14.0)
	pos.y -= sin(PI * launch) * height
	var clip := &"jumping"
	var frame := 0
	var angle := 0.0
	if _age < 0.05:
		clip = &"crouching"
	elif launch < 1:
		frame = 0 if launch < 0.42 else 2
		angle = -0.22 * sin(PI * launch)
	else:
		frame = 4 if recover < 0.38 else 6
		if lynx:
			pos += Vector2(_face * 46 * recover, (38 if _gold else 0) * smoothstep(0, 0.6, recover))
			if not _gold or recover > 0.52:
				clip = &"sliding"
				frame = 2 if recover < 0.72 else 0
		else:
			pos += Vector2(-_face * 38 * recover, -aim.y * recover * recover)
			angle = 0.56 * (1 - recover) if _gold else -0.12
	var pose := _frames.get_frame_texture(clip, frame) as AtlasTexture
	if _gold and squad and recover > 0:
		var muzzle := Vector2.ZERO
		if _ice:
			# Sova fires on the third jump pose. Keep the shot on the barrel through recoil.
			var kick := smoothstep(0, 0.10, recover) * (1.0 - smoothstep(0.10, 0.36, recover))
			pos += Vector2(-_face * 3, -2) * kick
			var barrel: Vector2 = PlayerBase.SOVA_MUZZLES[12 + (frame >> 1)]
			var offset := barrel - pose.region.position + pose.margin.position - pose.get_size() * 0.5
			muzzle = pos.round() + (offset * _scale).rotated(angle * _face)
		_draw_contact(muzzle, recover)
	elif launch > 0 and recover < 0.4:
		draw_line(pos - Vector2(_face * 21, -4), pos, Color(_color, 0.65), 2)
	draw_set_transform(pos.round(), angle * _face, _scale)
	draw_texture(pose, -pose.get_size() * 0.5, Color(1.12, 1.12, 1.12, fade))

func _draw_contact(muzzle: Vector2, t: float) -> void:
	var light := Color(_color, 1.0 - smoothstep(0.18, 0.86, t))
	var core := Color(Color.WHITE, light.a)
	if _ice:
		draw_line(muzzle, _target, light, 3)
		draw_line(muzzle, _target, core, 1)
		var radius := RADIUS
		for i in 16:
			var a := i * TAU / 16
			draw_arc(_target, radius, a, a + 0.31, 6, light, 2)
			var ray := Vector2.from_angle(a)
			draw_line(_target + ray * radius, _target + ray * (radius - 7), core, 1)
	else:
		var axis := _target.normalized()
		var end := _target
		for hit in hits:
			var along := (hit - global_position).dot(axis)
			if along > end.length():
				end = axis * along
		var side := axis.orthogonal() * HALF_WIDTH
		if not hits.is_empty():
			draw_line(_target, end, Color(_color, light.a * 0.19), HALF_WIDTH * 2)
			for edge in [side, -side]:
				draw_line(_target + edge, end + edge, light, 2)
		draw_line(Vector2.ZERO, end, light, 6)
		draw_line(Vector2.ZERO, end, core, 2)
	for hit in hits:
		var point := hit - global_position
		for i in 4:
			var ray := Vector2.from_angle((i + 0.5) * PI / 2)
			draw_line(point + ray * 4, point + ray * (17 + 8 * t), light, 4)
			draw_line(point + ray * 4, point + ray * 14, core, 2)
