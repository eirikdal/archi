extends Area2D
## One optional weapon module on the trail.

const FUSION_TABLE := {
	"Spread:Freeze": "PermaFrostFan",
	# Future prototype ideas: Laser + Explosive = TridentNova,
	# Freeze + Laser = CrystallineBeam.
}

@export var power_type := "Spread"
signal collected(power: String)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 22)
	var hitbox := CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion() or not body is PlayerBase or not body._combat_enabled:
		return
	var weapon := (body as PlayerBase)._weapon
	var key := "%s:%s" % [weapon.power, power_type]
	var reverse_key := "%s:%s" % [power_type, weapon.power]
	if weapon.power != "PermaFrostFan":
		weapon.set_power(FUSION_TABLE.get(key, FUSION_TABLE.get(reverse_key, power_type)))
	(body as PlayerBase).play_pickup(weapon.power == "PermaFrostFan")
	collected.emit(power_type)
	queue_free()

func _draw() -> void:
	var color := Weapon.power_color(power_type)
	draw_rect(Rect2(-11, -11, 22, 22), Color("#101b32"))
	draw_rect(Rect2(-10, -10, 20, 20), color, false, 2)
	if power_type == "Spread":
		for angle in [-0.6, 0.0, 0.6]:
			draw_line(Vector2(-6, 0), Vector2(7, 0).rotated(angle), color, 2)
	else:
		for angle in [0.0, PI / 3.0, PI * 2.0 / 3.0]:
			var axis := Vector2(7, 0).rotated(angle)
			draw_line(-axis, axis, color, 2)
	var font := ThemeDB.fallback_font
	var text_size := font.get_string_size(power_type, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
	var origin := Vector2(-text_size.x / 2, -16)
	draw_rect(Rect2(origin + Vector2(-3, -12), Vector2(text_size.x + 6, 15)), Color("#101b32"))
	draw_string(font, origin, power_type, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
