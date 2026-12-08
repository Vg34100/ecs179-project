extends Node3D

signal upgrade_received(title: String, detail: String, pikmin_type: int)

@export var collection_radius: float = 0.8
@export var supported_types: Array[Pikmin.Type] = [
	Pikmin.Type.RED, Pikmin.Type.YELLOW, Pikmin.Type.BLUE,
]

# scenes are shared; reproduction only needs to choose the color.
const PIKMIN_SCENES = {
	Pikmin.Type.RED: preload("res://scenes/red_pikmin.tscn"),
	Pikmin.Type.YELLOW: preload("res://scenes/yellow_pikmin.tscn"),
	Pikmin.Type.BLUE: preload("res://scenes/blue_pikmin.tscn"),
}

var spawn_index: int = 0

@onready var storage: OnionStorage = $Storage
@onready var animation_player: AnimationPlayer = $Visual/AnimationPlayer


func _ready() -> void:
	animation_player.play("Idle")
	# check once after the level's starting pikmin have entered the scene.
	call_deferred("restore_extinct_types")


func restore_extinct_types() -> int:
	# A deferred rescue can arrive while we're leaving this level.
	if not is_inside_tree() or is_queued_for_deletion():
		return 0
	if get_tree().paused:
		return 0
	var restored := 0
	for color in supported_types:
		# workers and stored pikmin count too. an empty squad isn't extinction.
		if storage.count_field(color) > 0 or storage.count_stored(color) > 0:
			continue
		# one starter outside, or in storage if other colors fill the field.
		storage.receive_food(color, 1)
		var color_name: String = ["red", "yellow", "blue"][color]
		var detail := "One replacement Pikmin is waiting outside."
		if storage.count_stored(color) > 0:
			detail = "Field full. One replacement is in Onion storage."
		upgrade_received.emit("Replacement %s Pikmin!" % color_name, detail, color)
		restored += 1
	if restored > 0:
		animation_player.play("SeedSpit")
		animation_player.queue("Idle")
	return restored


func accepts(kind: Carryable.Kind) -> bool:
	return kind == Carryable.Kind.UPGRADE or (kind == Carryable.Kind.FOOD and not supported_types.is_empty())


func receive(item: Carryable, crew: Array[Pikmin]) -> bool:
	if not accepts(item.kind):
		return false
	if item.kind == Carryable.Kind.UPGRADE:
		return receive_upgrade(item as OnionPickup, crew)
	produce_pikmin(choose_type(crew), item.seed_yield)
	animation_player.clear_queue()
	animation_player.play("ReceiveFood")
	animation_player.queue("SeedSpit")
	animation_player.queue("Idle")
	return true


func choose_type(crew: Array[Pikmin]) -> Pikmin.Type:
	var counts: Dictionary = {}
	for pikmin in crew:
		# colors this onion hasn't unlocked can't be produced yet.
		if supported_types.has(pikmin.pikmin_type):
			counts[pikmin.pikmin_type] = counts.get(pikmin.pikmin_type, 0) + 1
	var chosen_type := supported_types[0]
	var highest_count := 0
	# ties, or no supported carriers, use the inspector order for now.
	for candidate in supported_types:
		var count: int = counts.get(candidate, 0)
		if count > highest_count:
			highest_count = count
			chosen_type = candidate
	return chosen_type


func produce_pikmin(pikmin_type: Pikmin.Type, amount: int) -> void:
	storage.receive_food(pikmin_type, amount)


func spawn_pikmin(pikmin_type: Pikmin.Type) -> Pikmin:
	var pikmin: Pikmin = PIKMIN_SCENES[pikmin_type].instantiate()
	# instant leaf pikmin for now. seed flight and plucking can go here later.
	var angle := spawn_index * 2.4
	var radius := 1.8 + 0.35 * (spawn_index % 3)
	spawn_index += 1
	var offset := Vector3(cos(angle), 0.0, sin(angle)) * radius
	get_tree().current_scene.add_child(pikmin)
	pikmin.global_position = $CollectionPoint.global_position + offset + Vector3.UP * 0.1
	return pikmin


func receive_upgrade(pickup: OnionPickup, crew: Array[Pikmin] = []) -> bool:
	if pickup == null or pickup.applied:
		return false
	# the same item must never apply its reward twice.
	pickup.applied = true
	var title := ""
	var detail := ""
	var portrait := -1
	if pickup.upgrade == 0:
		var previous_limit := storage.field_limit
		storage.field_limit = mini(storage.maximum_limit, storage.field_limit + maxi(0, pickup.capacity_increase))
		title = "Flarlic collected!"
		detail = "+%d field slots. Limit: %d → %d" % [storage.field_limit - previous_limit, previous_limit, storage.field_limit]
		if storage.field_limit == previous_limit:
			detail = "Field limit is already at its maximum: %d." % storage.field_limit
	else:
		var was_unlocked := storage.is_unlocked(pickup.unlock_type)
		# at the cap, replace one carrier so the new color is usable right away.
		if storage.room_left() == 0 and storage.count_field(pickup.unlock_type) == 0 and not crew.is_empty():
			var carrier := crew[0]
			carrier.carrying.cancel()
			var player := get_tree().get_first_node_in_group("player")
			if player != null:
				player.get_node("Squad").remove_from_squad(carrier)
			carrier.remove_from_group("pikmin")
			carrier.queue_free()
		storage.unlock(pickup.unlock_type)
		portrait = pickup.unlock_type
		var color: String = ["Red", "Yellow", "Blue"][pickup.unlock_type]
		title = "%s Pikmin unlocked!" % color if not was_unlocked else "%s Onion collected!" % color
		detail = "3 starters added. Extra Pikmin go into Onion storage."
	animation_player.play("ReceiveFood")
	if pickup.upgrade != 0:
		animation_player.queue("SeedSpit")
	animation_player.queue("Idle")
	upgrade_received.emit(title, detail, portrait)
	# replacing a carrier can also remove the last of its old color.
	call_deferred("restore_extinct_types")
	return true
