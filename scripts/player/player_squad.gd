class_name PlayerSquad
extends Node

@export var whistle_max_radius: float = 6.5
@export var whistle_growth_speed: float = 8.0

@export var wave_initial_delay: float = 0.10
@export var wave_jump_interval: float = 0.12

var formation_heading: float = 0.0
var squad: Array[Pikmin] = []
var whistle_radius: float = 0.0
var selected_type: Pikmin.Type = Pikmin.Type.RED
var rush_hold_time: float = -1.0

const TYPE_ORDER = [Pikmin.Type.RED, Pikmin.Type.YELLOW, Pikmin.Type.BLUE]
const TYPE_NAMES = ["Red", "Yellow", "Blue"]

@onready var player: CharacterBody3D = get_parent()
@onready var aim: PlayerAim = $"../Aim"
@onready var olimar: Node3D = $"../Olimar"


func remove_deleted_members() -> void:
	# enemies can delete a pikmin without going through the squad first.
	var previous_size := squad.size()
	for index in range(squad.size() - 1, -1, -1):
		if not is_instance_valid(squad[index]):
			squad.remove_at(index)
	if squad.size() != previous_size:
		update_squad_positions()


func add_to_squad(pikmin: Pikmin) -> void:
	if pikmin.is_queued_for_deletion() or squad.has(pikmin) or pikmin.state not in [
		Pikmin.State.IDLE, Pikmin.State.ATTACKING, Pikmin.State.LATCHED,
		Pikmin.State.MOVING_TO_CARRY, Pikmin.State.CARRYING, Pikmin.State.WORKING,
		Pikmin.State.PANICKING, Pikmin.State.CHARGING
	]:
		return
	if pikmin.state == Pikmin.State.PANICKING:
		pikmin.hazards.rescue()
	squad.append(pikmin)
	GameAudio.play_at(&"recruit", pikmin.global_position)
	update_squad_positions()


func remove_from_squad(pikmin: Pikmin) -> void:
	if not squad.has(pikmin):
		return
	squad.erase(pikmin)
	if is_instance_valid(pikmin):
		pikmin.stop_following()
	update_squad_positions()


func dismiss_squad() -> void:
	if not squad.is_empty():
		GameAudio.play_at(&"dismiss", player.global_position)
		player.get_node("Actions").play_command("Dismiss", 0.45)
	for pikmin in squad:
		if is_instance_valid(pikmin):
			pikmin.stop_following()
	squad.clear()
	update_squad_positions()


func update_squad_positions() -> void:
	# Three columns in a local grid, rotated by the last movement heading.
	for index in range(squad.size()):
		var column := index % 3
		var row := floori(index / 3.0)
		var offset := Vector3((column - 1) * 0.65, 0.0, 0.9 + row * 0.65)
		squad[index].follow(player, offset)
	refresh_selection()
	update_count_label()


func update_whistle(delta: float) -> void:
	if Input.is_action_just_pressed("whistle"):
		GameAudio.play_at(&"whistle", player.global_position)
	if not Input.is_action_pressed("whistle"):
		whistle_radius = 0.0
		player.get_node("WhistleRadius").hide()
		return

	# Grow from the aiming circle. The maximum always reaches back to Olimar.
	var to_player := player.global_position - aim.aim_target
	to_player.y = 0.0
	var maximum := maxf(whistle_max_radius, to_player.length() + 0.5)
	whistle_radius = move_toward(whistle_radius, maximum, whistle_growth_speed * delta)
	player.get_node("WhistleRadius").global_position = aim.aim_target + Vector3.UP * 0.04
	player.get_node("WhistleRadius").scale = Vector3(whistle_radius, 1.0, whistle_radius)
	player.get_node("WhistleRadius").show()

	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		var offset: Vector3 = pikmin.global_position - aim.aim_target
		if absf(offset.y) > 2.5:
			continue
		offset.y = 0.0
		if offset.length() <= whistle_radius:
			add_to_squad(pikmin)


