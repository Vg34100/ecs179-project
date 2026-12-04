extends Node3D
# the regular level keeps all three colors. this version tests unlocking them.

func _ready() -> void:
	$Onion.supported_types.assign([Pikmin.Type.RED])
	$Onion/Storage.field_limit = 10
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if pikmin.pikmin_type != Pikmin.Type.RED:
			pikmin.remove_from_group("pikmin")
			pikmin.queue_free()
