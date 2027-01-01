extends Node2D

enum RoundState { ACTIVE, TANK_FALLING, PLAYER_FALLING, RESULTS, LEAVING, EPILOGUE }

const MENU_SCENE := "res://ui/MainMenu.tscn"
const Gear := preload("res://scripts/Gear.gd")
const Campaign := preload("res://scripts/Campaign.gd")
const BusTrip := preload("res://scenes/BusTrip.gd")
const DawnRescue := preload("res://scenes/DawnRescue.gd")
const DawnEpilogue := preload("res://scenes/DawnEpilogue.gd")
@export var mission_index := 0
var _new_gear: Array[String] = []
const ForestCrossing := preload("res://scenes/ForestCrossing.gd")
const ForestRadio := preload("res://scenes/ForestRadio.gd")
const Story := preload("res://scenes/StoryCutscene.gd")
const BridgeEpilogue := preload("res://scenes/BridgeEpilogue.gd")
const BRIDGE_SCORE := preload("res://art/music/IronRiver.wav")
const WIN_SCORE := preload("res://art/music/Dawn.wav")
const LOSS_SCORE := preload("res://art/music/Ashes.wav")
static var _forest_phrase := 0
static var _bridge_phrase := 0
@onready var music: AudioStreamPlayer = $Music

@onready var pause_menu = $PauseMenu
@onready var player: PlayerBase = $Player
@onready var tank: SteamTankBoss = $SteamTankBoss
@onready var player_health: Health = $Player/Health
@onready var tank_health: Health = $SteamTankBoss/Health
@onready var result: CanvasLayer = $RoundResult
@onready var title: Label = $RoundResult/Garage/%ResultTitle
@onready var detail: Label = $RoundResult/Garage/%ResultDetail
@onready var retry_button: Button = $RoundResult/Garage/%RetryButton
@onready var next_button: Button = $RoundResult/Garage/%NextButton
@onready var garage = $RoundResult/Garage
@onready var menu_button: Button = $RoundResult/Garage/%MenuButton

var _round_state: RoundState = RoundState.ACTIVE
var _result_input_ready: bool = false
var _mission_won := false
var _retry_label := "Retry Mission"
var _fall_tween: Tween
var crossing: ForestCrossing
var rescue: DawnRescue
const RoofRide := preload("res://scenes/RoofRide.gd")
var on_bus := false
var ride: RoofRide
const Convoy := preload("res://scenes/Convoy.gd")
const Poltava := preload("res://scenes/PoltavaStory.gd")
var convoy: Convoy
static var _retry_convoy := false
var duel_started := false
static var _pending_rematch_power := ""
static var _pending_rematch_hero := "Sova"
static var _retrying := false
static var _rescue_retry: Dictionary = {}
const Banter := preload("res://scenes/Banter.gd")
var _banter: Banter
var _radio: ForestRadio
var _epilogue: BridgeEpilogue
var _is_rematch := false
var _mission_label: Label
var _mission_progress: ProgressBar
var _weapon_label: Label
var _hero_panel: Panel
var _sova_hint: Label
var _rys_hint: Label
var _shield_hint: Label
var _signature_hint: Label
var _charge: ColorRect
var _was_ready := true
var _assist_hint: Label
var _missed_call := 0.0
var _team_cue: Label
var _team_count: Label
var _call_result := ""
var _result_time := 0.0
var _gain_time := 0.0
var _last_gain := 0
var _tag_hint: Label
var _teamwork_meter: ProgressBar


