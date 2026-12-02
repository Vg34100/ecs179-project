class_name Obstacle
extends StaticBody3D

signal completed

@export var max_health: int = 60
@export_enum("Any:-1", "Red:0", "Yellow:1", "Blue:2") var required_type: int = -1
@export var stages: Array[PackedScene] = []

var health: int
var current_stage: int = 3
var animation_player: AnimationPlayer


func _ready() -> void:
	health = max_health
	find_animation()
	update_label()


func is_complete() -> bool:
	return health <= 0


func can_work(pikmin_type: int) -> bool:
	return not is_complete() and (required_type == -1 or required_type == pikmin_type)


func take_work(amount: int, pikmin_type: int) -> void:
	if not can_work(pikmin_type):
		return
	health = maxi(0, health - maxi(0, amount))
	# four models share one origin, so a swap keeps the wall in place.
	var next_stage := ceili(float(health) / max_health * 3.0)
	if next_stage != current_stage:
		current_stage = next_stage
		show_model(stages[current_stage])
	elif animation_player != null and animation_player.has_animation("Hit"):
		animation_player.play("Hit")
	update_label()
	if is_complete():
		# open the passage after this physics step.
		$Passage.set_deferred("disabled", true)
		completed.emit()


func update_label() -> void:
	var types := ["Red", "Yellow", "Blue"]
	var allowed: String = "Any" if required_type == -1 else types[required_type]
	$Progress.text = "Open" if is_complete() else "%s: %d / %d" % [allowed, health, max_health]


func find_animation() -> void:
	animation_player = $Visuals.find_child("AnimationPlayer", true, false)
	if animation_player == null:
		return
	for loop in ["Energized", "Pulse"]:
		if animation_player.has_animation(loop) and not is_complete():
			animation_player.get_animation(loop).loop_mode = Animation.LOOP_LINEAR
			animation_player.play(loop)
			break


func get_aim_point() -> Vector3:
	return $WorkPoint.global_position


func get_work_position(from: Vector3) -> Vector3:
	# approach the side we landed on instead of walking through the wall.
	var local := to_local(from)
	return to_global(Vector3(clampf(local.x, -1.05, 1.05), 0, 0.9 if local.z >= 0 else -0.9))


func show_model(scene: PackedScene) -> void:
	var old_model := $Visuals.get_child(0)
	$Visuals.remove_child(old_model)
	old_model.queue_free()
	$Visuals.add_child(scene.instantiate())
	find_animation()


func touches(body: Node3D) -> bool:
	# group checks also find carriers, whose regular collision layer is disabled.
	var point: Vector3 = $Danger.to_local(body.global_position + Vector3.UP * 0.25)
	var half_size: Vector3 = $Danger/CollisionShape3D.shape.size * 0.5
	return absf(point.x) <= half_size.x and absf(point.y) <= half_size.y and absf(point.z) <= half_size.z
