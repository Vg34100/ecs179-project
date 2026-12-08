extends "res://test/support/gameplay_fixture.gd"

var onion: Node3D
var storage: OnionStorage


func before_test() -> void:
	await super.before_test()
	onion = world.get_node("Onion")
	storage = onion.get_node("Storage")
	player.global_position = onion.global_position + Vector3(0, 0.05, 1.5)
	recruit_all()


func test_deposit_and_withdraw_preserve_population() -> void:
	var before := storage.count_field()
	assert_int(storage.deposit(squad, Pikmin.Type.RED, 2)).is_equal(2)
	assert_int(storage.count_field()).is_equal(before - 2)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(2)
	assert_int(storage.withdraw(squad, Pikmin.Type.RED, 1)).is_equal(1)
	assert_int(storage.count_field()).is_equal(before - 1)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(1)


func test_zero_and_negative_transfer_amounts_are_rejected() -> void:
	for amount in [0, -1]:
		assert_int(storage.deposit(squad, Pikmin.Type.RED, amount)).is_equal(0)
		assert_int(storage.withdraw(squad, Pikmin.Type.RED, amount)).is_equal(0)
	assert_int(storage.count_field()).is_equal(10)


func test_only_following_pikmin_are_deposited() -> void:
	for pikmin in squad.squad.duplicate():
		if pikmin.pikmin_type == Pikmin.Type.RED:
			squad.remove_from_squad(pikmin)
	assert_int(storage.deposit(squad, Pikmin.Type.RED, 6)).is_equal(0)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(0)


func test_transfers_require_the_player_to_be_near_onion() -> void:
	storage.stored[Pikmin.Type.RED] = 2
	player.global_position.x += 10
	assert_int(storage.deposit(squad, Pikmin.Type.RED, 1)).is_equal(0)
	assert_int(storage.withdraw(squad, Pikmin.Type.RED, 1)).is_equal(0)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(2)


func test_full_field_blocks_withdrawal() -> void:
	storage.stored[Pikmin.Type.RED] = 3
	storage.field_limit = storage.count_field()
	assert_int(storage.withdraw(squad, Pikmin.Type.RED, 3)).is_equal(0)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(3)


func test_withdrawal_uses_only_remaining_field_space() -> void:
	storage.stored[Pikmin.Type.RED] = 5
	storage.field_limit = storage.count_field() + 1
	assert_int(storage.withdraw(squad, Pikmin.Type.RED, 99)).is_equal(1)
	assert_int(storage.count_field()).is_equal(storage.field_limit)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(4)


func test_same_frame_deposit_and_withdrawal_respect_cap() -> void:
	storage.field_limit = storage.count_field()
	assert_int(storage.deposit(squad, Pikmin.Type.RED, 1)).is_equal(1)
	assert_int(storage.withdraw(squad, Pikmin.Type.RED, 99)).is_equal(1)
	assert_int(storage.count_field()).is_equal(storage.field_limit)
	assert_int(storage.count_stored(Pikmin.Type.RED)).is_equal(0)


func test_food_overflow_is_stored_instead_of_lost() -> void:
	storage.field_limit = storage.count_field()
	onion.produce_pikmin(Pikmin.Type.BLUE, 3)
	assert_int(storage.count_field()).is_equal(storage.field_limit)
	assert_int(storage.count_stored(Pikmin.Type.BLUE)).is_equal(3)


func test_food_uses_majority_supported_color_and_inspector_order_for_ties() -> void:
	var crew: Array[Pikmin] = []
	crew.append(member())
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if pikmin.pikmin_type == Pikmin.Type.BLUE:
			crew.append(pikmin)
	assert_int(onion.choose_type(crew)).is_equal(Pikmin.Type.BLUE)
	crew.pop_back()
	assert_int(onion.choose_type(crew)).is_equal(Pikmin.Type.RED)
	onion.supported_types.assign([Pikmin.Type.RED])
	assert_int(onion.choose_type(crew)).is_equal(Pikmin.Type.RED)


func test_flarlic_increases_capacity_only_once() -> void:
	var pickup := _make_pickup("flarlic")
	var before := storage.field_limit
	assert_bool(onion.receive_upgrade(pickup)).is_true()
	assert_int(storage.field_limit).is_equal(before + 10)
	assert_bool(onion.receive_upgrade(pickup)).is_false()
	assert_int(storage.field_limit).is_equal(before + 10)


