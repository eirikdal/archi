extends Control
## Lets players inspect and change their saved equipment after a mission.

const Gear := preload("res://scripts/Gear.gd")
const Preview := preload("res://ui/GaragePreview.gd")
const GOLD := Color("#ffd17b")
const TEAL := Color("#96dbcd")
const MUTED := Color("#b9c3d8")
const CHOICES := {
	"Sova": {
		"standard": ["Mirror Wing", "1.2 s guard · 0.25 s perfect\nCover a burst or switch on a perfect catch for a freeze.", ""],
		"wide": ["Wide Wing", "0.9 s guard · 0.25 s perfect\nCatch high and low shots. Watch the last round.", "Rescue Petro’s passengers"],
		"tuned": ["Tuned Mirror", "0.85 s guard · 0.4 s perfect\nPerfect catch? Hold C / LT to drop guard and aim.", "Return a shell perfectly"],
	},
	"Rys": {
		"standard": ["Lynx Strike", "103 px dash · Protected through the pack\nSwitch on hit and carry Sova forward.", ""],
		"brakes": ["Braking Claws", "90 px · I / Q / West again to stop and blast\nOn a dash hit, M / 1 / LB stops for Crossfire.", "Collect the workshop crate"],
	},
}

@onready var cards: HBoxContainer = %Cards
@onready var storage_label: Label = %StorageLabel
@onready var retry_button: Button = %RetryButton
@onready var radio_button: Button = %RadioButton
@onready var next_button: Button = %NextButton
@onready var menu_button: Button = %MenuButton

var _buttons: Dictionary = {}
var _previews: Dictionary = {}
var _details: Dictionary = {}


func _ready() -> void:
	Gear.load_profile()
	for hero: String in CHOICES:
		_make_card(hero)
		_show_attachment(hero, Gear.equipped(hero))

	_wire_focus()
	_refresh_equipment()


func open(destination: String = "", listen := false) -> void:
	show()
	$Salvage.queue_redraw()
	radio_button.visible = listen
	next_button.visible = not destination.is_empty()
	if next_button.visible:
		next_button.text = "Next Call   •   " + destination
	if listen and next_button.visible:
		next_button.focus_neighbor_right = next_button.get_path_to(radio_button)
		radio_button.focus_neighbor_left = radio_button.get_path_to(next_button)
		next_button.focus_neighbor_top = next_button.get_path_to(_buttons.Sova.tuned)
		next_button.focus_neighbor_bottom = next_button.get_path_to(_buttons.Sova.standard)
	var extra := radio_button if listen else next_button
	if extra.visible:
		extra.focus_neighbor_right = extra.get_path_to(retry_button)
		retry_button.focus_neighbor_left = retry_button.get_path_to(extra)
		extra.focus_neighbor_top = extra.get_path_to(_buttons.Sova.tuned)
		extra.focus_neighbor_bottom = extra.get_path_to(_buttons.Sova.standard)
		_buttons.Sova.tuned.focus_neighbor_bottom = _buttons.Sova.tuned.get_path_to(extra)
		_buttons.Sova.standard.focus_neighbor_top = _buttons.Sova.standard.get_path_to(extra)
	_refresh_equipment()
	for hero: String in CHOICES:
		_show_attachment(hero, Gear.equipped(hero))


func _make_card(hero: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_child(card)
	card.owner = self
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 3)
	card.add_child(content)
	content.owner = self
	var heading := Label.new()
	heading.text = hero.to_upper()
	heading.add_theme_font_override("font", preload("res://art/fonts/OwlRadioDisplay-Regular.ttf"))
	heading.add_theme_font_size_override("font_size", 24)
	heading.add_theme_color_override("font_color", GOLD if hero == "Sova" else TEAL)
	content.add_child(heading)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	content.add_child(row)
	row.owner = self
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 4)
	row.add_child(buttons)
	buttons.owner = self
	_buttons[hero] = {}
	for id: String in CHOICES[hero]:
		var button := Button.new()
		button.name = hero + id.capitalize()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(158, 29)
		button.pressed.connect(_equip.bind(hero, id))
		button.focus_entered.connect(_show_attachment.bind(hero, id))
		button.mouse_entered.connect(_show_attachment.bind(hero, id))
		buttons.add_child(button)
		button.owner = self
		_buttons[hero][id] = button
	var preview := Preview.new()
	preview.hero = hero
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.custom_minimum_size = Vector2(162, 95)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(preview)
	_previews[hero] = preview
	var detail := Label.new()
	detail.add_theme_constant_override("line_spacing", 2)
	detail.add_theme_font_size_override("font_size", 19)
	detail.add_theme_color_override("font_color", MUTED)
	content.add_child(detail)
	_details[hero] = detail


func _wire_focus() -> void:
	for hero: String in CHOICES:
		var action := retry_button if hero == "Sova" else menu_button
		var ids: Array = CHOICES[hero].keys()
		var other := "Rys" if hero == "Sova" else "Sova"
		var other_ids: Array = CHOICES[other].keys()
		for index in ids.size():
			var button: Button = _buttons[hero][ids[index]]
			var adjacent: Button = _buttons[other][other_ids[mini(index, other_ids.size() - 1)]]
			button.focus_neighbor_left = button.get_path_to(adjacent)
			button.focus_neighbor_right = button.get_path_to(adjacent)
			button.focus_neighbor_top = button.get_path_to(action if index == 0 else _buttons[hero][ids[index - 1]])
			button.focus_neighbor_bottom = button.get_path_to(action if index == ids.size() - 1 else _buttons[hero][ids[index + 1]])
		action.focus_neighbor_top = action.get_path_to(_buttons[hero][ids.back()])
		action.focus_neighbor_bottom = action.get_path_to(_buttons[hero][ids.front()])
	retry_button.focus_neighbor_right = retry_button.get_path_to(menu_button)
	menu_button.focus_neighbor_left = menu_button.get_path_to(retry_button)

func _equip(hero: String, id: String) -> void:
	if Gear.unlocked(id):
		Gear.equip(hero, id)
		_refresh_equipment()
	_show_attachment(hero, id)


func _refresh_equipment() -> void:
	for hero: String in CHOICES:
		for id: String in CHOICES[hero]:
			var button: Button = _buttons[hero][id]
			var selected := Gear.equipped(hero) == id
			var unlocked := Gear.unlocked(id)
			var marker := "● " if selected else ("○ " if unlocked else "× ")
			button.text = marker + CHOICES[hero][id][0]
			button.add_theme_color_override("font_color", GOLD if selected else (Color.WHITE if unlocked else MUTED))
	storage_label.text = "× Locked  ·  ● Equipped" if Gear.persistent() else "× Locked  ·  ● Equipped  ·  Session only"


func _show_attachment(hero: String, id: String) -> void:
	_previews[hero].show_attachment(id)
	var choice: Array = CHOICES[hero][id]
	var access := "Equipped" if Gear.equipped(hero) == id else ("Select to equip" if Gear.unlocked(id) else "Unlock: " + str(choice[2]))
	_details[hero].text = choice[1] + "\n" + access
