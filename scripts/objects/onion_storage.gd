class_name OnionStorage
extends Node

@export var field_limit: int = 20
@export var maximum_limit: int = 100

var stored: Dictionary = {}
@onready var onion: Node3D = get_parent()


func is_unlocked(pikmin_type: int) -> bool:
	return onion.get("supported_types").has(pikmin_type)


func count_stored(pikmin_type: int) -> int:
	return stored.get(pikmin_type, 0)


func count_field(pikmin_type: int = -1) -> int:
	var count := 0
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if not pikmin.is_queued_for_deletion() and (pikmin_type == -1 or pikmin.pikmin_type == pikmin_type):
			count += 1
	return count


func can_interact(squad: PlayerSquad) -> bool:
	return is_instance_valid(squad) and squad.player.global_position.distance_to(onion.global_position) <= 3.0


func deposit(squad: PlayerSquad, pikmin_type: int, amount: int) -> int:
	if not can_interact(squad) or not is_unlocked(pikmin_type) or amount <= 0:
		return 0
	var moved := 0
	# only followers go in. active workers and airborne pikmin stay outside.
	for pikmin in squad.squad.duplicate():
		if moved >= amount:
			break
		if not is_instance_valid(pikmin) or pikmin.is_queued_for_deletion():
			continue
		if pikmin.pikmin_type != pikmin_type or pikmin.state != Pikmin.State.FOLLOWING:
			continue
		squad.remove_from_squad(pikmin)
		# remove the group now; queue_free finishes at the end of the frame.
		pikmin.remove_from_group("pikmin")
		pikmin.queue_free()
		stored[pikmin_type] = count_stored(pikmin_type) + 1
		moved += 1
	return moved


func withdraw(squad: PlayerSquad, pikmin_type: int, amount: int) -> int:
	if not can_interact(squad) or not is_unlocked(pikmin_type) or amount <= 0:
		return 0
	var moved := mini(mini(amount, count_stored(pikmin_type)), room_left())
	for index in range(moved):
		var pikmin: Pikmin = onion.call("spawn_pikmin", pikmin_type)
		squad.add_to_squad(pikmin)
	stored[pikmin_type] = count_stored(pikmin_type) - moved
	return moved


func room_left() -> int:
	# counting the whole group includes workers, riders and airborne pikmin.
	return maxi(0, field_limit - count_field())


func receive_food(pikmin_type: int, amount: int) -> void:
	var outside := mini(maxi(0, amount), room_left())
	for index in range(outside):
		onion.call("spawn_pikmin", pikmin_type)
	# overflow stays in the onion instead of silently losing the reward.
	stored[pikmin_type] = count_stored(pikmin_type) + maxi(0, amount - outside)


func unlock(pikmin_type: int) -> void:
	var types: Array = onion.get("supported_types")
	if not types.has(pikmin_type):
		types.append(pikmin_type)
	# starters come outside first. only overflow goes into storage.
	receive_food(pikmin_type, 3)
