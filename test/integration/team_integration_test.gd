extends "res://test/support/gameplay_fixture.gd"


func test_tunnel_fades_without_changing_its_material_rendering_mode() -> void:
	var tunnel: Tunnel = auto_free(load("res://scenes/tunnel.tscn").instantiate())
	world.add_child(tunnel)
	tunnel.global_position = Vector3(20, 0, 20)
	var mode := tunnel.roof_material.transparency
	tunnel.fade_time = 0.01
	tunnel.fade_roof(0.12)
	await frames(4)
	assert_bool(tunnel.is_roof_faded()).is_true()
	tunnel.fade_roof(1.0)
	await frames(4)
	assert_float(tunnel.roof_material.albedo_color.a).is_equal_approx(1.0, 0.001)
	assert_int(tunnel.roof_material.transparency).is_equal(mode)
# checks the boundaries between our commands and the team's movement/audio work.


func test_shared_audio_autoload_has_loaded_streams() -> void:
	assert_int(GameAudio.voices.size()).is_equal(GameAudio.MAX_VOICES)
	for stream in GameAudio.STREAMS.values():
		assert_object(stream).is_not_null()
	GameAudio.play_at(&"select", player.global_position)
	assert_bool(GameAudio.events.has(&"select")).is_true()


func test_space_jumps_without_throwing() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_SPACE
	key.keycode = KEY_SPACE
	await _check_jump(key)


func test_controller_x_jumps_without_throwing() -> void:
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_X
	await _check_jump(button)


func _check_jump(event: InputEvent) -> void:
	assert_bool(InputMap.event_is_action(event, "jump")).is_true()
	assert_bool(InputMap.event_is_action(event, "throw")).is_false()
	var follower := member()
	squad.add_to_squad(follower)
	player.set_physics_process(true)
	for tick in range(30):
		await frames(1)
		if player.is_on_floor():
			break
	press(event)
	await frames(2)
	release(event)
	assert_float(player.velocity.y).is_greater(0.0)
	assert_int(follower.state).is_equal(Pikmin.State.FOLLOWING)
	assert_bool(squad.squad.has(follower)).is_true()
	await frames(9)
	assert_float(follower.velocity.y).is_greater(0.0)


func test_obstacle_assignment_cancels_a_scheduled_squad_jump() -> void:
	var wall: Obstacle = load("res://scenes/obstacles/dirt_wall.tscn").instantiate()
	world.add_child(wall)
	wall.global_position = Vector3(11, 0, 8)
	var pikmin := member()
	squad.add_to_squad(pikmin)
	pikmin.schedule_jump(0.5)
	squad.remove_from_squad(pikmin)
	pikmin.global_position = wall.get_work_position(wall.global_position + Vector3.BACK)
	pikmin.working.start_work(wall)
	await frames(2)
	assert_float(pikmin.jump_timer).is_less(0.0)
	assert_int(pikmin.state).is_equal(Pikmin.State.WORKING)


func test_shock_cancels_a_pending_jump_and_whistle_still_rescues() -> void:
	var gate: Obstacle = load("res://scenes/obstacles/electric_gate.tscn").instantiate()
	world.add_child(gate)
	gate.global_position = Vector3(6, 0, 0)
	var pikmin := member()
	squad.add_to_squad(pikmin)
	pikmin.schedule_jump(0.5)
	pikmin.global_position = gate.global_position + Vector3(0, 0.01, 0.65)
	await frames(2)
	assert_int(pikmin.state).is_equal(Pikmin.State.PANICKING)
	assert_float(pikmin.jump_timer).is_less(0.0)
	recall(pikmin)
	assert_int(pikmin.state).is_equal(Pikmin.State.FOLLOWING)
	assert_int(pikmin.hazards.effect).is_equal(PikminHazards.Effect.NONE)


func test_campaign_win_still_advances_to_world_two() -> void:
	# The fixture may be the arena. Only the actual campaign should advance days.
	var campaign: Node3D = load("res://scenes/world.tscn").instantiate()
	world.queue_free()
	await frames(2)
	get_tree().root.add_child(campaign)
	use_world(campaign)
	var hud := world.get_node("HUD")
	hud.end_day(true)
	assert_bool(hud.advance_to_next_day).is_true()
	hud.play_again()
	await frames(5)
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/world_2.tscn")
	assert_int(world.get_node("HUD").day_number).is_equal(2)
	assert_int(get_tree().get_nodes_in_group("pikmin").size()).is_equal(14)


func test_losing_a_round_restarts_the_current_level() -> void:
	var path := world.scene_file_path
	var hud := world.get_node("HUD")
	hud.end_day(false)
	assert_bool(hud.advance_to_next_day).is_false()
	hud.play_again()
	await frames(5)
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal(path)


func test_title_keeps_the_campaign_day_two_entry() -> void:
	var title: Control = auto_free(load("res://scenes/title_screen.tscn").instantiate())
	add_child(title)
	var button: Button = title.get_node("%Day2Button")
	assert_bool(button.pressed.is_connected(Callable(title, "start_level").bind("res://scenes/world_2.tscn"))).is_true()


func test_winning_the_test_arena_does_not_enter_the_campaign() -> void:
	var hud := world.get_node("HUD")
	hud.end_day(true)
	assert_bool(hud.advance_to_next_day).is_false()
	hud.play_again()
	await frames(5)
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/test_level.tscn")
