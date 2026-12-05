extends GdUnitTestSuite
# shared setup, like Exercise1's scene_runner fixtures.

var world: Node3D
var player: CharacterBody3D
var squad: PlayerSquad
var aim: PlayerAim
var _previous_scene: Node
var _runner: GdUnitSceneRunner
var _initial_world_id: int
var _held_events: Array[InputEvent] = []


func before_test() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_previous_scene = get_tree().current_scene
	_release_inputs()
	var level := "res://scenes/test_level.tscn" if ResourceLoader.exists("res://scenes/test_level.tscn") else "res://scenes/world.tscn"
	_runner = scene_runner(level)
	_initial_world_id = _runner.scene().get_instance_id()
	use_world(_runner.scene())
	# each case gets the same population, away from automatic jobs.
	var index := 0
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		pikmin.global_position = Vector3(-11 + (index % 3) * 0.4, 0.05, 9 + floori(index / 3.0) * 0.4)
		index += 1
	# individual reward checks add treasure after HUD setup; don't end their round early.
	world.get_node("HUD").treasure_total = 999
	await frames(3)


func after_test() -> void:
	_release_inputs()
	get_tree().paused = false
	# model swaps use queue_free; let those finish before GdUnit checks for orphans.
	await frames(2)
	get_tree().current_scene = _previous_scene if is_instance_valid(_previous_scene) else null
	# a real scene reload makes a replacement that the scene runner doesn't own.
	if is_instance_valid(world) and world.get_instance_id() != _initial_world_id:
		world.queue_free()
		await get_tree().process_frame


func use_world(scene: Node3D) -> void:
	world = scene
	get_tree().current_scene = world
	player = world.get_node("Player")
	squad = player.get_node("Squad")
	aim = player.get_node("Aim")
	player.set_physics_process(false)
	# mouse warps from the scene runner shouldn't rotate the camera between checks.
	player.set_process_unhandled_input(false)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
	for obstacle in get_tree().get_nodes_in_group("obstacles"):
		obstacle.set_physics_process(false)
	for item in get_tree().get_nodes_in_group("carryables"):
		item.set_physics_process(false)


func frames(count: int) -> void:
	for index in range(count):
		await get_tree().physics_frame
		await get_tree().process_frame


func member(color: int = Pikmin.Type.RED) -> Pikmin:
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if pikmin.pikmin_type == color:
			return pikmin
	return null


func recruit_all() -> void:
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		squad.add_to_squad(pikmin)


func recall(pikmin: Pikmin) -> void:
	aim.aim_target = pikmin.global_position
	Input.action_press("whistle")
	squad.update_whistle(1.0)
	Input.action_release("whistle")
	squad.update_whistle(0.016)


func press(event: InputEvent) -> void:
	event.pressed = true
	_held_events.append(event)
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func release(event: InputEvent) -> void:
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	_held_events.erase(event)


func _release_inputs() -> void:
	for event in _held_events.duplicate():
		release(event)
	for action in InputMap.get_actions():
		Input.action_release(action)
