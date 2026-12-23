extends Sprite2D
## Source rectangles in the 3 x 2 field supplies sheet, before import scaling.

const ART := preload("res://art/night/supplies.png")
const SPREAD := Rect2(29, 71, 456, 405)
const FREEZE := Rect2(541, 71, 456, 405)
const AID := Rect2(1046, 42, 464, 437)
const SHIELD := Rect2(80, 534, 350, 481)
const CRATE := Rect2(536, 550, 464, 440)
const SIGN := Rect2(1056, 542, 446, 464)

const CUTOUT := preload("res://shaders/field_supplies.gdshader")

func _init(region: Rect2, target: Rect2) -> void:
	texture = ART
	var ratio := ART.get_size() / Vector2(1536, 1024)
	region_enabled = true
	region_rect = Rect2(region.position * ratio, region.size * ratio)
	position = target.get_center()
	scale = target.size / region_rect.size
	var cutout := ShaderMaterial.new()
	cutout.shader = CUTOUT
	material = cutout
	set_collectible(region != SIGN and region != CRATE)

func set_collectible(enabled: bool) -> void:
	(material as ShaderMaterial).set_shader_parameter("collectible", enabled)
