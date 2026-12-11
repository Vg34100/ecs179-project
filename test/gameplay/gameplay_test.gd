extends "res://test/support/gameplay_fixture.gd"


func test_left_click_throws_one_pikmin() -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	await _check_throw_input(click)


func test_death_effect_enters_the_level_at_the_pikmin_position() -> void:
	var chosen := member()
	chosen.global_position = Vector3(7, 0.1, 6)
	var expected := chosen.global_position
	var observed := {}
	# Check the position as it enters, before _ready can start emitting particles.
	world.child_entered_tree.connect(func(node: Node):
		if node.name.begins_with("PikminDeath"):
			observed["position"] = node.global_position
	)
	chosen.get_bitten()
	assert_bool(observed.has("position")).is_true()
	assert_vector(observed.get("position", Vector3.ZERO)).is_equal(expected)


func test_controller_a_throws_one_pikmin() -> void:
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	await _check_throw_input(button)


func _check_throw_input(event: InputEvent) -> void:
	var chosen := member()
	squad.add_to_squad(chosen)
	assert_bool(InputMap.event_is_action(event, "throw")).is_true()
	press(event)
	player.set_physics_process(true)
	await frames(2)
	player.set_physics_process(false)
	release(event)
	assert_int(chosen.state).is_equal(Pikmin.State.THROWN)
	assert_int(squad.squad.size()).is_equal(0)
	assert_bool(Input.is_action_pressed("whistle")).is_false()


func test_q_whistle_recruits_and_releasing_hides_ring() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	key.keycode = KEY_Q
	await _check_whistle(key)


func test_controller_b_whistles() -> void:
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_B
	await _check_whistle(button)


func test_right_mouse_button_whistles() -> void:
	var button := InputEventMouseButton.new()
	button.button_index = MOUSE_BUTTON_RIGHT
	await _check_whistle(button)


func _check_whistle(event: InputEvent) -> void:
	var members := get_tree().get_nodes_in_group("pikmin")
	for index in range(members.size()):
		members[index].global_position = player.global_position + Vector3((index % 3 - 1) * 0.5, 0.05, floori(index / 3.0) * 0.5)
	aim.aim_offset = Vector3(0, 0, -3)
	aim.update_aim(Vector3.ZERO, 0.016)
	press(event)
	assert_bool(Input.is_action_pressed("whistle")).is_true()
	for tick in range(60):
		squad.update_whistle(1.0 / 60.0)
		await frames(1)
	assert_int(squad.squad.size()).is_equal(members.size())
	release(event)
	squad.update_whistle(0.016)
	assert_bool(player.get_node("WhistleRadius").visible).is_false()


func test_camera_rotation_does_not_steer_reticle() -> void:
	var offset := aim.aim_offset
	player.rotate_camera(Vector2(0.4, 0))
	aim.update_aim(Vector3.ZERO, 0.016)
	assert_vector(aim.aim_offset).is_equal(offset)


func test_right_stick_rotates_camera_without_steering_reticle() -> void:
	var offset := aim.aim_offset
	var yaw: float = player.camera_pivot.rotation.y
	InputHints.set_controller_mode(true)
	Input.action_press("look_right", 0.65)
	player.set_physics_process(true)
	await frames(8)
	player.set_physics_process(false)
	Input.action_release("look_right")
	assert_float(player.camera_pivot.rotation.y).is_less(yaw)
	assert_vector(aim.aim_offset).is_equal(offset)


func test_left_stick_aims_even_with_mouse_mode_on() -> void:
	var previous_mode := PlayerAim.mouse_aim
	PlayerAim.mouse_aim = true
	player.camera_pivot.rotation.y = 0.0
	var starting_distance := aim.aim_offset.length()
	var motion := InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_LEFT_Y
	motion.axis_value = 0.65
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	player.set_physics_process(true)
	await frames(6)
	var near_distance := aim.aim_offset.length()
	motion.axis_value = -0.65
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	await frames(6)
	player.set_physics_process(false)
	motion.axis_value = 0.0
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	PlayerAim.mouse_aim = previous_mode
	assert_float(near_distance).is_less(starting_distance - 0.5)
	assert_float(aim.aim_offset.length()).is_greater(near_distance + 0.5)


func test_switching_type_selects_a_pikmin_of_that_color() -> void:
	recruit_all()
	squad.cycle_type(1)
	assert_int(squad.selected_type).is_equal(Pikmin.Type.YELLOW)
	assert_int(squad.get_selected_pikmin().pikmin_type).is_equal(Pikmin.Type.YELLOW)