func _ready() -> void:
	Gear.load_profile()
	player.sova_gear = Gear.equipped("Sova")
	player.rys_gear = Gear.equipped("Rys")
	tank.shell_returned.connect(_award_gear.bind("tuned"))
	tank.shell_returned.connect(func(): player.earn_teamwork(PlayerBase.TEAMWORK_ARMOR))
	Engine.time_scale = 1.0
	player_health.died.connect(_on_player_died)
	tank_health.died.connect(_on_tank_died)
	tank.defeated.connect(_on_tank_defeated)
	retry_button.pressed.connect(_retry)
	next_button.pressed.connect(_next_call)
	garage.radio_button.pressed.connect(_listen)
	menu_button.pressed.connect(_return_to_menu)
	pause_menu.leave_requested.connect(_return_to_menu)
	InputControls.current.prompts_changed.connect(_refresh_control_hints)
	result.hide()
	tank.position.x = ForestCrossing.BRIDGE_X + 105.0
	tank.set_physics_process(false)
	tank_health.damage_enabled = false
	# The bridge lookout is visible on approach, but cannot fire or be damaged.
	tank.show()
	var camera := player.get_node("Camera2D") as Camera2D
	camera.opponent = null
	camera.global_position.x = player.global_position.x
	if mission_index == 2:
		tank.hide()
		$Panorama.hide()
		$GroundStreamer.hide()
		$GroundStreamer.set_process(false)
		$StaticBody2D.collision_layer = 0
		convoy = Convoy.new()
		crossing = convoy
		convoy.depot.connect(_inspection)
		convoy.arrived.connect(_convoy_home)
		camera.travel_lead = 50
	elif on_bus:
		ride = RoofRide.new()
		crossing = ride
		ride.arrived.connect(_leave_bus)
		$StaticBody2D.collision_layer = 0
		$GroundStreamer.hide()
		$GroundStreamer.set_process(false)
		tank.hide()
		player.position = Vector2(94, 34)
		camera.set_physics_process(false)
		camera.global_position = Vector2(0, -9)
		camera.force_update_scroll()
		$Panorama/NightRiver.road_speed = RoofRide.SPEED
	elif mission_index == 1:
		rescue = DawnRescue.new()
		rescue.rescued.connect(_on_rescued)
		crossing = rescue
		player.gfx.scale.x = -1
		camera.set("travel_lead", -32.0)
		if not _rescue_retry.is_empty():
			rescue.retry_state = _rescue_retry
			var at_extraction: bool = _rescue_retry.get("extraction", false)
			player.position.x = DawnRescue.HELICOPTER_TRIGGER_X if at_extraction else DawnRescue.CHECKPOINT_X
			camera.global_position.x = player.global_position.x
			player._weapon.set_power(_rescue_retry.power)
			_rescue_retry = {}
		tank.hide()
		$Panorama/NightRiver.dawn = true
		$GroundStreamer.hide()
		$GroundStreamer.set_process(false)
	else:
		crossing = ForestCrossing.new()
	crossing.name = "ForestCrossing"
	crossing.player = player
	add_child(crossing)
	if crossing.relay:
		crossing.relay.supplies_collected.connect(_award_gear.bind("brakes"))
	var hud := _create_mission_hud()
	_banter = Banter.new(_retrying)
	hud.add_child(_banter)
	player.crossfire.connect(_crossfire)
	player._weapon.power_changed.connect(_on_power_changed)
	_on_power_changed(player._weapon.power)
	if convoy:
		_retrying = false
		var shade := ColorRect.new()
		shade.color = Color("#0b122ac9")
		shade.position = Vector2(15, 66)
		shade.size = Vector2(282, 153)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(shade)
		hud.move_child(shade, 0)
		player_health.died.connect(shade.hide)
		convoy.arrived.connect(shade.hide)
		music.play()
		_mission_label.add_theme_constant_override("outline_size", 6)
		_mission_label.add_theme_color_override("font_outline_color", Color("#10182c"))
		if _retry_convoy:
			convoy.launch()
			_retry_convoy = false
		return
	if ride:
		return
	if OS.is_debug_build() and not OS.has_feature("web") and not _pending_rematch_power.is_empty():
		_is_rematch = true
		player.position.x = ForestCrossing.BRIDGE_X
		player._weapon.set_power(_pending_rematch_power)
		player.switch_hero(_pending_rematch_hero)
		_pending_rematch_power = ""
		_pending_rematch_hero = "Sova"
		_begin_duel()
		camera.global_position.x = camera._target_x()
	else:
		# Six eight-bar phrases at 120 BPM. Vary the opening on every retry.
		music.play(_forest_phrase * 16.0)
		_forest_phrase = (_forest_phrase + 1) % 6
		if not _retrying:
			_radio = ForestRadio.new()
			if rescue:
				_radio.dialogue = DawnRescue.INTRO
				_radio.direction = -1
			add_child(_radio)
			hud.hide()
			$PlayerHealthBar.hide()
			_radio.finished.connect(hud.show)
			_radio.finished.connect($PlayerHealthBar.show)
			_radio.begin(player, camera)
		_retrying = false


func _inspection() -> void:
	player.set_combat_enabled(false)
	Story.play(self, false, Poltava.DEPOT).finished.connect(_inspect_tools)


func _inspect_tools() -> void:
	Story.play(self, false, [Poltava.PIT]).finished.connect(convoy.lift)


func _convoy_home() -> void:
	_round_state = RoundState.EPILOGUE
	_stop_combat(true)
	$PlayerHealthBar.hide()
	Gear.complete_stop(mission_index)
	Story.play(self, false, Poltava.ROUTES).finished.connect(_express)


func _express() -> void:
	Story.play(self, false, Poltava.EXPRESS).finished.connect(_show_result.bind(true))


func _leave_bus() -> void:
	if _round_state == RoundState.ACTIVE:
		_round_state = RoundState.LEAVING
		get_tree().change_scene_to_file.call_deferred(Campaign.STOPS[mission_index].scene)


func _change_score(track: AudioStream, offset := 0.0, level_db := -14.0) -> void:
	var outgoing := music
	music = AudioStreamPlayer.new()
	music.bus = outgoing.bus
	music.stream = track
	music.volume_linear = 0.0
	add_child(music)
	music.play(offset)
	var fade := create_tween().set_parallel().set_ignore_time_scale(true)
	fade.tween_property(outgoing, "volume_linear", 0.0, 0.45)
	fade.tween_property(music, "volume_linear", db_to_linear(level_db), 0.26)
	fade.chain().tween_callback(outgoing.queue_free)


func _style_hud_label(label: Label, font_size: int) -> void:
	label.uppercase = true
	label.add_theme_font_override("font", ForestRadio.LETTERS)
	label.add_theme_font_size_override("font_size", font_size)


