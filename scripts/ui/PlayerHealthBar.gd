extends Control

@export var player_path: NodePath
@onready var _bar: ProgressBar = $Bar
@onready var _hero_name: Label = $Name
@onready var _hp: Label = $HP
var _health: Health
var _hero := "Sova"

func _ready() -> void:
	# Apply the intended offsets after instantiation. Godot 4.8's packed
	# Web scene resets the saved Control positions to the origin.
	position = Vector2(24, 24)
	size = Vector2(232, 44)
	_bar.position = Vector2(48, 23)
	_bar.size = Vector2(160, 10)
	_hero_name.position = Vector2(48, -1)
	_hero_name.size.x = 100
	_hp.position = Vector2(156, -1)
	_hp.size.x = 52
	if player_path != NodePath():
		var player := get_node(player_path)
		_health = player.get_node_or_null("Health")
		if player is PlayerBase:
			player.hero_changed.connect(_on_hero_changed)
			_on_hero_changed(player.hero_id)
	if _health:
		_bar.min_value = 0
		_on_health_changed(_health.current, _health.max_health)
		_health.health_changed.connect(_on_health_changed)

func _on_health_changed(current: int, maxv: int) -> void:
	_bar.max_value = maxv
	_bar.value = current
	_hp.text = str(current)

func _on_hero_changed(hero: String) -> void:
	_hero = hero
	_hero_name.text = "R Y S" if hero == "Rys" else "S O V A"
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-6, -4, 226, 46), Color("#0b122ad9"))
	draw_rect(Rect2(-6, 40, 226, 2), Color("#5e7899"))
	# Gold owl insignia at a two-pixel pitch.
	var badge := [
		"#.............#",
		"###.........###",
		".#############.",
		".#...#####...#.",
		".#.o..###..o.#.",
		".#....###....#.",
		"..####.v.####..",
		"...###.v.###...",
		".....#####.....",
		".......#.......",
	]
	if _hero == "Rys":
		badge = [
			"#............#",
			".##........##.",
			".###......###.",
			".############.",
			"##o###..###o##",
			".############.",
			"###..vv..###..",
			"..#######..###",
			"...######.....",
			".....##.......",
		]
	for y in badge.size():
		for x in badge[y].length():
			var mark: String = badge[y][x]
			if mark != ".":
				var color := Color("#72e1de") if mark == "o" else (Color("#ffc09a") if _hero == "Rys" else Color("#ffd27b"))
				draw_rect(Rect2(2 + x * 2, 8 + y * 2, 2, 2), color)