func test_rush_sends_every_selected_color_and_keeps_other_followers() -> void:
	recruit_all()
	var members := squad.squad.duplicate()
	squad.selected_type = Pikmin.Type.YELLOW
	aim.aim_target = player.global_position + Vector3(0, 0, -6)
	squad.charge()
	for pikmin in members:
		if pikmin.pikmin_type == Pikmin.Type.YELLOW:
			assert_int(pikmin.state).is_equal(Pikmin.State.CHARGING)
			assert_bool(squad.squad.has(pikmin)).is_false()
		else:
			assert_int(pikmin.state).is_equal(Pikmin.State.FOLLOWING)
			assert_bool(squad.squad.has(pikmin)).is_true()


func test_rush_with_no_selected_color_does_not_send_another_color() -> void:
	var blue := member(Pikmin.Type.BLUE)
	squad.add_to_squad(blue)
	squad.selected_type = Pikmin.Type.RED
	squad.charge()
	assert_int(blue.state).is_equal(Pikmin.State.FOLLOWING)
	assert_int(squad.squad.size()).is_equal(1)


func test_free_throw_lands_on_ground() -> void:
	var chosen := member()
	squad.add_to_squad(chosen)
	aim.aim_enemy = null
	aim.aim_obstacle = null
	aim.aim_target = player.global_position + Vector3(0, 0, 3)
	squad.throw_selected()
	assert_int(chosen.state).is_equal(Pikmin.State.THROWN)
	await frames(100)
	assert_int(chosen.state).is_not_equal(Pikmin.State.THROWN)
	assert_float(chosen.global_position.y).is_greater(-0.2)


func test_guided_throw_latches_and_attacks_a_moving_bulborb() -> void:
	var enemy := _make_enemy()
	player.global_position = Vector3(7, 0.01, 7)
	var chosen := member()
	squad.add_to_squad(chosen)
	aim.aim_offset = Vector3(0, 0, -4)
	aim.update_aim(Vector3.ZERO, 0.016)
	assert_object(aim.aim_enemy).is_same(enemy)
	squad.throw_selected()
	await frames(12)
	enemy.global_position.x += 0.7
	await frames(20)
	enemy.global_position.x += 0.7
	await frames(40)
	assert_int(chosen.state).is_equal(Pikmin.State.LATCHED)
	assert_vector(chosen.global_basis.get_scale()).is_equal_approx(Vector3.ONE, Vector3.ONE * 0.001)
	# the large enemy takes attack damage, not an initial landing hit.
	assert_int(enemy.health).is_equal(enemy.max_health)
	await frames(55)
	assert_int(enemy.health).is_less(enemy.max_health)


func test_whistle_detaches_a_rider() -> void:
	var enemy := _make_enemy()
	var chosen := member()
	chosen.attach_to_enemy(enemy, enemy.back_slots[0])
	recall(chosen)
	assert_int(chosen.state).is_equal(Pikmin.State.FOLLOWING)
	assert_object(chosen.get_parent()).is_same(world)
	assert_vector(chosen.scale).is_equal(Vector3.ONE)


func test_one_carrier_cannot_move_a_two_pikmin_treasure() -> void:
	var item := _make_treasure()
	_assign_carrier(member(), item, 0)
	await frames(10)
	var waiting := item.global_position
	await frames(30)
	assert_int(item.get_crew().size()).is_equal(1)
	assert_float(item.global_position.distance_to(waiting)).is_less(0.04)


func test_an_approaching_reservation_does_not_count_as_strength() -> void:
	var item := _make_treasure()
	_assign_carrier(member(), item, 0)
	await frames(10)
	var second := member(Pikmin.Type.YELLOW)
	second.global_position = item.global_position + Vector3(1.5, 0, 0)
	second.carrying.find_work()
	assert_object(second.carrying.target).is_same(item)
	assert_int(item.get_crew().size()).is_equal(1)


func test_two_carriers_move_the_treasure() -> void:
	var item := _make_treasure()
	_assign_carrier(member(), item, 0)
	_assign_carrier(member(Pikmin.Type.YELLOW), item, 1)
	var start := item.global_position
	await frames(60)
	assert_int(item.get_crew().size()).is_equal(2)
	assert_float(item.global_position.distance_to(start)).is_greater(0.3)


