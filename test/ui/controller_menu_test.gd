extends "res://test/support/gameplay_fixture.gd"


func test_controller_a_starts_the_game() -> void:
	world.queue_free()
	await frames(2)
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	await frames(5)
	var title := get_tree().current_scene
	title.get_node("%StartButton").grab_focus()
	await _confirm_with_a()
	assert_bool(title.get_node("%StartChoice").visible).is_true()
	title.get_node("%SkipTutorialButton").grab_focus()
	await _confirm_with_a()
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/world.tscn")


func test_controller_a_starts_the_tutorial() -> void:
	world.queue_free()
	await frames(2)
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	await frames(5)
	var title := get_tree().current_scene
	title.get_node("%StartButton").grab_focus()
	await _confirm_with_a()
	# the tutorial is the default answer, so A twice is enough.
	await _confirm_with_a()
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/tutorial.tscn")


func test_controller_a_advances_to_next_day() -> void:
	var hud := world.get_node("HUD")
	hud.next_level = "res://scenes/world_2.tscn"
	hud.allow_day_advance = true
	hud.end_day(true)
	await frames(2)
	assert_str(hud.play_again_button.text).is_equal("Next Day")
	await _confirm_with_a()
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/world_2.tscn")
	assert_bool(get_tree().paused).is_false()


func test_controller_a_resumes_from_pause() -> void:
	var menu := world.get_node("PauseMenu")
	menu.pause_game()
	await frames(2)
	await _confirm_with_a()
	assert_bool(menu.visible).is_false()
	assert_bool(get_tree().paused).is_false()


func test_controller_dpad_moves_between_buttons() -> void:
	var menu := world.get_node("PauseMenu")
	menu.pause_game()
	await frames(2)
	var before := world.get_viewport().gui_get_focus_owner()
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_DPAD_DOWN
	press(button)
	await frames(2)
	release(button)
	assert_object(world.get_viewport().gui_get_focus_owner()).is_not_same(before)


func test_tap_y_rushes_only_on_release() -> void:
	recruit_all()
	squad.selected_type = Pikmin.Type.YELLOW
	var chosen := member(Pikmin.Type.YELLOW)
	var remaining := squad.squad.size() - squad.count_type(Pikmin.Type.YELLOW)
	chosen.global_position = player.global_position + Vector3.BACK
	aim.aim_target = player.global_position + Vector3(0, 0, -6)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_Y
	press(button)
	squad.update_rush(0.1)
	assert_int(chosen.state).is_equal(Pikmin.State.FOLLOWING)
	await frames(1)
	release(button)
	squad.update_rush(0.016)
	assert_int(chosen.state).is_equal(Pikmin.State.CHARGING)
	assert_int(squad.squad.size()).is_equal(remaining)
	assert_int(member(Pikmin.Type.RED).state).is_equal(Pikmin.State.FOLLOWING)
	assert_int(member(Pikmin.Type.BLUE).state).is_equal(Pikmin.State.FOLLOWING)


func test_hold_y_disbands_without_rushing() -> void:
	var chosen := member()
	squad.add_to_squad(chosen)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_Y
	press(button)
	squad.update_rush(0.25)
	await frames(1)
	squad.update_rush(0.25)
	assert_int(chosen.state).is_equal(Pikmin.State.IDLE)
	assert_int(squad.squad.size()).is_equal(0)
	await frames(1)
	release(button)
	squad.update_rush(0.016)
	assert_int(chosen.state).is_equal(Pikmin.State.IDLE)


func test_zl_faces_camera_ahead_without_moving_cursor() -> void:
	player.olimar.rotation.y = 1.2
	player.camera_pivot.rotation.y = -0.7
	var offset := aim.aim_offset
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value = 0.9
	Input.parse_input_event(trigger)
	Input.flush_buffered_events()
	player.set_physics_process(true)
	await frames(4)
	assert_float(player.camera_pivot.rotation.y).is_greater(-0.7)
	assert_float(player.camera_pivot.rotation.y).is_less(1.2)
	await frames(20)
	player.set_physics_process(false)
	trigger.axis_value = 0.0
	Input.parse_input_event(trigger)
	Input.flush_buffered_events()
	assert_float(player.camera_pivot.rotation.y).is_equal_approx(1.2, 0.001)
	assert_vector(aim.aim_offset).is_equal(offset)


func test_prompts_follow_last_input_even_while_paused() -> void:
	var menu := world.get_node("PauseMenu")
	menu.pause_game()
	await _tap_button(JOY_BUTTON_RIGHT_SHOULDER)
	var hint: Label = world.get_node("HUD/TypePanel/HBoxContainer/VBoxContainer/HintLabel")
	assert_str(hint.text).is_equal("L / R to switch")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Z
	press(key)
	await frames(1)
	release(key)
	assert_str(hint.text).is_equal("Z / C to switch")
	var drift := InputEventJoypadMotion.new()
	drift.axis = JOY_AXIS_LEFT_X
	drift.axis_value = 0.1
	Input.parse_input_event(drift)
	Input.flush_buffered_events()
	await frames(1)
	assert_str(hint.text).is_equal("Z / C to switch")
	drift.axis_value = 0.0
	Input.parse_input_event(drift)
	Input.flush_buffered_events()


func test_dpad_up_navigates_inside_onion_instead_of_closing() -> void:
	var menu := await _open_onion()
	await _tap_button(JOY_BUTTON_DPAD_DOWN)
	assert_bool(menu.amount.get_line_edit().has_focus()).is_true()
	await _tap_button(JOY_BUTTON_DPAD_UP)
	assert_bool(menu.panel.visible).is_true()
	assert_bool(menu.cards[menu.selected_color].has_focus()).is_true()


