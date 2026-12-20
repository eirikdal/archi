# res://scripts/effects/DebrisPiece.gd
extends RigidBody2D
class_name DebrisPiece

@export var lifetime: float = 2.2
@export var sprite_frames: SpriteFrames       # optional flipbook, else single texture
@export var texture: Texture2D                # e.g. res://art/placeholder/debris.png
@export var spin_min: float = -12.0
@export var spin_max: float = 12.0

@onready var spr: AnimatedSprite2D = $AnimatedSprite2D
@onready var col: CollisionShape2D = $CollisionShape2D
@onready var smoke: CPUParticles2D = $TrailSmoke

func _ready() -> void:
	freeze = false
	contact_monitor = true
	max_contacts_reported = 2
	angular_velocity = randf_range(spin_min, spin_max)

	if sprite_frames and _first_populated_animation(sprite_frames) != &"":
		spr.sprite_frames = sprite_frames
		spr.play(_first_populated_animation(sprite_frames))
	elif texture:
		spr.sprite_frames = SpriteFrames.new()
		var frames := spr.sprite_frames
		var anim := "single"
		frames.add_animation(anim)
		frames.add_frame(anim, texture)
		spr.play(anim)
	else:
		var animation := _first_populated_animation(spr.sprite_frames)
		if animation != &"":
			spr.play(animation)

	smoke.emitting = true
	var lifetime_timer := Timer.new()
	lifetime_timer.one_shot = true
	lifetime_timer.ignore_time_scale = true
	add_child(lifetime_timer)
	lifetime_timer.timeout.connect(queue_free)
	lifetime_timer.start(lifetime)

func _first_populated_animation(frames: SpriteFrames) -> StringName:
	if frames:
		for animation in frames.get_animation_names():
			if frames.get_frame_count(animation) > 0:
				return animation
	return &""

func randf_range(a: float, b: float) -> float:
	return lerp(a, b, randf())
