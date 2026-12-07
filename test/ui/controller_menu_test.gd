extends "res://test/support/gameplay_fixture.gd"


func test_controller_a_starts_the_game() -> void:
	world.queue_free()
	await frames(2)
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	await frames(5)
	var title := get_tree().current_scene
	title.get_node("%StartButton").grab_focus()
	await _confirm_with_a()
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/world.tscn")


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


func _confirm_with_a() -> void:
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	assert_bool(InputMap.event_is_action(button, "ui_accept")).is_true()
	press(button)
	await frames(2)
	release(button)
	await frames(6)
