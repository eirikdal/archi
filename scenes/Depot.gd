extends RefCounted
## Coordinates in the 384 × 168 story viewport. Keep the near knee planted.
const SHOP := preload("res://art/night/depot_pit.png")
const CAST := preload("res://art/night/depot_cast.png")
const ROAD := preload("res://art/night/depot_road.png")
const FIELDS := preload("res://art/night/depot_fields.png")
const Radio := preload("res://scenes/ForestRadio.gd")
const POSES := [Rect2(0,0,82,85), Rect2(90,0,82,85), Rect2(180,0,100,85),
	Rect2(290,0,100,85), Rect2(0,90,100,85)]
const GRIPS := [Vector2.ZERO, Vector2.ZERO, Vector2(134,128), Vector2(141,123), Vector2(147,114)]
const OPEN := Rect2(110,90,65,56)
const CLOSED := Rect2(180,90,56,56)
const CONTACT := Vector2(147,114)

# The web export has no system font to supply the two missing Owl Radio arrows.
static func direction(right: bool, web := OS.has_feature("web")) -> String:
	if web:
		return "RIGHT" if right else "LEFT"
	return "→" if right else "←"

static func shadow(c: CanvasItem, at: Vector2, width: int, depth: int) -> void:
	c.draw_set_transform(at,0,Vector2(width,depth))
	c.draw_circle(Vector2.ZERO,1,Color("#090c20b0"))
	c.draw_set_transform(Vector2.ZERO)

static func coach(c: CanvasItem, at: Vector2, id: int, width := 230) -> void:
	var body := Rect2(0,0,230,89) if id in [1,3] else Rect2(232,0,230,88)
	var tint: Color = [Color.WHITE, Color("#ffa688"), Color("#93ffdb"), Color.WHITE][id]
	c.draw_texture_rect_region(ROAD,Rect2(at, (body.size * width / 230.0).round()),body,tint)

static func wrench(c: CanvasItem, center: Vector2, number: int, bright: bool, large := false) -> void:
	var region := Rect2(290,120,90,25) if large else Rect2(290,90,66,18)
	var tint := Color(1.35,1.35,1.3) if bright else Color.WHITE
	c.draw_texture_rect_region(CAST,Rect2(center-(region.size/2).floor(),region.size),region,tint)
	c.draw_string(Radio.DISPLAY,center+Vector2(-9,4 if large else 3),str(number),
		HORIZONTAL_ALIGNMENT_CENTER,18,11 if large else 9,Color("#11162b"))

static func pit(c: Node2D) -> void:
	c.draw_texture(SHOP,Vector2.ZERO)
	c.draw_texture_rect_region(ROAD,Rect2(144,50,29,22),Rect2(95,90,37,28))
	c.draw_string(Radio.DISPLAY,Vector2(148,65),"13",HORIZONTAL_ALIGNMENT_CENTER,21,13,Color("#121626"))
	var t: float = c.time
	var wrong: bool = c.action == "shine"
	var passing: bool = wrong or c.action == "accept"
	var peek: bool = c.action in ["peek","meet"] or (c.action == "accept" and t >= 1.45)
	# Cuffs behind the chassis, toes on the far lip.
	shadow(c,Vector2(207,99),26,3)
	for i in 2:
		var kick := 3 if (peek or (wrong and t > 1.05 and t < 1.38)) and i == 0 else 0
		c.draw_texture_rect_region(CAST,Rect2(187+i*21,74-kick,18,26),Rect2(240+i*19,90,18,26))
	c.draw_texture_rect_region(SHOP,Rect2(182,68,50,12),Rect2(182,68,50,12))
	shadow(c,Vector2(83,132),46,5)
	shadow(c,Vector2(90,132),37,2)
	var pose := 1 if peek or (c.voice == "RYS" and t > 0.24 and t < 1.16) else 0
	var hand := Vector2(193,125)
	var closed := false
	var center := Vector2.ZERO
	var polished := false
	if passing:
		# In the return beat Taras carries the same tool back to the same point.
		var returning := wrong and t >= 1.32
		var reach := 2.60-t if returning else t
		if reach >= 0.18 and reach < 0.94:
			var progress := minf(reach-0.18,0.94-reach)
			pose = 2 if progress < 0.09 else (3 if progress < 0.18 else 4)
		else:
			pose = 1 if t > 1 else 0
		closed = reach >= 0.62
		var drop := smoothstep(0.72,1.17,reach)
		hand = Vector2(193 + roundi(12*drop),125 - roundi(11*smoothstep(0.28,0.57,reach)) + roundi(69*drop))
		if reach >= 0.18:
			var grip: Vector2 = CONTACT + hand - Vector2(193,114) if closed else GRIPS[pose]
			center = grip+Vector2(24,0)
			polished = returning
	elif peek:
		hand.y += 60
	var palm := CLOSED if closed else OPEN
	var origin := hand - (Vector2(12,11) if closed else Vector2(15,11))
	if closed:
		wrench(c,center,10 if wrong else 13,polished)
	c.draw_texture_rect_region(CAST,Rect2(origin,palm.size),palm)
	if origin.y + palm.size.y < 168:
		c.draw_texture_rect_region(CAST,Rect2(origin+Vector2(6,52),Vector2(palm.size.x,14)),
			Rect2(palm.position+Vector2(0,40),Vector2(palm.size.x,14)))
	if not closed and center != Vector2.ZERO:
		wrench(c,center,10 if wrong else 13,polished)
	var frame: Rect2 = POSES[pose]
	c.draw_texture_rect_region(CAST,Rect2(Vector2(45 if pose < 2 else 55,48),frame.size),frame)

static func board(c: CanvasItem) -> void:
	# Mount the enamel strip below the windows. Keep the riveted ends.
	for row in 2:
		var y := -8 + row * 8
		var source_y := 104 + row * 12
		c.draw_texture_rect_region(ROAD,Rect2(-43,y,21,8),Rect2(140,source_y,21,8))
		for column in 2:
			c.draw_texture_rect_region(ROAD,Rect2(-22+22*column,y,22,8),Rect2(162,source_y,22,8))
		c.draw_texture_rect_region(ROAD,Rect2(22,y,21,8),Rect2(185,source_y,21,8))