func test_recalling_carriers_clears_assignments_and_stops_treasure() -> void:
	var item := _make_treasure()
	var one := member()
	_assign_carrier(one, item, 0)
	_assign_carrier(member(Pikmin.Type.YELLOW), item, 1)
	await frames(20)
	recall(one)
	await frames(2)
	var stopped := item.global_position
	await frames(20)
	assert_float(item.global_position.distance_to(stopped)).is_less(0.04)
	assert_bool(item.has_space()).is_true()
	assert_object(one.carrying.target).is_null()


func test_delivery_rewards_once_and_keeps_carriers_alive() -> void:
	var item := _make_treasure()
	item.global_position = world.get_node("Ship/CollectionPoint").global_position - Vector3(1.3, 0, 0)
	var one := member()
	var two := member(Pikmin.Type.YELLOW)
	_assign_carrier(one, item, 0)
	_assign_carrier(two, item, 1)
	await frames(90)
	assert_bool(is_instance_valid(item)).is_false()
	assert_object(one.get_parent()).is_same(world)
	assert_object(two.get_parent()).is_same(world)
	assert_int(world.get_node("HUD").treasure_count).is_equal(1)
	await frames(20)
	assert_int(world.get_node("HUD").treasure_count).is_equal(1)


func test_food_delivery_produces_the_carriers_color() -> void:
	var onion := world.get_node("Onion")
	var food: Carryable = load("res://scenes/food.tscn").instantiate()
	world.add_child(food)
	food.global_position = onion.global_position + Vector3(1.1, 0.05, 0)
	var before := get_tree().get_nodes_in_group("pikmin").size()
	_assign_carrier(member(Pikmin.Type.BLUE), food, 0)
	await frames(90)
	assert_bool(is_instance_valid(food)).is_false()
	var blues := 0
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if pikmin.pikmin_type == Pikmin.Type.BLUE:
			blues += 1
	assert_int(get_tree().get_nodes_in_group("pikmin").size()).is_equal(before + 3)
	assert_int(blues).is_equal(5)


func test_main_level_does_not_include_test_encounters() -> void:
	var original: Node3D = auto_free(load("res://scenes/world.tscn").instantiate())
	assert_bool(original.has_node("DirtWall")).is_false()
	assert_bool(original.has_node("Flarlic")).is_false()


func _make_enemy() -> Enemy:
	var enemy: Enemy = load("res://scenes/bulborb.tscn").instantiate()
	world.add_child(enemy)
	enemy.set_physics_process(false)
	enemy.global_position = Vector3(7, 0.01, 3)
	return enemy


func _make_treasure() -> Carryable:
	var item: Carryable = load("res://scenes/treasure.tscn").instantiate()
	item.required_carriers = 2
	item.max_carriers = 2
	world.add_child(item)
	item.global_position = Vector3(7, 0.05, 2)
	return item


func _assign_carrier(pikmin: Pikmin, item: Carryable, slot: int) -> void:
	pikmin.global_position = item.get_slot_position(slot)
	pikmin.carrying.find_work()


func test_throw_pose_does_not_delay_launch_and_whistle_returns_to_idle() -> void:
	var chosen := member()
	squad.add_to_squad(chosen)
	squad.throw_selected()
	assert_int(chosen.state).is_equal(Pikmin.State.THROWN)
	assert_str(player.get_node("Actions").action).is_equal("Throw")
	player.get_node("Actions").update_movement(2.0, 0.01)
	assert_str(player.get_node("Actions").action).is_equal("Throw")
	player.get_node("Actions").update_movement(2.0, 0.35)
	assert_float(player.get_node("AnimationTree").get("parameters/Movement/blend_amount")).is_equal(1.0)
	Input.action_press("whistle")
	player.get_node("Actions").update_movement(0.0, 0.02)
	assert_str(player.get_node("Actions").action).is_equal("Whistle")
	Input.action_release("whistle")
	player.get_node("Actions").update_movement(0.0, 0.02)
	assert_str(player.get_node("Actions").action).is_empty()


func test_dismiss_charge_and_hurt_use_their_poses() -> void:
	var chosen := member()
	squad.add_to_squad(chosen)
	squad.dismiss_squad()
	assert_str(player.get_node("Actions").action).is_equal("Dismiss")
	squad.add_to_squad(chosen)
	squad.charge()
	assert_str(player.get_node("Actions").action).is_equal("Charge")
	player.get_hit(player.global_position + Vector3.RIGHT)
	assert_str(player.get_node("Actions").action).is_equal("Hurt")
	player.get_node("Actions").update_movement(3.0, 0.01)
	assert_str(player.get_node("Actions").action).is_equal("Hurt")