func _create_mission_hud() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_mission_label = Label.new()
	_mission_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mission_label.add_theme_color_override("font_color", Color("#f6dfad"))
	_mission_label.add_theme_font_override("font", ForestRadio.DISPLAY)
	_mission_label.uppercase = true
	_mission_label.add_theme_font_size_override("font_size", 23)
	layer.add_child(_mission_label)
	_mission_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_mission_label.offset_left = -420
	_mission_label.offset_right = -24
	_mission_label.offset_top = 20
	_mission_progress = ProgressBar.new()
	_mission_progress.show_percentage = false
	_mission_progress.max_value = ForestCrossing.BRIDGE_X
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#e7bd68")
	_mission_progress.add_theme_stylebox_override("fill", fill)
	var back := StyleBoxFlat.new()
	back.bg_color = Color("#253440")
	_mission_progress.add_theme_stylebox_override("background", back)
	layer.add_child(_mission_progress)
	_mission_progress.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_mission_progress.offset_left = -264
	_mission_progress.offset_right = -24
	_mission_progress.offset_top = 52
	_mission_progress.offset_bottom = 60
	_weapon_label = Label.new()
	_style_hud_label(_weapon_label, 20)
	_weapon_label.add_theme_color_override("font_shadow_color", Color("#101b32"))
	_weapon_label.add_theme_constant_override("shadow_offset_x", 1)
	_weapon_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(_weapon_label)
	_weapon_label.position = Vector2(24, 73)
	_hero_panel = Panel.new()
	var hero_back := StyleBoxFlat.new()
	hero_back.bg_color = Color("#0b122ad9")
	hero_back.border_color = Color("#5e7899")
	hero_back.border_width_bottom = 2
	_hero_panel.add_theme_stylebox_override("panel", hero_back)
	_hero_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_hero_panel)
	_hero_panel.position = Vector2(18, 96)
	_hero_panel.size = Vector2(270, 66)
	_sova_hint = Label.new()
	_sova_hint.position = Vector2(30, 3)
	_rys_hint = Label.new()
	_rys_hint.position = Vector2(30, 22)
	for row in 2:
		for feather in 3:
			var mark := Polygon2D.new()
			mark.color = Color("#ffd27b") if row == 0 else Color("#72e1de")
			if row == 0:
				mark.position = Vector2(8 + feather * 3, 8 + feather * 4)
				mark.polygon = PackedVector2Array([Vector2.ZERO, Vector2(15 - feather * 3, 0), Vector2(15 - feather * 3, 3), Vector2(4, 3)])
			else:
				mark.position = Vector2(8 + feather * 5, 37)
				mark.polygon = PackedVector2Array([Vector2.ZERO, Vector2(4, -11), Vector2(6, -12), Vector2(3, -2)])
			_hero_panel.add_child(mark)
	for hint in [_sova_hint, _rys_hint]:
		_style_hud_label(hint, 18)
		_hero_panel.add_child(hint)
	_signature_hint = Label.new()
	_signature_hint.position = Vector2(8, 42)
	_style_hud_label(_signature_hint, 18)
	_hero_panel.add_child(_signature_hint)
	_charge = ColorRect.new()
	_charge.position = Vector2(0, 63)
	_charge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_panel.add_child(_charge)
	player.hero_changed.connect(func(_hero: String):
		_update_hero_hud()
		_on_power_changed(player._weapon.power)
	)
	player.air_jump_changed.connect(_update_hero_hud)
	_update_hero_hud()
	_shield_hint = Label.new()
	_shield_hint.text = "ARMOR"
	_style_hud_label(_shield_hint, 19)
	_shield_hint.add_theme_color_override("font_color", Color("#72e1de"))
	_shield_hint.position = Vector2(24, 166)
	layer.add_child(_shield_hint)
	_shield_hint.hide()
	var teamwork := Label.new()
	teamwork.text = "TEAMWORK"
	teamwork.position = Vector2(20, 178)
	_style_hud_label(teamwork, 16)
	layer.add_child(teamwork)
	_teamwork_meter = ProgressBar.new()
	_teamwork_meter.position = Vector2(79, 6)
	_teamwork_meter.max_value = PlayerBase.TEAMWORK_MAX
	_teamwork_meter.show_percentage = false
	_teamwork_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var meter_fill := StyleBoxFlat.new()
	meter_fill.bg_color = Color("#72e1de")
	_teamwork_meter.add_theme_stylebox_override("fill", meter_fill)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#243241")
	_teamwork_meter.add_theme_stylebox_override("background", track)
	teamwork.add_child(_teamwork_meter)
	_teamwork_meter.size = Vector2(120, 9)
	_team_count = Label.new()
	_team_count.position = Vector2(205, -2)
	_style_hud_label(_team_count, 19)
	teamwork.add_child(_team_count)
	_team_cue = Label.new()
	_style_hud_label(_team_cue, 21)
	_team_cue.add_theme_constant_override("outline_size", 5)
	_team_cue.add_theme_color_override("font_outline_color", Color("#091021"))
	_team_cue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_team_cue.size.x = 360
	_team_cue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_team_cue)
	_team_cue.hide()
	_assist_hint = Label.new()
	_assist_hint.position = Vector2(0, 16)
	_style_hud_label(_assist_hint, 18)
	_assist_hint.add_theme_color_override("font_shadow_color", Color("#091021"))
	teamwork.add_child(_assist_hint)
	_tag_hint = Label.new()
	_tag_hint.position = Vector2(20, 214)
	_style_hud_label(_tag_hint, 22)
	_tag_hint.add_theme_color_override("font_shadow_color", Color("#091021"))
	_tag_hint.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(_tag_hint)
	_tag_hint.hide()
	player_health.shield_changed.connect(func(): _shield_hint.visible = player_health.shielded)
	return layer

func _update_hero_hud() -> void:
	var active_rys := player.hero_id == "Rys"
	var status := "ready" if player.air_jump_available() else "used"
	_sova_hint.text = "%s Sova" % InputControls.current.prompt("1", "LB")
	_rys_hint.text = "%s Rys  ·  Air jump %s" % [InputControls.current.prompt("2", "RB"), status]
	_sova_hint.add_theme_color_override("font_color", Color("#ffd27b") if not active_rys else Color("#bfcbdd"))
	_rys_hint.add_theme_color_override("font_color", Color("#72e1de") if active_rys else Color("#bfcbdd"))

