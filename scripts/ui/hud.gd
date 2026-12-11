extends CanvasLayer
# Shows the day timer, squad count, selected Pikmin type, and treasure.
# Checks the squad every frame, so the player code doesn't have to change.

@export var day_number: int = 1
@export var allow_day_advance: bool = true
@export var day_length: float = 300.0 # seconds in one day.
@export var warning_time: float = 30.0 # seconds left when timer starts flashing. 
@export_file("*.tscn") var next_level: String = "" # level to load after winning this one. leave empty on the last day.
@export var is_tutorial: bool = false # no timer, and the lessons decide when it ends.
@export var low_health: int = 2 # health left when the bar starts flashing. 

const WARNING_COLOR = Color("ff4d4dff")

const TYPE_PORTRAITS = {
	Pikmin.Type.RED: preload("res://assets/ui/red_pikmin.png"),
	Pikmin.Type.YELLOW: preload("res://assets/ui/yellow_pikmin.png"),
	Pikmin.Type.BLUE: preload("res://assets/ui/blue_pikmin.png"),
} 

var time_left: float = 0.0
var squad: PlayerSquad
var day_over: bool = false
var advance_to_next_day: bool = false
var treasure_count: int = 0
var pikmin_lost: int = 0
var treasure_tween: Tween
var treasure_total: int = 0
var captain: Node
var last_health: int = -1
var health_panel_home: Vector2
var last_squad_size: int = -1
var squad_tween: Tween
var last_pikmin_total: int = -1
var popup_home: Vector2
var popup_tween: Tween

@onready var day_bar: ProgressBar = %DayBar
@onready var time_label: Label = %TimeLabel
@onready var squad_label: Label = %SquadLabel
@onready var field_label: Label = %FieldLabel
@onready var type_icon: TextureRect = %TypeIcon
@onready var type_label: Label = %TypeLabel
@onready var day_end_screen: Control = %DayEndScreen
@onready var day_end_summary: Label = %DayEndSummary
@onready var play_again_button: Button = %PlayAgainButton
@onready var treasure_label: Label = %TreasureLabel
@onready var main_menu_button: Button = %MainMenuButton
@onready var day_end_title: Label = %DayEndTitle
@onready var health_bar: ProgressBar = %HealthBar
@onready var health_text: Label = %HealthText
@onready var health_panel: Control = $HealthPanel
@onready var pikmin_popup: Label = %PikminPopup

@onready var pause_menu = get_parent().get_node("PauseMenu")


func _ready() -> void:
	InputHints.changed.connect(update_control_hints)
	update_control_hints()
	time_left = day_length
	$DayPanel/VBoxContainer/HBoxContainer/Label.text = "DAY %d" % day_number
	day_bar.max_value = day_length
	$DayPanel.visible = not is_tutorial
	var player := get_tree().get_first_node_in_group("player")
	if player:
		captain = player
		squad = player.get_node("Squad")
		health_bar.max_value = captain.max_health
		captain.died.connect(on_captain_died)
	health_panel_home = health_panel.position
	day_end_screen.hide()
	pikmin_popup.modulate.a = 0.0
	popup_home = pikmin_popup.position
	play_again_button.pressed.connect(play_again)
	treasure_total = count_treasure()
	# Connect to the ship's signal so it updates when treasure arrives.
	for point in get_tree().get_nodes_in_group("delivery_points"):
		if point.has_signal("treasure_collected"):
			point.connect("treasure_collected", on_treasure_collected)
	update_treasure_label()
	main_menu_button.pressed.connect(go_to_title_screen)
	for onion in get_tree().get_nodes_in_group("onions"):
		onion.upgrade_received.connect($UpgradeNotice.add_notice)


func update_control_hints() -> void:
	$TypePanel/HBoxContainer/VBoxContainer/HintLabel.text = "L / R to switch" if InputHints.using_controller else "Z / C to switch"
	$PauseHint.text = "+: Pause / Controls" if InputHints.using_controller else "Esc: Pause / Controls"


func _process(delta: float) -> void:
	if day_over:
		return
	if not is_tutorial:
		update_timer(delta)
	update_squad_info()
	update_health()


func update_timer(delta: float) -> void:
	time_left = maxf(time_left - delta, 0.0)
	day_bar.value = time_left
	time_label.text = "%d:%02d" % [int(time_left) / 60, int(time_left) % 60]
	if time_left <= warning_time:
		# Juice: flash red when the day is almost over.
		var pulse := (sin(Time.get_ticks_msec() / 150.0) + 1.0) / 2.0
		var flash := Color.WHITE.lerp(WARNING_COLOR, pulse)
		day_bar.modulate = flash
		time_label.modulate = flash
	if time_left <= 0.0:
		end_day()


func update_squad_info() -> void:
	if squad == null:
		return
	var on_field := get_tree().get_nodes_in_group("pikmin").size()
	var squad_size := squad.squad.size()
	squad_label.text = str(squad_size)
	# Juice: bounce the number when Pikmin joins or leaves. 
	if last_squad_size != -1 and squad_size != last_squad_size:
		pop_squad_label()
	last_squad_size = squad_size
	# Juice: show "+_ Pikmin!" when Onion makes new Pikmin.
	var total := count_all_pikmin()
	if last_pikmin_total != -1 and total > last_pikmin_total:
		show_pikmin_popup(total - last_pikmin_total)
	last_pikmin_total = total
	var onion := get_tree().get_first_node_in_group("onions")
	if onion != null:
		var storage: OnionStorage = onion.get_node("Storage")
		field_label.text = "in squad\n%d / %d on field" % [on_field, storage.field_limit]
	else:
		field_label.text = "in squad\n%d on field" % on_field
	
	var selected := squad.selected_type
	var count := squad.count_type(selected)
	type_label.text = "%s x%d" % [squad.TYPE_NAMES[selected], count]
	type_icon.texture = TYPE_PORTRAITS[selected]
	# Juice: fade the icon when you have none of this type.
	type_icon.modulate.a = 1.0 if count > 0 else 0.35


