extends "res://test/support/gameplay_fixture.gd"


func before_test() -> void:
	await super.before_test()
	var tutorial: Node3D = load("res://scenes/tutorial.tscn").instantiate()
	world.queue_free()
	await frames(2)
	get_tree().root.add_child(tutorial)
	use_world(tutorial)
	await frames(2)


func test_starts_on_the_first_lesson_without_a_timer() -> void:
	assert_int(world.lesson_index).is_equal(0)
	assert_bool(world.get_node("HUD/DayPanel").visible).is_false()


func test_running_to_the_ring_moves_to_the_next_lesson() -> void:
	player.global_position = world.get_node("%MoveSpot").global_position
	await frames(5)
	assert_float(world.next_lesson_time).is_greater(0.0)
	await frames(120)
	assert_str(world.lesson_id()).is_equal("camera")


func test_every_lesson_can_be_shown_and_checked() -> void:
	for index in world.LESSONS.size():
		world.start_lesson(index)
		world.is_lesson_done()
		world.get_marker_spot()
		assert_bool(world.LESSONS[index].keys.is_empty()).is_false()
		assert_bool(world.LESSONS[index].pad.is_empty()).is_false()


func test_finishing_a_lesson_opens_its_gate() -> void:
	world.start_lesson(2)
	world.finish_lesson()
	await frames(70)
	assert_object(world.get_node_or_null("Gates/GateA")).is_null()


func test_onion_lesson_stores_yellow_pikmin() -> void:
	world.start_lesson(12)
	assert_int(world.storage.count_stored(Pikmin.Type.YELLOW)).is_equal(3)
	assert_bool(world.storage.is_unlocked(Pikmin.Type.YELLOW)).is_true()


func test_losing_every_pikmin_does_not_get_the_player_stuck() -> void:
	world.start_lesson(world.FIRST_ENEMY_LESSON)
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		pikmin.get_bitten()
	await frames(5)
	assert_int(world.storage.count_field(Pikmin.Type.RED)).is_greater_equal(world.MIN_RED_PIKMIN)


func test_player_cannot_die_in_the_tutorial() -> void:
	for hit in 10:
		player.knockback_time = 0.0
		player.get_hit(player.global_position + Vector3.BACK)
		await frames(2)
	assert_int(player.health).is_greater(0)
	assert_bool(world.hud.day_over).is_false()


func test_treasure_does_not_end_the_tutorial_early() -> void:
	world.hud.treasure_total = 1
	world.get_node("%Ship").treasure_collected.emit()
	assert_bool(world.hud.day_over).is_false()


func test_finishing_leads_to_day_one() -> void:
	world.finish_tutorial()
	assert_str(world.hud.play_again_button.text).is_equal("Start Day 1")
	world.hud.play_again()
	await frames(5)
	use_world(get_tree().current_scene)
	assert_str(world.scene_file_path).is_equal("res://scenes/world.tscn")


func test_pause_menu_can_skip_to_day_one() -> void:
	world.get_node("PauseMenu").pause_game()
	var skip: Button = world.get_node("PauseMenu/%SkipButton")
	assert_bool(skip.visible).is_true()
	skip.pressed.emit()
	await frames(5)
	use_world(get_tree().current_scene)
	assert_bool(get_tree().paused).is_false()
	assert_str(world.scene_file_path).is_equal("res://scenes/world.tscn")
