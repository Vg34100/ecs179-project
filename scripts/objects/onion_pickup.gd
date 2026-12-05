class_name OnionPickup
extends Carryable

@export_enum("Flarlic", "Colored Onion") var upgrade: int = 0
@export var unlock_type: Pikmin.Type = Pikmin.Type.YELLOW
@export var capacity_increase: int = 10
var applied: bool = false


func _ready() -> void:
	kind = Kind.UPGRADE
	super._ready()
