extends Obstacle


func can_work(_pikmin_type: int) -> bool:
	# every color tries. only yellow can work safely and damage the gate.
	return not is_complete()


func take_work(amount: int, pikmin_type: int) -> void:
	if pikmin_type == Pikmin.Type.YELLOW:
		super.take_work(amount, pikmin_type)


func _physics_process(_delta: float) -> void:
	if is_complete():
		return
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if touches(pikmin):
			pikmin.hazards.affect(PikminHazards.Effect.ELECTRIC, global_position)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and touches(player):
		player.get_hit(global_position)


func get_work_position(from: Vector3) -> Vector3:
	var local := to_local(from)
	return to_global(Vector3(clampf(local.x, -1.05, 1.05), 0, 0.6 if local.z >= 0 else -0.6))
