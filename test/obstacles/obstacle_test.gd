extends "res://test/support/gameplay_fixture.gd"


func test_whistle_cancels_wall_work_and_stops_damage() -> void:
	var wall = _make_obstacle("dirt_wall", Vector3.ZERO)
	var worker := member()
	worker.global_position = Vector3(0, 0.01, 0.9)
	assert_bool(worker.working.start_work(wall)).is_true()
	await frames(55)
	assert_int(wall.health).is_less(wall.max_health)
	recall(worker)
	assert_int(worker.state).is_equal(Pikmin.State.FOLLOWING)
	assert_object(worker.working.target).is_null()
	var health: int = wall.health
	await frames(60)
	assert_int(wall.health).is_equal(health)


func test_completed_wall_opens_and_releases_worker() -> void:
	var wall = _make_obstacle("dirt_wall", Vector3.ZERO)
	wall.health = 20
	var worker := member()
	worker.global_position = Vector3(0, 0.01, 0.9)
	worker.working.start_work(wall)
	await frames(220)
	assert_bool(wall.is_complete()).is_true()
	assert_bool(wall.get_node("Passage").disabled).is_true()
	assert_object(worker.working.target).is_null()


func test_all_colors_attempt_gate_but_only_yellow_damages_it() -> void:
	var gate = _make_obstacle("electric_gate")
	for color in range(3):
		assert_bool(gate.can_work(color)).is_true()
	gate.take_work(10, Pikmin.Type.RED)
	gate.take_work(10, Pikmin.Type.BLUE)
	assert_int(gate.health).is_equal(gate.max_health)
	gate.take_work(21, Pikmin.Type.YELLOW)
	assert_int(gate.current_stage).is_equal(2)


func test_gate_shock_clears_squad_and_work_assignment() -> void:
	var gate = _make_obstacle("electric_gate")
	var red := member()
	red.global_position = gate.global_position + Vector3(0, 0.01, 0.65)
	squad.add_to_squad(red)
	assert_bool(red.working.start_work(gate)).is_true()
	await frames(8)
	assert_int(red.hazards.effect).is_equal(PikminHazards.Effect.ELECTRIC)
	assert_int(red.state).is_equal(Pikmin.State.PANICKING)
	assert_bool(squad.squad.has(red)).is_false()
	assert_object(red.working.target).is_null()


func test_yellow_worker_is_immune_and_damages_live_gate() -> void:
	var gate = _make_obstacle("electric_gate")
	var yellow := member(Pikmin.Type.YELLOW)
	yellow.global_position = gate.global_position + Vector3(0, 0.01, 0.65)
	yellow.working.start_work(gate)
	await frames(60)
	assert_int(yellow.hazards.effect).is_equal(PikminHazards.Effect.NONE)
	assert_int(gate.health).is_less(gate.max_health)


func test_whistle_rescues_a_shocked_pikmin() -> void:
	var gate = _make_obstacle("electric_gate")
	var red := member()
	red.global_position = gate.global_position + Vector3(0, 0.01, 0.65)
	await frames(8)
	recall(red)
	assert_int(red.state).is_equal(Pikmin.State.FOLLOWING)
	assert_int(red.hazards.effect).is_equal(PikminHazards.Effect.NONE)
	assert_bool(red.get_node("HazardStatus").visible).is_false()


func test_unrescued_shock_is_fatal_even_after_leaving_gate() -> void:
	var gate = _make_obstacle("electric_gate")
	var blue := member(Pikmin.Type.BLUE)
	blue.global_position = gate.global_position + Vector3(0, 0.01, 0.65)
	await frames(8)
	blue.global_position = Vector3(0, 0.05, 12)
	await frames(220)
	assert_bool(is_instance_valid(blue)).is_false()