func test_empty_squad_punch_hits_one_enemy_in_front_and_has_a_cooldown() -> void:
	var front := _make_enemy()
	var behind := _make_enemy()
	front.global_position = player.global_position + Vector3(0, 0, -0.8)
	behind.global_position = player.global_position + Vector3(0, 0, 0.6)
	player.olimar.rotation.y = 0.0
	squad.throw_selected()
	assert_str(player.get_node("Actions").action).is_equal("Punch")
	assert_int(front.health).is_equal(front.max_health - 2)
	assert_int(behind.health).is_equal(behind.max_health)
	squad.throw_selected()
	assert_int(front.health).is_equal(front.max_health - 2)
	player.get_node("Actions").update_movement(0.0, 0.5)
	squad.throw_selected()
	assert_int(front.health).is_equal(front.max_health - 4)


func test_hazard_icon_disappears_when_rescued() -> void:
	var chosen := member(Pikmin.Type.YELLOW)
	chosen.hazards.affect(PikminHazards.Effect.FIRE, chosen.global_position + Vector3.LEFT)
	assert_bool(chosen.get_node("DangerIcon").visible).is_true()
	assert_str(chosen.get_node("DangerIcon").texture.resource_path).ends_with("danger_fire.svg")
	chosen.hazards.rescue()
	assert_bool(chosen.get_node("DangerIcon").visible).is_false()
	chosen.hazards.update(0.5)
	assert_bool(chosen.get_node("DangerIcon").visible).is_false()


func test_lock_brackets_follow_the_selected_enemy_and_hide_without_a_target() -> void:
	var enemy := _make_enemy()
	player.global_position = Vector3(7, 0.01, 7)
	aim.aim_offset = Vector3(0, 0, -4)
	aim.update_aim(Vector3.ZERO, 0.016)
	var marker: Sprite3D = player.get_node("LockOn")
	assert_bool(marker.visible).is_true()
	enemy.global_position.x += 0.4
	aim.update_aim(Vector3.ZERO, 0.016)
	assert_vector(marker.global_position).is_equal_approx(aim.aim_target + Vector3.UP * 0.6, Vector3.ONE * 0.001)
	player.global_position = Vector3(-60, 0, -60)
	aim.aim_offset = Vector3.ZERO
	aim.update_aim(Vector3.ZERO, 0.016)
	assert_bool(marker.visible).is_false()


func test_whistle_keeps_feet_walking_and_upper_body_uses_whistle_pose() -> void:
	var tree: AnimationTree = player.get_node("AnimationTree")
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var actions := player.get_node("Actions")
	var skeleton: Skeleton3D = player.get_node("Olimar/olimar/Skeleton3D")
	var foot := skeleton.find_bone("left_foot")
	var arm := skeleton.find_bone("right_arm")
	actions.update_movement(3.0, 0.2)
	tree.advance(0.04)
	var before := skeleton.get_bone_pose_rotation(foot)
	Input.action_press("whistle")
	actions.update_movement(3.0, 0.2)
	tree.advance(0.04)
	var after := skeleton.get_bone_pose_rotation(foot)
	assert_bool(before.is_equal_approx(after)).is_false()
	assert_str(actions.action).is_equal("Whistle")
	# Compare the actual pose against the source clips, not just animation names.
	var walk: Animation = player.animation_player.get_animation("Walk")
	var whistle: Animation = player.animation_player.get_animation("Whistle")
	var walk_foot_track: int = walk.find_track(NodePath("olimar/Skeleton3D:left_foot"), Animation.TYPE_ROTATION_3D)
	var whistle_arm_track: int = whistle.find_track(NodePath("olimar/Skeleton3D:right_arm"), Animation.TYPE_ROTATION_3D)
	# A newly activated clip starts at zero; the next step advances the walk by 4x.
	var foot_pose: Quaternion = walk.rotation_track_interpolate(walk_foot_track, 0.16)
	var arm_pose: Quaternion = whistle.rotation_track_interpolate(whistle_arm_track, 0.0)
	assert_bool(skeleton.get_bone_pose_rotation(foot).is_equal_approx(foot_pose)).is_true()
	assert_bool(skeleton.get_bone_pose_rotation(arm).is_equal_approx(arm_pose)).is_true()
	Input.action_release("whistle")
	actions.update_movement(0.0, 0.2)
	tree.advance(0.04)
	assert_float(tree.get("parameters/UpperBody/blend_amount")).is_equal(0.0)
	assert_float(tree.get("parameters/Movement/blend_amount")).is_equal(0.0)
