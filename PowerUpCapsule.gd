extends Area2D
## One optional weapon module on the trail.

const Supplies := preload("res://scenes/FieldSupplies.gd")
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
	var case_art := Supplies.SPREAD if power_type == "Spread" else Supplies.FREEZE
	add_child(Supplies.new(case_art, Rect2(-10, -2, 20, 18)))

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