func test_live_gate_pushes_olimar_back_against_movement() -> void:
	_make_obstacle("electric_gate")
	player.global_position = Vector3(6, 0.05, 1)
	player.get_node("CameraPivot").rotation.y = 0.0
	player.set_physics_process(true)
	Input.action_press("move_forward")
	# acceleration changes when contact happens, so wait for the actual hit.
	for tick in range(60):
		await frames(1)
		if player.knockback_time > 0.0:
			break
	await frames(1)
	assert_float(player.knockback_time).is_greater(0.0)
	assert_float(player.get_real_velocity().z).is_greater(0.0)


func test_broken_gate_opens_and_stops_shocking() -> void:
	var gate = _make_obstacle("electric_gate")
	gate.take_work(999, Pikmin.Type.YELLOW)
	var red := member()
	red.global_position = gate.global_position + Vector3(0, 0.05, 0.65)
	player.global_position = red.global_position
	await frames(5)
	assert_bool(gate.get_node("Passage").disabled).is_true()
	assert_int(red.hazards.effect).is_equal(PikminHazards.Effect.NONE)
	assert_float(player.knockback_time).is_equal(0.0)


func test_fire_vent_allows_olimar_and_vulnerable_pikmin_through_while_off() -> void:
	await _check_passage("fire_geyser", Pikmin.Type.BLUE)


func test_water_vent_allows_olimar_and_vulnerable_pikmin_through_while_off() -> void:
	await _check_passage("water_geyser", Pikmin.Type.RED)


func _check_passage(name: String, color: int) -> void:
	var hazard = _make_obstacle(name, Vector3(13, 0, 8))
	hazard.inactive_duration = 5.0
	hazard.set_active(false)
	assert_int(hazard.collision_layer).is_equal(0)
	assert_bool(hazard.get_node("Passage").disabled).is_true()
	assert_float(hazard.get_node("Visuals").position.y).is_less(0.0)
	player.global_position = Vector3(13, 0.05, 9.2)
	player.get_node("CameraPivot").rotation.y = 0.0
	player.set_physics_process(true)
	Input.action_press("move_forward")
	for tick in range(60):
		await frames(1)
		if player.global_position.z < 7.3:
			break
	Input.action_release("move_forward")
	player.set_physics_process(false)
	assert_float(player.global_position.z).is_less(7.3)
	assert_float(player.knockback_time).is_equal(0.0)
	var pikmin := member(color)
	pikmin.global_position = Vector3(13, 0.05, 9.2)
	pikmin.follow(player, Vector3.ZERO)
	for tick in range(90):
		await frames(1)
		if pikmin.global_position.z < 7.8:
			break
	assert_float(pikmin.global_position.z).is_less(7.8)
	assert_int(pikmin.hazards.effect).is_equal(PikminHazards.Effect.NONE)


func test_fire_cycles_on_and_off() -> void:
	await _check_cycle("fire_geyser")


func test_water_cycles_on_and_off() -> void:
	await _check_cycle("water_geyser")


func _check_cycle(name: String) -> void:
	var hazard = _make_obstacle(name)
	hazard.inactive_duration = 0.5
	hazard.active_duration = 0.5
	hazard.set_active(false)
	await frames(33)
	assert_bool(hazard.active).is_true()
	await frames(33)
	assert_bool(hazard.active).is_false()


func test_fire_only_panics_vulnerable_colors() -> void:
	await _check_immunity_and_panic("fire_geyser", Pikmin.Type.RED, Pikmin.Type.BLUE)


func test_water_only_panics_vulnerable_colors() -> void:
	await _check_immunity_and_panic("water_geyser", Pikmin.Type.BLUE, Pikmin.Type.RED)


func _check_immunity_and_panic(name: String, safe_type: int, unsafe_type: int) -> void:
	var hazard = _active_geyser(name)
	var safe := member(safe_type)
	var unsafe := member(unsafe_type)
	safe.global_position = hazard.global_position + Vector3(-0.2, 0.01, 0)
	unsafe.global_position = hazard.global_position + Vector3(0.2, 0.01, 0)
	await frames(2)
	assert_int(safe.hazards.effect).is_equal(PikminHazards.Effect.NONE)
	assert_int(unsafe.state).is_equal(Pikmin.State.PANICKING)
	assert_bool(unsafe.get_node("HazardStatus").visible).is_true()
	var start := unsafe.global_position
	await frames(15)
	assert_float(unsafe.global_position.distance_to(start)).is_greater(0.5)