func _update_signature_hud() -> void:
	var sova := player.hero_id == "Sova"
	var move := "Mirror Wing" if sova else "Lynx Strike"
	var attachment := player.sova_gear if sova else player.rys_gear
	if attachment != "standard":
		move = Gear.NAMES[attachment]
	var accent := Color("#ffd27b") if sova else Color("#72e1de")
	var ready := player.signature_ready()
	var status := "READY" if ready else ("%.1fs" % player.signature_cooldown)
	if player.mirror_active():
		status = "GUARDING"
	elif player.can_brake_dash():
		status = "BRAKES"
	_charge.size = Vector2(_hero_panel.size.x * (1.0 - player.signature_cooldown / player.SIGNATURE_COOLDOWN), 3)
	_charge.color = accent
	if ready and not _was_ready:
		_signature_hint.modulate = Color(2, 2, 2)
		_signature_hint.create_tween().tween_property(_signature_hint, "modulate", Color.WHITE, 0.4)
	_was_ready = ready
	_signature_hint.text = "%s  %s  •  %s" % [InputControls.current.prompt("I/Q", "West"), move, status]
	if player.can_fold_mirror():
		_signature_hint.text = InputControls.current.prompt("Hold K/C", "Hold LT") + "  •  Drop guard to aim"
	elif player.can_brake_tag():
		_signature_hint.text = InputControls.current.prompt("M/1", "LB") + "  •  Stop for Crossfire"
	_signature_hint.add_theme_color_override("font_color", accent if ready or player.mirror_active() or player.can_brake_dash() else Color("#aebcd0"))

func _on_power_changed(power: String) -> void:
	var descriptions := {
		"Rifle": "Slug Carbine" if player._weapon.slug else "Rifle",
		"Spread": "Spread",
		"Freeze": "Freeze",
		"PermaFrostFan": "Permafrost Fan",
	}
	_weapon_label.text = descriptions[power]
	_weapon_label.add_theme_color_override("font_color", Weapon.power_color(power))

func _begin_duel() -> void:
	if duel_started or _round_state != RoundState.ACTIVE:
		return
	duel_started = true
	if _radio:
		_radio.finish()
	player.clear_tag()
	_change_score(BRIDGE_SCORE, _bridge_phrase * 8.0 * 4.0 * 60.0 / 144.0, -17.0)
	_bridge_phrase = (_bridge_phrase + 1) % 3
	crossing.finish()
	tank.show()
	tank_health.damage_enabled = true
	tank.set_physics_process(true)
	var camera := player.get_node("Camera2D") as Camera2D
	camera.opponent = tank
	_mission_label.text = "BATTLE TANK"
	_mission_progress.hide()

func _stop_combat(won := false) -> void:
	if _radio:
		_radio.finish()
	_tag_hint.hide()
	_teamwork_meter.get_parent().hide()
	_team_cue.hide()
	_banter.hide()
	_change_score(WIN_SCORE if won else LOSS_SCORE)
	if won and rescue:
		crossing.finish()
	else:
		crossing.stop()
	_mission_label.hide()
	_weapon_label.hide()
	_hero_panel.hide()
	_shield_hint.hide()
	_mission_progress.hide()
	# Both health components are disabled immediately, including for deferred hits.
	player_health.damage_enabled = false
	tank_health.damage_enabled = false
	player.set_combat_enabled(false)
	for child in get_children():
		if child is Bullet or child is TankShell:
			child.set_physics_process(false)
			child.hide()
			for sound in child.find_children("*", "AudioStreamPlayer2D", true, false):
				(sound as AudioStreamPlayer2D).stop()
			child.queue_free()


func _on_tank_died() -> void:
	if _round_state != RoundState.ACTIVE:
		return
	_round_state = RoundState.TANK_FALLING
	_stop_combat(true)


func _on_tank_defeated() -> void:
	if _round_state == RoundState.TANK_FALLING:
		if _is_rematch:
			_show_result(true)
		else:
			_award_gear("wide")
			_epilogue = BridgeEpilogue.new()
			_epilogue.teddy_rides = crossing.help_stop.helped
			_begin_epilogue(ForestCrossing.BRIDGE_X, crossing.cat_approved)


func _on_rescued() -> void:
	if _round_state != RoundState.ACTIVE:
		return
	_stop_combat(true)
	var pickup := DawnEpilogue.new()
	pickup.lights = rescue.help_stop.helped
	pickup.wreck_x = rescue.helicopter.global_position.x
	_epilogue = pickup
	_begin_epilogue(DawnRescue.STOP_X, rescue.shortcut)


func _begin_epilogue(at_x: float, passenger: bool) -> void:
	_round_state = RoundState.EPILOGUE
	Engine.time_scale = 1.0
	$PlayerHealthBar.hide()
	Gear.complete_stop(mission_index)
	add_child(_epilogue)
	_epilogue.finished.connect(_on_epilogue_finished)
	_epilogue.begin(player, player.get_node("Camera2D"), at_x, passenger)


func _on_epilogue_finished() -> void:
	if _round_state != RoundState.EPILOGUE:
		return
	var residence := Story.play(self, false, Story.BREAKFAST if rescue else Story.TABLE)
	residence.finished.connect(_show_result.bind(true))


func _on_player_died() -> void:
	if _round_state != RoundState.ACTIVE:
		return
	_round_state = RoundState.PLAYER_FALLING
	_stop_combat()
	tank.stop_combat()
	var graphics: Node2D = player.get_node("GFX")
	_fall_tween = create_tween().set_ignore_time_scale(true).set_parallel()
	_fall_tween.tween_property(graphics, "rotation_degrees", -70.0 * signf(graphics.scale.x), 0.35)
	_fall_tween.tween_property(graphics, "modulate", Color(0.55, 0.52, 0.65, 0.8), 0.35)
	_fall_tween.chain().tween_callback(_on_player_fall_finished)


func _on_player_fall_finished() -> void:
	_fall_tween = null
	if _round_state == RoundState.PLAYER_FALLING:
		_show_result(false)


func _award_gear(id: String) -> void:
	if Gear.unlock(id):
		_new_gear.append(Gear.NAMES[id])


