extends Obstacle

@export var effect: PikminHazards.Effect = PikminHazards.Effect.FIRE
@export var active_model: PackedScene
@export var inactive_model: PackedScene
@export var active_duration: float = 2.0
@export var inactive_duration: float = 3.0
@export var starts_active: bool = false

var active: bool = false
var cycle_time: float = 0.0


func _ready() -> void:
	super._ready()
	set_active(starts_active)


func can_work(_pikmin_type: int) -> bool:
	# immunity changes the danger, not whether a pikmin tries the job.
	return not is_complete()


func _physics_process(delta: float) -> void:
	if is_complete():
		return
	cycle_time -= delta
	if cycle_time <= 0.0:
		set_active(not active)
	if active:
		for pikmin in get_tree().get_nodes_in_group("pikmin"):
			if touches(pikmin):
				pikmin.hazards.affect(effect, global_position)


func set_active(value: bool) -> void:
	if is_complete():
		return
	active = value
	cycle_time = maxf(0.1, active_duration if active else inactive_duration)
	show_model(active_model if active else inactive_model)
	update_label()


func take_work(amount: int, _pikmin_type: int) -> void:
	if is_complete():
		return
	health = maxi(0, health - maxi(0, amount))
	if is_complete():
		active = false
		show_model(stages[0])
		completed.emit()
	elif animation_player != null:
		animation_player.play("Hit")
		if active:
			animation_player.queue("Pulse")
	update_label()


func update_label() -> void:
	$Progress.text = "Cleared" if is_complete() else "%s: %d / %d" % ["On" if active else "Off", health, max_health]


func get_work_position(from: Vector3) -> Vector3:
	var direction := to_local(from)
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		direction = Vector3.BACK
	return to_global(direction.normalized() * 0.45)