func test_every_color_can_damage_fire_while_on_or_off() -> void:
	_check_damage("fire_geyser")


func test_every_color_can_damage_water_while_on_or_off() -> void:
	_check_damage("water_geyser")


func _check_damage(name: String) -> void:
	var hazard = _active_geyser(name)
	for color in range(3):
		assert_bool(hazard.can_work(color)).is_true()
		hazard.take_work(1, color)
	assert_int(hazard.health).is_equal(27)
	hazard.set_active(false)
	for color in range(3):
		hazard.take_work(1, color)
	assert_int(hazard.health).is_equal(24)


func test_whistle_cures_burning_with_a_short_grace_period() -> void:
	await _check_rescue("fire_geyser", Pikmin.Type.BLUE)


func test_whistle_cures_drowning_with_a_short_grace_period() -> void:
	await _check_rescue("water_geyser", Pikmin.Type.RED)


func _check_rescue(name: String, color: int) -> void:
	var hazard = _active_geyser(name)
	var pikmin := member(color)
	pikmin.global_position = hazard.global_position
	await frames(2)
	assert_int(pikmin.state).is_equal(Pikmin.State.PANICKING)
	recall(pikmin)
	assert_int(pikmin.hazards.effect).is_equal(PikminHazards.Effect.NONE)
	assert_int(pikmin.state).is_equal(Pikmin.State.FOLLOWING)
	pikmin.global_position = hazard.global_position
	await frames(6)
	assert_int(pikmin.hazards.effect).is_equal(PikminHazards.Effect.NONE)
	pikmin.global_position = Vector3(0, 0.05, 12)
	await frames(70)
	pikmin.global_position = hazard.global_position
	await frames(2)
	assert_int(pikmin.state).is_equal(Pikmin.State.PANICKING)


func test_uncured_burning_is_fatal_after_escape() -> void:
	await _check_uncured("fire_geyser", Pikmin.Type.BLUE)


func test_uncured_drowning_is_fatal_after_escape() -> void:
	await _check_uncured("water_geyser", Pikmin.Type.RED)


func _check_uncured(name: String, color: int) -> void:
	var hazard = _active_geyser(name)
	var pikmin := member(color)
	pikmin.global_position = hazard.global_position
	await frames(2)
	pikmin.global_position = Vector3(0, 0.05, 12)
	await frames(220)
	assert_bool(is_instance_valid(pikmin)).is_false()


func test_cleared_fire_does_not_restart_or_harm_pikmin() -> void:
	await _check_cleared("fire_geyser", Pikmin.Type.BLUE)


func test_cleared_water_does_not_restart_or_harm_pikmin() -> void:
	await _check_cleared("water_geyser", Pikmin.Type.RED)


func _check_cleared(name: String, color: int) -> void:
	var hazard = _active_geyser(name)
	hazard.take_work(999, color)
	var pikmin := member(color)
	pikmin.global_position = hazard.global_position
	await frames(65)
	assert_bool(hazard.is_complete()).is_true()
	assert_bool(hazard.active).is_false()
	assert_int(pikmin.hazards.effect).is_equal(PikminHazards.Effect.NONE)


func _make_obstacle(name: String, point := Vector3(6, 0, 0)) -> Variant:
	var obstacle = load("res://scenes/obstacles/%s.tscn" % name).instantiate()
	world.add_child(obstacle)
	obstacle.global_position = point
	return obstacle


func _active_geyser(name: String) -> Variant:
	var hazard = _make_obstacle(name, Vector3(13, 0, 8))
	hazard.active_duration = 10.0
	hazard.set_active(true)
	return hazard