func _show_result(won: bool) -> void:
	_mission_won = won
	_round_state = RoundState.RESULTS
	Engine.time_scale = 1.0
	title.text = "Victory" if won else "Defeat"
	title.modulate = Color("#e7bd68") if won else Color("#fa8e7d")
	if won:
		detail.add_theme_font_override("font", ForestRadio.LETTERS)
		detail.add_theme_font_size_override("font_size", 23)
		detail.text = "PETRO  •  ALL ACROSS, ALL SAFE. DYAKUYU!\nTHE TANK NEEDS TWO TRAILERS."
		if convoy:
			detail.text = "43 ABOARD   /   FOUR BUSES   /   TWO ROUTES\nMYKOLA KEPT THE TOW ARM."
		if rescue:
			detail.text = "OLHA  •  ALL ABOARD. EVEN THE RADIO.\nIT'S GOT A BETTER VIEW THAN I HAVE."
	else:
		detail.text = "The bridge is still blocked." if duel_started else "Petro is still waiting."
		if convoy:
			detail.text = "The drivers will come round again."
			if convoy.rolling:
				_retry_label = "Retry Convoy"
		if ride:
			_retry_label = "Retry Rooftop"
			detail.text = "Petro is circling back. Hold Down under the signs."
		elif rescue:
			detail.text = "Olha is still on the air. Get her to the bus."
	var rewards := $RoundResult/Garage/%GearRewards as Label
	rewards.visible = not _new_gear.is_empty()
	if rewards.visible:
		rewards.text = "NEW GEAR   •   " + "   /   ".join(_new_gear)

	result.show()
	var can_travel := won and not _is_rematch and mission_index + 1 < Campaign.STOPS.size()
	garage.open(Campaign.STOPS[mission_index + 1].city if can_travel else "", won and rescue != null)
	if rescue and rescue.checkpoint_reached and not won:
		_retry_label = "Retry Extraction" if is_instance_valid(rescue.helicopter) else "Retry at Signal"
	_refresh_control_hints()
	garage.radio_button.disabled = true
	next_button.disabled = true
	retry_button.disabled = true
	menu_button.disabled = true
	_enable_result_input_if_released()


const TeamStrike := preload("res://scripts/effects/TeamStrike.gd")

class TagTargets:
	var targets: Array[Node2D] = []
	var shots: Array[Node2D] = []
	var armor := false
	var tank_in_reach := false
	var aircraft: DawnRescue.Helicopter

	func available(gold: bool) -> bool:
		return not targets.is_empty() or ((tank_in_reach or aircraft != null) if gold else not shots.is_empty())

# The HUD stops at the first usable contact. Recheck on input before spending.
func _tag_targets(partner_call: bool, gold: bool, ice: bool, origin: Vector2, preview := false) -> TagTargets:
	var result := TagTargets.new()
	var assist := partner_call and not gold
	var intercept := not ice if assist else ice
	var arena: Node = get_node_or_null("TankSupport") if duel_started else crossing
	for unit in (arena.get_children() if arena else []):
		if not (unit is ForestCrossing.ScoutScript or unit is ForestCrossing.DroneScript or unit is ForestCrossing.ShotScript):
			continue
		if unit.is_queued_for_deletion() or origin.distance_to(unit.global_position) > 225.0:
			continue
		if unit is ForestCrossing.ShotScript:
			if intercept and not unit.reflected:
				result.shots.append(unit)
		elif unit.collision_layer != 0:
			if partner_call:
				var point: Vector2 = unit.lynx_target_center()
				var ray := PhysicsRayQueryParameters2D.create(origin, point, 1, [player.get_rid()])
				if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
					continue
			if assist and ice and unit is ForestCrossing.DroneScript and unit.frost_remaining >= 0.9:
				continue
			if assist and not ice and unit is ForestCrossing.ScoutScript and not unit.weak_point_open():
				result.armor = true
				continue
			result.targets.append(unit)
			if preview:
				return result
	if assist:
		return result
	var tank_target := duel_started and is_instance_valid(tank) and tank.health.damage_enabled
	var aircraft: DawnRescue.Helicopter = rescue.helicopter if rescue and not rescue.helicopter_defeated else null
	var aircraft_in_reach := aircraft and aircraft.can_receive_charged_tag() \
		and origin.distance_to(aircraft.global_position) <= 205.0
	result.tank_in_reach = tank_target and origin.distance_to(tank.global_position) <= 225.0
	if aircraft_in_reach:
		result.aircraft = aircraft
	return result