func test_onion_controller_selects_color_amount_and_withdraws() -> void:
	var menu := await _open_onion()
	menu.storage.stored[Pikmin.Type.BLUE] = 6
	await _tap_button(JOY_BUTTON_DPAD_RIGHT)
	assert_int(menu.selected_color).is_equal(Pikmin.Type.YELLOW)
	await _tap_button(JOY_BUTTON_DPAD_RIGHT)
	assert_int(menu.selected_color).is_equal(Pikmin.Type.BLUE)
	await _tap_button(JOY_BUTTON_DPAD_DOWN)
	assert_bool(menu.amount.get_line_edit().has_focus()).is_true()
	menu.amount.value = 2
	await _tap_button(JOY_BUTTON_DPAD_RIGHT)
	assert_int(int(menu.amount.value)).is_equal(3)
	await _tap_button(JOY_BUTTON_DPAD_DOWN)
	assert_bool(menu.withdraw_button.has_focus()).is_true()
	var before: int = menu.storage.count_field()
	await _confirm_with_a()
	assert_int(menu.storage.count_stored(Pikmin.Type.BLUE)).is_equal(3)
	assert_int(menu.storage.count_field()).is_equal(before + 3)


func test_onion_shoulders_skip_locked_colors() -> void:
	var onion := world.get_node("Onion")
	onion.supported_types.erase(Pikmin.Type.YELLOW)
	var menu := await _open_onion()
	await _tap_button(JOY_BUTTON_RIGHT_SHOULDER)
	assert_int(menu.selected_color).is_equal(Pikmin.Type.BLUE)
	assert_bool(menu.cards[Pikmin.Type.BLUE].has_focus()).is_true()
	await _tap_button(JOY_BUTTON_LEFT_SHOULDER)
	assert_int(menu.selected_color).is_equal(Pikmin.Type.RED)


func test_onion_controller_deposits_and_closes() -> void:
	recruit_all()
	var menu := await _open_onion()
	await _tap_button(JOY_BUTTON_DPAD_DOWN)
	menu.amount.value = 1
	await _tap_button(JOY_BUTTON_DPAD_DOWN)
	await _tap_button(JOY_BUTTON_DPAD_LEFT)
	assert_bool(menu.get_node("%Deposit").has_focus()).is_true()
	await _confirm_with_a()
	assert_int(menu.storage.count_stored(Pikmin.Type.RED)).is_equal(1)
	await _tap_button(JOY_BUTTON_B)
	assert_bool(menu.panel.visible).is_false()
	assert_bool(get_tree().paused).is_false()
	assert_bool(world.get_node("PauseMenu").visible).is_false()


func test_left_stick_navigates_pause_menu() -> void:
	var menu := world.get_node("PauseMenu")
	menu.pause_game()
	await frames(2)
	await _tap_stick(JOY_AXIS_LEFT_Y, 0.8)
	assert_bool(menu.restart_button.has_focus()).is_true()
	await _tap_stick(JOY_AXIS_LEFT_Y, -0.8)
	assert_bool(menu.resume_button.has_focus()).is_true()


func test_left_stick_selects_onion_color_amount_and_withdraws() -> void:
	var menu := await _open_onion()
	menu.storage.stored[Pikmin.Type.YELLOW] = 4
	await _tap_stick(JOY_AXIS_LEFT_X, 0.8)
	assert_int(menu.selected_color).is_equal(Pikmin.Type.YELLOW)
	await _tap_stick(JOY_AXIS_LEFT_Y, 0.8)
	assert_bool(menu.amount.get_line_edit().has_focus()).is_true()
	menu.amount.value = 1
	await _tap_stick(JOY_AXIS_LEFT_X, 0.8)
	assert_int(int(menu.amount.value)).is_equal(2)
	await _tap_stick(JOY_AXIS_LEFT_Y, 0.8)
	assert_bool(menu.withdraw_button.has_focus()).is_true()
	await _confirm_with_a()
	assert_int(menu.storage.count_stored(Pikmin.Type.YELLOW)).is_equal(2)


func _tap_stick(axis: int, value: float) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.axis = axis
	motion.axis_value = value
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	await frames(2)
	motion.axis_value = 0.0
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	await frames(3)


func test_gradual_stick_push_moves_one_menu_item() -> void:
	var menu := world.get_node("PauseMenu")
	menu.pause_game()
	await frames(2)
	await _noisy_stick_push(JOY_AXIS_LEFT_Y)
	assert_bool(menu.restart_button.has_focus()).is_true()


func test_stick_noise_changes_onion_amount_once() -> void:
	var menu := await _open_onion()
	await _tap_button(JOY_BUTTON_DPAD_DOWN)
	menu.amount.value = 5
	await _noisy_stick_push(JOY_AXIS_LEFT_X)
	assert_int(int(menu.amount.value)).is_equal(6)


func _noisy_stick_push(axis: int) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.axis = axis
	for value in [0.05, 0.15, 0.28, 0.42, 0.62, 0.65, 0.63, 0.66]:
		motion.axis_value = value
		Input.parse_input_event(motion)
		Input.flush_buffered_events()
		await frames(1)
	motion.axis_value = 0.0
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	await frames(3)


func _open_onion() -> CanvasLayer:
	var onion := world.get_node("Onion")
	player.global_position = onion.global_position + Vector3(0, 0.05, 1.5)
	await _tap_button(JOY_BUTTON_DPAD_UP)
	var menu: CanvasLayer = onion.get_node("Menu")
	assert_bool(menu.panel.visible).is_true()
	return menu


func _tap_button(index: int) -> void:
	var button := InputEventJoypadButton.new()
	button.button_index = index
	press(button)
	await frames(2)
	release(button)
	await frames(6)


func _confirm_with_a() -> void:
	await _tap_button(JOY_BUTTON_A)
