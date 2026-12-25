extends RefCounted
## One local loadout shared by the menu, retries and bridge rematches.
const PATH := "user://garage.cfg"
const CHOICES := {"Sova": ["standard", "wide", "tuned"], "Rys": ["standard", "brakes"]}
const NAMES := {"wide": "Wide Wing", "tuned": "Tuned Mirror", "brakes": "Braking Claws"}

static var _loaded := false
static var _persistent := true
static var _found: Array[String] = []
static var _kit := {"Sova": "standard", "Rys": "standard"}
static var last_cleared := -1


static func load_profile() -> void:
	if _loaded:
		return
	_loaded = true
	_persistent = OS.is_userfs_persistent()
	var saved := ConfigFile.new()
	if not FileAccess.file_exists(PATH):
		_save()
		return
	if saved.load(PATH) != OK:
		_persistent = false
		return
	for id: String in NAMES:
		if saved.get_value("found", id, false) == true:
			_found.append(id)
	# Wide Wing was awarded exclusively for the original rescue.
	last_cleared = saved.get_value("journey", "last_cleared", 0 if unlocked("wide") else -1)
	for hero: String in CHOICES:
		var choice: Variant = saved.get_value("equipped", hero, "standard")
		if choice is String and choice in CHOICES[hero] and unlocked(choice):
			_kit[hero] = choice


static func unlocked(id: String) -> bool:
	return id == "standard" or id in _found


static func equipped(hero: String) -> String:
	return _kit.get(hero, "standard")


static func equip(hero: String, id: String) -> void:
	if id in CHOICES.get(hero, []) and unlocked(id) and equipped(hero) != id:
		_kit[hero] = id
		_save()


static func unlock(id: String) -> bool:
	if id not in NAMES or unlocked(id):
		return false
	_found.append(id)
	_save()
	return true


static func persistent() -> bool:
	return _persistent


static func complete_stop(index: int) -> void:
	if index > last_cleared:
		last_cleared = index
		_save()


static func _save() -> void:
	if not _persistent:
		return
	var saved := ConfigFile.new()
	saved.set_value("journey", "last_cleared", last_cleared)
	for id in _found:
		saved.set_value("found", id, true)
	for hero: String in _kit:
		saved.set_value("equipped", hero, _kit[hero])
	_persistent = saved.save(PATH) == OK