func test_flarlic_stops_at_maximum_capacity() -> void:
	storage.field_limit = 95
	assert_bool(onion.receive_upgrade(_make_pickup("flarlic"))).is_true()
	assert_int(storage.field_limit).is_equal(100)


func test_yellow_onion_unlocks_stored_pikmin_and_applies_once() -> void:
	_check_unlock("yellow_onion_pickup", Pikmin.Type.YELLOW)


func test_blue_onion_unlocks_stored_pikmin_and_applies_once() -> void:
	_check_unlock("blue_onion_pickup", Pikmin.Type.BLUE)


func _check_unlock(scene: String, color: int) -> void:
	onion.supported_types.assign([Pikmin.Type.RED])
	assert_int(storage.withdraw(squad, color, 1)).is_equal(0)
	var pickup := _make_pickup(scene)
	assert_bool(onion.receive_upgrade(pickup)).is_true()
	assert_bool(storage.is_unlocked(color)).is_true()
	assert_int(storage.count_stored(color)).is_equal(3)
	assert_int(storage.withdraw(squad, color, 2)).is_equal(2)
	assert_int(storage.count_stored(color)).is_equal(1)
	assert_bool(onion.receive_upgrade(pickup)).is_false()
	assert_int(storage.count_stored(color)).is_equal(1)


func test_upgrades_are_not_counted_as_treasure() -> void:
	var before: int = world.get_node("HUD").count_treasure()
	_make_pickup("flarlic")
	_make_pickup("yellow_onion_pickup")
	assert_int(world.get_node("HUD").count_treasure()).is_equal(before)


func test_carried_flarlic_is_delivered_and_releases_carrier() -> void:
	var item := _make_pickup("flarlic")
	item.global_position = onion.global_position + Vector3(1.2, 0.05, 0)
	var carrier := member()
	squad.remove_from_squad(carrier)
	carrier.global_position = item.get_slot_position(0)
	carrier.carrying.find_work()
	var before := storage.field_limit
	await frames(90)
	assert_bool(is_instance_valid(item)).is_false()
	assert_int(storage.field_limit).is_equal(before + 10)
	assert_object(carrier.get_parent()).is_same(world)
	assert_int(world.get_node("HUD").treasure_count).is_equal(0)
	assert_bool(world.get_node("HUD").day_over).is_false()


func test_f_opens_menu_and_escape_closes_only_that_menu() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F
	key.keycode = KEY_F
	await _check_menu_input(key)


func test_controller_dpad_up_opens_onion_menu() -> void:
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_DPAD_UP
	await _check_menu_input(button)


func _check_menu_input(event: InputEvent) -> void:
	press(event)
	await frames(2)
	var menu := onion.get_node("Menu")
	assert_bool(menu.panel.visible).is_true()
	assert_bool(get_tree().paused).is_true()
	release(event)
	var escape := InputEventKey.new()
	escape.physical_keycode = KEY_ESCAPE
	escape.keycode = KEY_ESCAPE
	press(escape)
	await frames(2)
	assert_bool(menu.panel.visible).is_false()
	assert_bool(world.get_node("PauseMenu").visible).is_false()
	assert_bool(get_tree().paused).is_false()
	release(escape)


func test_restart_resets_storage_capacity_and_population() -> void:
	storage.field_limit = 40
	storage.stored[Pikmin.Type.RED] = 3
	world.get_node("HUD").play_again()
	await frames(5)
	use_world(get_tree().current_scene)
	var fresh: OnionStorage = world.get_node("Onion/Storage")
	assert_int(fresh.field_limit).is_equal(20)
	assert_dict(fresh.stored).is_empty()
	assert_int(get_tree().get_nodes_in_group("pikmin").size()).is_equal(10)


func _make_pickup(scene: String) -> OnionPickup:
	var pickup: OnionPickup = load("res://scenes/%s.tscn" % scene).instantiate()
	world.add_child(pickup)
	return pickup


func test_progression_demo_starts_with_red_only_and_smaller_capacity() -> void:
	get_tree().change_scene_to_file("res://scenes/progression_demo.tscn")
	await frames(5)
	use_world(get_tree().current_scene)
	assert_int(get_tree().get_nodes_in_group("pikmin").size()).is_equal(6)
	assert_int(world.get_node("Onion").supported_types.size()).is_equal(1)
	assert_int(world.get_node("Onion/Storage").field_limit).is_equal(10)