func throw_selected() -> void:
	if squad.is_empty():
		player.get_node("Actions").punch()
		return
	refresh_selection()
	var pikmin := get_selected_pikmin()
	if pikmin == null:
		return
	GameAudio.play_at(&"throw", player.global_position)
	player.get_node("Actions").play_command("Throw", 0.3)
	remove_from_squad(pikmin)
	var direction := aim.aim_target - player.global_position
	olimar.rotation.y = atan2(-direction.x, -direction.z)
	pikmin.global_position = aim.get_throw_origin()
	pikmin.launch(aim.get_throw_velocity())
	if is_instance_valid(aim.aim_enemy):
		pikmin.guide_to(aim.aim_enemy, aim.throw_time)
	elif is_instance_valid(aim.aim_obstacle):
		pikmin.working.requested = aim.aim_obstacle


func get_selected_pikmin() -> Pikmin:
	# choosing a color doesn't rearrange everyone in the squad.
	for pikmin in squad:
		if is_instance_valid(pikmin) and pikmin.pikmin_type == selected_type:
			return pikmin
	return null


func count_type(pikmin_type: Pikmin.Type) -> int:
	var count := 0
	for pikmin in squad:
		if is_instance_valid(pikmin) and pikmin.pikmin_type == pikmin_type:
			count += 1
	return count


func cycle_type(direction: int) -> void:
	var old_type := selected_type
	var current_index := TYPE_ORDER.find(selected_type)
	# skip colors we don't have. an empty squad just keeps its last selection.
	for step in range(1, TYPE_ORDER.size() + 1):
		var index := posmod(current_index + direction * step, TYPE_ORDER.size())
		var candidate: Pikmin.Type = TYPE_ORDER[index]
		if count_type(candidate) > 0:
			selected_type = candidate
			break
	if selected_type != old_type:
		GameAudio.play_at(&"select", player.global_position)
	update_count_label()


func refresh_selection() -> void:
	# stay on this color until its last pikmin leaves the squad.
	if count_type(selected_type) == 0:
		cycle_type(1)


func update_count_label() -> void:
	player.get_node("HUD/SquadCount").text = "Squad: %d | %s: %d" % [
		squad.size(), TYPE_NAMES[selected_type], count_type(selected_type)
	]


func wave_jump() -> void:
	for index in range(squad.size()):
		var pikmin := squad[index]
		if not is_instance_valid(pikmin) or pikmin.is_queued_for_deletion():
			continue
		if pikmin.state != Pikmin.State.FOLLOWING:
			continue
		var row := floori(index / 3.0)
		pikmin.schedule_jump(wave_initial_delay + row * wave_jump_interval)
	
func update_rush(delta: float) -> void:
	if Input.is_action_just_pressed("rush_disband"):
		rush_hold_time = 0.0
	if Input.is_action_pressed("rush_disband") and rush_hold_time >= 0.0:
		rush_hold_time += delta
		if rush_hold_time >= 0.45:
			dismiss_squad()
			rush_hold_time = -1.0
	elif not Input.is_action_pressed("rush_disband"):
		# Wait for a short release, so holding Y never rushes first.
		if rush_hold_time >= 0.0 and Input.is_action_just_released("rush_disband"):
			charge()
		rush_hold_time = -1.0


func charge() -> void:
	# Send this color toward the cursor; everyone else keeps following.
	if count_type(selected_type) == 0:
		return
	var charging_type := selected_type
	GameAudio.play_at(&"whistle", player.global_position)
	player.get_node("Actions").play_command("Charge", 0.45)
	for pikmin in squad.duplicate():
		if is_instance_valid(pikmin) and not pikmin.is_queued_for_deletion() and pikmin.pikmin_type == charging_type:
			squad.erase(pikmin)
			pikmin.charge_to(aim.aim_target)
	update_squad_positions()
