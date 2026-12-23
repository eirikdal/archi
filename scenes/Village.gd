extends Node2D
## Night bus terminus and the last houses before the bridge.
const ART := preload("res://art/night/hamlet.png")
const FACADES := [Rect2(31, 183, 608, 307), Rect2(679, 59, 410, 431)]
const COTTAGE := Rect2(1135, 79, 525, 414)
const BUS := Rect2(32, 560, 617, 336)
const STOP := Rect2(685, 561, 508, 335)
const CAT := Rect2(1300, 551, 287, 334)
const NIGHT := Color("#b2bbd6")
var roofs: Array
var cat_approved := false:
	set(value):
		cat_approved = value
		queue_redraw()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	draw_texture_rect_region(ART, Rect2(6108, -27, 94, 62), STOP, NIGHT)
	draw_texture_rect_region(ART, Rect2(6252, -38, 134, 73), BUS, NIGHT)
	draw_texture_rect_region(ART, Rect2(6832, -71, 134, 106), COTTAGE, NIGHT)
	draw_texture_rect_region(ART, Rect2(7060, -26, 77, 61), COTTAGE, Color("#8993b4"))
	# Sagging utility cables cross the alley just below the eaves.
	var a: Vector2 = roofs[0] + Vector2(156, 15)
	var b: Vector2 = roofs[1] + Vector2(4, 16)
	for i in 2:
		draw_polyline(PackedVector2Array([a, a.lerp(b, 0.5) + Vector2(0, 10 + i * 6), b]), Color("#222444"), 1.5)
	for i in roofs.size():
		var roof: Vector2 = roofs[i]
		draw_texture_rect_region(ART, Rect2(roof, Vector2(160, 35 - roof.y)), FACADES[i], NIGHT)
		draw_rect(Rect2(roof, Vector2(160, 1)), Color("#be9569"))
		for dx in [3, 143]:
			for offset in [0, 6]:
				draw_rect(Rect2(roof + Vector2(dx + offset, 0), Vector2(5, 3)), Color("#80b9ae"))
	var perch: Vector2 = roofs[1] + Vector2(84, 0)
	draw_texture_rect_region(ART, Rect2(perch - Vector2(9, 21), Vector2(18, 21)), CAT)
	if cat_approved:
		for y in 5:
			var width: int = [3, 7, 5, 3, 1][y]
			draw_rect(Rect2(perch + Vector2(-width * 0.5, y - 32), Vector2(width, 1)), Color("#ff826c"))
		draw_rect(Rect2(perch + Vector2(-3, -33), Vector2(2, 2)), Color("#ff826c"))
		draw_rect(Rect2(perch + Vector2(1, -33), Vector2(2, 2)), Color("#ff826c"))
