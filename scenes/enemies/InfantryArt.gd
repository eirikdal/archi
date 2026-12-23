extends RefCounted

## All source poses face left. The caller mirrors them around the torso.
const PATROL_ART := preload("res://art/night/field_army.png")
const ART_SCALE := 0.098
const WALK_FRAMES: Array[Rect2] = [
	Rect2(35, 624, 360, 360), Rect2(435, 624, 270, 360),
	Rect2(800, 624, 340, 360), Rect2(1183, 624, 283, 360),
]
# The crops have unequal widths, so each pose has its own torso and boot anchor.
const WALK_ANCHORS: Array[Vector2] = [
	Vector2(223, 979), Vector2(604, 979),
	Vector2(978, 979), Vector2(1358, 979),
]
const WALK_MUZZLES: Array[Vector2] = [
	Vector2(41, 754), Vector2(440, 754), Vector2(806, 755), Vector2(1189, 754),
]

const SHEET := preload("res://art/night/infantry.png")
const COLUMNS := [0, 315, 628, 944, 1254]
const ROWS := [0, 316, 635, 984, 1254]
const ROLES := ["assault", "operator", "heavy"]
const SCALES := [0.12, 0.12, 0.126]
const BOOTS := [303, 624, 958]
const CENTERS := [
	[159, 465, 781, 1094],
	[163, 475, 789, 1102],
	[176, 493, 810, 1123],
]
const HEAVY_MUZZLES: Array[Vector2] = [
	Vector2(11, 767), Vector2(329, 767), Vector2(648, 767), Vector2(966, 767),
]

static func region(row: int, pose: int) -> Rect2:
	return Rect2(COLUMNS[pose], ROWS[row], COLUMNS[pose + 1] - COLUMNS[pose], ROWS[row + 1] - ROWS[row])

static func draw_soldier(canvas: Node2D, role: String, pose: int, tint: Color, lunge: float) -> void:
	var row := ROLES.find(role)
	var crop: Rect2
	var anchor: Vector2
	var scale: float
	var texture: Texture2D
	if row < 0:
		texture = PATROL_ART
		crop = WALK_FRAMES[pose]
		anchor = WALK_ANCHORS[pose]
		scale = ART_SCALE
	else:
		texture = SHEET
		crop = region(row, pose)
		anchor = Vector2(CENTERS[row][pose], BOOTS[row])
		scale = SCALES[row]
	var dest := Rect2((crop.position - anchor) * scale + Vector2(lunge, 0), crop.size * scale)
	canvas.draw_texture_rect_region(texture, dest, crop, tint)

static func muzzle_position(role: String, pose: int, lunge: float) -> Vector2:
	var muzzle: Vector2
	if role == "heavy":
		muzzle = (HEAVY_MUZZLES[pose] - Vector2(CENTERS[2][pose], BOOTS[2])) * SCALES[2]
	else:
		muzzle = (WALK_MUZZLES[pose] - WALK_ANCHORS[pose]) * ART_SCALE
	return (muzzle + Vector2(lunge, 0)).round()

static func draw_drone(canvas: Node2D, tint: Color, age: float) -> void:
	var phase := int(age * 24.0) % 4
	var crop := region(3, phase)
	var center := Vector2(crop.get_center().x, 1108)
	canvas.draw_texture_rect_region(SHEET, Rect2((crop.position - center) * 0.088, crop.size * 0.088), crop, tint)