func _crossfire(partner_call: bool) -> void:
	var ice := player.hero_id == ("Sova" if partner_call else "Rys")
	var charged := partner_call and player.teamwork == PlayerBase.TEAMWORK_MAX
	var assist := partner_call and not charged
	if assist and player.assist_cooldown > 0:
		_team_feedback("Recharging", 0.6)
		return
	var origin := player.global_position + Vector2(0, -16)
	var selection := _tag_targets(partner_call, charged, ice, origin)
	if partner_call and not selection.available(charged):
		_missed_call = 1.0
		_team_feedback("Armor · Flank first" if selection.armor else "Out of reach · Get a clear shot")
		return
	var shots := selection.shots
	var targets := selection.targets
	var color := Color("#72f7ff") if ice else Color("#ffce64")
	var tank_in_reach := selection.tank_in_reach
	var aircraft := selection.aircraft
	var team_target: Node2D
	var impact: Vector2
	targets.sort_custom(func(a, b): return origin.distance_squared_to(a.global_position) < origin.distance_squared_to(b.global_position))
	if charged and not targets.is_empty():
		team_target = targets[0]
	if partner_call:
		_missed_call = 0.0
	for shot in shots:
		shot.set_physics_process(false)
		shot.queue_free()
	if assist:
		_partner_assist(ice, origin, color, targets, shots)
		return
	if charged:
		if team_target:
			impact = team_target.lynx_target_center()
		elif aircraft:
			impact = aircraft.lynx_target_center()
		else:
			impact = tank.global_position
		var facing := signf(impact.x - origin.x)
		if facing == 0.0:
			facing = player.gfx.scale.x
		player.spend_teamwork(facing)
		_team_feedback("Death From Above" if ice else "The Alley-Oop")
		if not team_target and aircraft:
			aircraft.charged_tag()
		_finisher(ice, impact, facing)
		var strike := TeamStrike.new()
		add_child(strike)
		strike.start(player, impact, ice, true)
		if team_target:
			strike.squad = true
			strike.contact.connect(_follow_through.bind(ice, origin, impact, targets, strike), CONNECT_ONE_SHOT)
	elif not shots.is_empty() or not targets.is_empty() or tank_in_reach:
		var before := player.teamwork
		player.earn_teamwork(PlayerBase.TEAMWORK_CROSSFIRE)
		_team_feedback("Crossfire  +%d" % (player.teamwork - before) if before < player.teamwork else "Crossfire")
	var focused := charged and not ice and is_instance_valid(team_target)
	if focused:
		team_target.reflected_hit(26)
	for index in mini(targets.size(), 6 if ice else (0 if focused else 2)):
		var enemy := targets[index]
		var infantry := enemy is ForestCrossing.ScoutScript
		if not charged:
			_tag_line(origin, enemy.global_position - Vector2(0, 15 if infantry else 0), color)
		if charged and index > 0:
			_tag_line(impact, enemy.lynx_target_center(), color, true)
		if ice and infantry:
			enemy.crossfire_freeze()
		elif ice:
			enemy.frost_remaining = 1.6
		elif infantry:
			enemy.apply_damage(18, true)
		else:
			enemy.apply_damage(18)
	if charged and ice and is_instance_valid(team_target):
		team_target.reflected_hit(10)
	if tank_in_reach:
		if not charged or team_target:
			_tag_line(origin, tank.global_position, color)
		tank.relay_strike(4 if charged and not team_target else 0)
	if not charged:
		player.Feedback.burst(player, origin, Vector2(player.gfx.scale.x, 0), "claw" if ice else "wing")

# Resolve the second beat only on exposed squad members from this call.
# The opening strike already paid its boss damage and primary hit.
func _follow_through(ice: bool, origin: Vector2, impact: Vector2, targets: Array[Node2D], strike: TeamStrike) -> void:
	if _round_state != RoundState.ACTIVE:
		return
	var axis := origin.direction_to(impact)
	for i in range(1, targets.size()):
		var unit := targets[i]
		if not is_instance_valid(unit) or unit.is_queued_for_deletion() or unit.collision_layer == 0:
			continue
		var point: Vector2 = unit.lynx_target_center()
		if origin.distance_to(unit.global_position) > 225.0:
			continue
		if ice:
			if impact.distance_to(point) > TeamStrike.RADIUS:
				continue
		else:
			if (point - impact).dot(axis) < 0 or absf((point - origin).cross(axis)) > TeamStrike.HALF_WIDTH:
				continue
		var ray := PhysicsRayQueryParameters2D.create(origin, point, 1, [player.get_rid()])
		if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		if unit.reflected_hit(8 if ice else 12):
			strike.hits.append(point)
			if strike.hits.size() == (5 if ice else 3):
				break

func _finisher(diving: bool, impact: Vector2, facing: float) -> void:
	# Immediate opener, including the single capped boss strike.
	if diving:
		var high := impact + Vector2(-facing * 31, -62)
		for i in range(-1, 2):
			var spacing := Vector2(facing * i * 6, 0)
			_tag_line(high + spacing, impact + spacing, Color("#72f7ff"), true)
		player.Feedback.burst(player, impact, Vector2.DOWN, "claw_snap")
	else:
		var origin := player.finisher_muzzle(facing)
		var ray := origin.direction_to(impact)
		_tag_line(origin, impact, Color("#ffce64"), true)
		player.Feedback.burst(player, impact, ray, "wing")
		player.Feedback.burst(player, origin, ray, "hit")

func _partner_assist(ice: bool, origin: Vector2, color: Color, targets: Array[Node2D], shots: Array[Node2D]) -> void:
	var before := player.teamwork
	player.begin_assist()
	var effect := "Rys · Freeze" if ice else ("Sova · Intercept" if targets.is_empty() else "Sova · Volley")
	_team_feedback("%s  +%d" % [effect, player.teamwork - before], 0.55)
	var impact: Vector2 = targets[0].lynx_target_center() if not targets.is_empty() else shots[0].global_position
	var strike := TeamStrike.new()
	add_child(strike)
	strike.start(player, impact, ice, false)
	for shot in shots:
		_tag_line(origin, shot.global_position, color)
	for index in mini(targets.size(), 3 if ice else 2):
		var enemy := targets[index]
		_tag_line(origin, enemy.lynx_target_center(), color)
		if ice:
			if enemy is ForestCrossing.ScoutScript:
				enemy.rys_assist()
			else:
				enemy.freeze()
		else:
			enemy.apply_damage(6)

func _tag_line(start: Vector2, end: Vector2, color: Color, thin := false) -> void:
	var streak := Line2D.new()
	streak.points = PackedVector2Array([start, end])
	streak.default_color = color
	streak.width = 2.0 if thin else 5.0
	streak.z_index = 5
	add_child(streak)
	var fade := streak.create_tween()
	fade.tween_property(streak, "width", 1.5, 0.16)
	if thin:
		fade.parallel().tween_property(streak, "modulate:a", 0.0, 0.20)
	else:
		fade.tween_property(streak, "modulate:a", 0.0, 0.44)
	fade.tween_callback(streak.queue_free)

func _team_feedback(message: String, duration := 1.0) -> void:
	_call_result = message
	_result_time = duration