func update_health() -> void:
	if captain == null:
		return
	health_bar.value = captain.health
	health_text.text = "%d / %d" % [captain.health, captain.max_health]
	# Juice: shake the health box when captain gets hit.
	if last_health != -1 and captain.health < last_health:
		shake_health_panel()
	last_health = captain.health
	# Juice: flash the bar when health is low.
	if captain.health <= low_health:
		var pulse := (sin(Time.get_ticks_msec() / 120.0) + 1.0) / 2.0
		health_bar.modulate = Color.WHITE.lerp(Color(1, 1, 1, 0.3), pulse)
	else:
		health_bar.modulate = Color.WHITE


func shake_health_panel() -> void:
	var tween := create_tween()
	for i in 4:
		var offset := Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 4.0))
		tween.tween_property(health_panel, "position", health_panel_home + offset, 0.04)
	tween.tween_property(health_panel, "position", health_panel_home, 0.04)


func on_captain_died() -> void:
	if day_over:
		return
	end_day()
	day_end_title.text = "Captain Down!"


func record_pikmin_death() -> void:
	# Count actual deaths, not deposits or other changes to the field population.
	pikmin_lost += 1


func end_day(won: bool = false) -> void:
	if day_over:
		return
		
	#Disable pausing during end of day screen	
	pause_menu.pause_enabled = false	
		
	day_over = true
	$UpgradeNotice.hide()
	pikmin_popup.hide()
	%PikminLost.text = "Pikmin lost: %d" % pikmin_lost
	advance_to_next_day = won and next_level != "" and allow_day_advance
	play_again_button.text = "Next Day" if advance_to_next_day else "Play Again"
	var total := get_tree().get_nodes_in_group("pikmin").size()
	if won:
		# How long it took to find everything.
		var time_used := day_length - time_left
		day_end_title.text = ("Day %d Complete!" % day_number) if advance_to_next_day else "Expedition Complete!"
		day_end_summary.text = "Time: %d:%02d\nPikmin: %d" % [int(time_used) / 60, int(time_used) % 60, total]
	else:
		day_end_title.text = "Day Over!"
		day_end_summary.text = "Treasure: %d / %d\nPikmin: %d" % [treasure_count, treasure_total, total]
	if won and is_tutorial:
		show_tutorial_summary()
	day_end_screen.show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_again_button.grab_focus()


func show_tutorial_summary() -> void:
	day_end_title.text = "Tutorial Complete!"
	day_end_summary.text = "In a real day, bring every treasure to your ship\nbefore the timer at the top runs out.\n\nBig Bulborbs: throw Pikmin onto their backs!\nForgot a button? Press pause, then Controls."
	%PikminLost.get_parent().hide()
	play_again_button.text = "Start Day 1"


func play_again() -> void:
	get_tree().paused = false
	if advance_to_next_day:
		
		pause_menu.pause_enabled = true
		get_tree().change_scene_to_file(next_level)
	else:
		pause_menu.pause_enabled = true
		get_tree().reload_current_scene()


func count_treasure() -> int:
	var total := 0
	for item in get_tree().get_nodes_in_group("carryables"):
		if item.kind == Carryable.Kind.TREASURE:
			total += 1
	return total


func on_treasure_collected() -> void:
	treasure_count += 1
	update_treasure_label()
	$UpgradeNotice.add_notice("Treasure collected!", "%d / %d treasures delivered to the ship." % [treasure_count, treasure_total])
	GameAudio.play_at(&"select", captain.global_position)
	if treasure_tween != null:
		treasure_tween.kill()
	treasure_label.pivot_offset = treasure_label.size * 0.5
	treasure_label.scale = Vector2.ONE * 1.15
	treasure_tween = create_tween()
	treasure_tween.tween_property(treasure_label, "scale", Vector2.ONE, 0.25)
	if treasure_count >= treasure_total and not is_tutorial:
		end_day(true)


func update_treasure_label() -> void:
	treasure_label.text = "Treasure: %d / %d" % [treasure_count, treasure_total]


func go_to_title_screen() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


func pop_squad_label() -> void:
	squad_label.pivot_offset = squad_label.size / 2.0
	if squad_tween:
		squad_tween.kill()
	squad_tween = create_tween()
	squad_tween.tween_property(squad_label, "scale", Vector2(1.3, 1.3), 0.06)
	squad_tween.tween_property(squad_label, "scale", Vector2.ONE, 0.12)


func count_all_pikmin() -> int:
	var total := get_tree().get_nodes_in_group("pikmin").size()
	var onion := get_tree().get_first_node_in_group("onions")
	if onion != null:
		var storage: OnionStorage = onion.get_node("Storage")
		for color in 3:
			total += storage.count_stored(color)
	return total


func show_pikmin_popup(amount: int) -> void:
	pikmin_popup.text = "+%d Pikmin!" % amount
	pikmin_popup.position = popup_home
	pikmin_popup.modulate.a = 1.0
	if popup_tween:
		popup_tween.kill()
	popup_tween = create_tween().set_parallel(true)
	popup_tween.tween_property(pikmin_popup, "position:y", popup_home.y - 30.0, 1.2)
	popup_tween.tween_property(pikmin_popup, "modulate:a", 0.0, 0.8).set_delay(0.4)