func _update_team_cue(delta: float, charged: bool, ice: bool, ready: bool, intercept: bool) -> void:
	var controls := InputControls.current
	var call := controls.prompt("L/E", "North")
	_result_time = maxf(0, _result_time - delta)
	var cue := _call_result if _result_time > 0 else ""
	var near := false
	if not duel_started and not rescue and player.position.x < 1250:
		for enemy: Node2D in get_tree().get_nodes_in_group("infantry"):
			if enemy.collision_layer and not enemy.is_queued_for_deletion() \
					and player.global_position.distance_to(enemy.global_position) < 220:
				near = true
				break
	if charged and ready:
		cue = "%s  Finish + switch to %s" % [call, "Rys" if ice else "Sova"]
	elif near and player.tag_time > 0 and cue.is_empty():
		cue = "%s  Crossfire" % controls.prompt("M", "RB" if ice else "LB")
	elif (near or intercept) and not charged and cue.is_empty():
		if ready:
			cue = call + ("  Rys · Freeze" if ice else ("  Sova · Intercept" if intercept else "  Sova · Volley"))
		elif ice:
			cue = "Hold %s · Release on gold" % controls.prompt("K/C", "LT")
		else:
			cue = controls.prompt("K/C", "LT") + "  Claw up close"
	_team_cue.visible = not cue.is_empty()
	_team_cue.text = cue
	_team_cue.modulate = Color("#ffce64") if charged else Color("#92ffef")
	_team_cue.position = (player.get_global_transform_with_canvas().origin - Vector2(180, 225 if player._finishing else 153)).round()
	if ride:
		_team_cue.position.x = clampf(_team_cue.position.x, 8, 784)
		_team_cue.visible = _team_cue.visible and not ride.warning() and _team_cue.position.y > 240

func _process(delta: float) -> void:
	if _round_state == RoundState.ACTIVE:
		_update_signature_hud()
		_gain_time = maxf(0, _gain_time - delta)
		if player.teamwork != _teamwork_meter.value:
			_last_gain = player.teamwork - int(_teamwork_meter.value)
			_gain_time = 1.0 if _last_gain > 0 else 0.0
		_teamwork_meter.value = player.teamwork
		var charged := player.teamwork == PlayerBase.TEAMWORK_MAX
		var fill := _teamwork_meter.get_theme_stylebox("fill") as StyleBoxFlat
		fill.bg_color = Color("#ffce64") if charged else Color("#72e1de")
		if duel_started and is_instance_valid(tank):
			_mission_label.text = "BATTLE TANK   •   Phase %d / 3" % tank._phase
		var ice := player.hero_id == "Sova"
		_team_count.text = "%d / 100" % player.teamwork
		if _gain_time > 0:
			_team_count.text += "   +%d" % _last_gain
		_team_count.modulate = fill.bg_color
		var cooled := player._combat_enabled and (charged or player.assist_cooldown <= 0.0)
		var selection := _tag_targets(true, charged, ice, player.global_position + Vector2(0, -16), true) if cooled else null
		var ready := cooled and selection.available(charged)
		var intercept := ready and not charged and selection.targets.is_empty() and not selection.shots.is_empty()
		if ready and _missed_call > 0:
			_missed_call = 0.0
			_result_time = 0.0
		_update_team_cue(delta, charged, ice, ready, intercept)
		var busy := duel_started or (_radio and _radio.active) or _team_cue.visible or player.tag_time > 0 or player._finishing
		if not convoy and (not ride or (ride.departure > 0 and (ride.departure < 0.15 or _banter.visible))):
			_banter.advance(delta, crossing, rescue != null, ride != null, busy)
		var partner := "Rys" if ice else "Sova"
		var assist_prompt := InputControls.current.prompt("L/E", "North") + "  •  "
		_assist_hint.text = assist_prompt + partner
		_missed_call = maxf(0.0, _missed_call - delta)
		_assist_hint.visible = player._combat_enabled
		if cooled and not ready:
			_assist_hint.text += " · Armor" if selection.armor else " · No target"
		elif charged:
			var finisher := "Death From Above" if ice else "The Alley-Oop"
			_assist_hint.text = assist_prompt + "Spend all · Switch to %s · %s" % [partner, finisher]
		elif ready:
			_assist_hint.text += " Intercept" if intercept else " Assist"
		else:
			_assist_hint.text += "  %.1fs" % player.assist_cooldown
		_assist_hint.modulate = (Color("#ffce64") if charged else Color.WHITE) if ready else Color("#a6b5c2")
		_tag_hint.visible = player.tag_time > 0.0
		if _tag_hint.visible:
			var action := InputControls.current.prompt("M/2  Rys", "RB  Rys") if ice else InputControls.current.prompt("M/1  Sova", "LB  Sova")
			var move_name := "CROSSFIRE"
			_tag_hint.text = "%s   %s   %.1fs" % [move_name, action, player.tag_time]
			_tag_hint.add_theme_color_override("font_color", Color("#72f7ff") if ice else Color("#ffce64"))
	if _round_state == RoundState.ACTIVE and convoy:
		# The distance bar ends at the pit. Leave the automatic jump unobstructed.
		_mission_progress.visible = convoy.rising == 0
		_mission_label.visible = convoy.rising < Convoy.TAKEOFF
		_mission_label.text = convoy.objective()
		_mission_progress.max_value = 4 if convoy.rolling else convoy.PIT_X
		_mission_progress.value = convoy.leg if convoy.rolling else player.position.x
	elif _round_state == RoundState.ACTIVE and ride:
		_mission_progress.max_value = ride.SIGNS.size()
		_mission_progress.value = ride.passed
		_mission_label.text = ride.objective()
	elif _round_state == RoundState.ACTIVE and rescue:
		_mission_progress.max_value = -DawnRescue.STOP_X
		_mission_progress.value = -player.position.x
		if is_instance_valid(rescue.helicopter) and not rescue.helicopter_defeated:
			_mission_progress.max_value = rescue.helicopter.MAX_HULL
			_mission_progress.value = rescue.helicopter.hull
		_mission_label.text = rescue.objective()
	elif _round_state == RoundState.ACTIVE and not duel_started:
		var distance := player.global_position.x
		if distance >= ForestCrossing.BRIDGE_X:
			_begin_duel()
		else:
			_mission_progress.value = distance
			var place := "CLEAR BRIDGE FOR BUS" if distance < 1100 else "OAK FOREST"
			if distance >= ForestCrossing.VILLAGE_X:
				place = "VILLAGE"
			elif distance > 3600.0:
				place = "DEEP WOODS"
			if crossing.cat_notice > 0.0:
				place = "CAT INSPECTION  •  PASSED"
				if crossing.village.crowned:
					place = "HIS MAJESTY"
				elif crossing.beside_cat():
					place = "CAT INSPECTION  •  HOLD DOWN"
			elif crossing.relay.notice > 0.0:
				place = "SUPPLIES  •  Armor"
				if crossing.relay.healed_amount > 0:
					place += "  +%d HP" % crossing.relay.healed_amount
			elif crossing.pickup_notice > 0.0:
				place = "+%d HP" % crossing.healed_amount
			elif crossing.shield_notice > 0.0 and player_health.shielded:
				place = "ARMOR"
			elif crossing.module_notice > 0.0:
				place = _weapon_label.text
			_mission_label.text = "%d%%  •  %s" % [clampi(roundi(distance * 100.0 / ForestCrossing.BRIDGE_X), 0, 99), place]


	if _round_state == RoundState.RESULTS and not _result_input_ready:
		_enable_result_input_if_released()


func _refresh_control_hints() -> void:
	if is_instance_valid(_hero_panel):
		_update_hero_hud()
	retry_button.text = _retry_label + InputControls.current.prompt("   [R]", "")
	menu_button.text = "Menu" + InputControls.current.prompt("   [Esc]", "   [East]")


func _enable_result_input_if_released() -> void:
	if Input.is_action_pressed("ui_accept") or Input.is_action_pressed("retry"):
		return
	_result_input_ready = true
	retry_button.disabled = false
	menu_button.disabled = false
	garage.radio_button.disabled = not garage.radio_button.visible
	next_button.disabled = not next_button.visible
	if next_button.visible:
		next_button.grab_focus()
	else:
		retry_button.grab_focus()


func _listen() -> void:
	if _round_state != RoundState.RESULTS or not _result_input_ready or not garage.radio_button.visible:
		return
	_round_state = RoundState.EPILOGUE
	_result_input_ready = false
	result.hide()
	Story.play(self, false, Story.DISPATCH).finished.connect(_file_call)


func _file_call() -> void:
	# The dispatch slip is also the exit for Skip. No stop or travel is queued.
	detail.text = "POLTAVA  •  NADIA IS CALLING DRIVERS\n43 WAITING     /     12 SEATS ON PETRO'S BUS"
	garage.radio_button.text = "Replay radio"
	_round_state = RoundState.RESULTS
	result.show()
	_enable_result_input_if_released()


func _next_call() -> void:
	if _round_state != RoundState.RESULTS or not _result_input_ready or not next_button.visible:
		return
	_round_state = RoundState.LEAVING
	BusTrip.depart(self, mission_index + 1)


func _input(event: InputEvent) -> void:
	if not InputControls.current.focused:
		return
	if event.is_action_pressed("pause") and _round_state in [RoundState.ACTIVE, RoundState.EPILOGUE]:
		get_viewport().set_input_as_handled()
		pause_menu.open()
	elif event.is_action_pressed("ui_cancel") and (event is InputEventKey or _round_state == RoundState.RESULTS):
		get_viewport().set_input_as_handled()
		_return_to_menu()
	elif _round_state == RoundState.EPILOGUE and is_instance_valid(_epilogue) and _epilogue.try_skip(event):
		get_viewport().set_input_as_handled()
	elif _round_state == RoundState.RESULTS and _result_input_ready:
		if event.is_action_pressed("retry"):
			get_viewport().set_input_as_handled()
			_retry()
		elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_B and _debug_rematch_allowed():
			get_viewport().set_input_as_handled()
			_rematch()


func _retry() -> void:
	if _round_state != RoundState.RESULTS or not _result_input_ready:
		return
	_round_state = RoundState.LEAVING
	if ride:
		BusTrip.start_ride(get_tree(), mission_index)
		return
	_retrying = true
	_retry_convoy = convoy != null and convoy.rolling and not _mission_won
	if rescue and rescue.checkpoint_reached and not _mission_won:
		_rescue_retry = rescue.get_retry_state()
	Engine.time_scale = 1.0
	get_tree().reload_current_scene.call_deferred()

func _debug_rematch_allowed() -> bool:
	return OS.is_debug_build() and not OS.has_feature("web") and duel_started


func _rematch() -> void:
	if _round_state != RoundState.RESULTS or not _result_input_ready or not _debug_rematch_allowed():
		return
	_round_state = RoundState.LEAVING
	Engine.time_scale = 1.0
	_pending_rematch_power = player._weapon.power
	_pending_rematch_hero = player.hero_id
	get_tree().reload_current_scene.call_deferred()


func _return_to_menu() -> void:
	if _round_state == RoundState.LEAVING:
		return
	_round_state = RoundState.LEAVING
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)


func _exit_tree() -> void:
	if _fall_tween:
		_fall_tween.kill()
		_fall_tween = null
	Engine.time_scale = 1.0
