class_name PikminWorking
extends Node

@export var search_radius: float = 2.0
var target: Obstacle
var requested: Obstacle
var timer: float = 0.0
var search_timer: float = 0.0
var approach_time: float = 0.0

@onready var pikmin: Pikmin = get_parent()


func update(delta: float) -> void:
	if pikmin.state == Pikmin.State.WORKING:
		if not is_instance_valid(target) or not target.can_work(pikmin.pikmin_type):
			cancel()
	elif pikmin.state == Pikmin.State.IDLE and pikmin.is_on_floor():
		search_timer -= delta
		if search_timer <= 0.0:
			search_timer = 0.25
			find_work()


func find_work() -> void:
	var closest: Obstacle = null
	var distance := search_radius
	for node in get_tree().get_nodes_in_group("obstacles"):
		var obstacle := node as Obstacle
		if not obstacle.can_work(pikmin.pikmin_type):
			continue
		var offset := obstacle.get_work_position(pikmin.global_position) - pikmin.global_position
		if absf(offset.y) > 0.8:
			continue
		offset.y = 0.0
		if offset.length() < distance:
			distance = offset.length()
			closest = obstacle
	if closest != null:
		start_work(closest)


func start_work(obstacle: Obstacle) -> bool:
	if not is_instance_valid(obstacle) or not obstacle.can_work(pikmin.pikmin_type):
		return false
	cancel()
	pikmin.carrying.cancel()
	pikmin.detach_from_enemy()
	target = obstacle
	pikmin.follow_target = null
	pikmin.state = Pikmin.State.WORKING
	pikmin.collision_mask = 1
	return true


func start_landing_work() -> bool:
	if not is_instance_valid(requested):
		return false
	var obstacle := requested
	requested = null
	var offset := obstacle.get_work_position(pikmin.global_position) - pikmin.global_position
	if offset.length() > search_radius:
		return false
	return start_work(obstacle)


func get_velocity(delta: float) -> Vector3:
	if not is_instance_valid(target):
		return Vector3.ZERO
	var direction := target.get_work_position(pikmin.global_position) - pikmin.global_position
	direction.y = 0.0
	if direction.length() > 0.2:
		approach_time += delta
		# straight movement can get stuck. release the job so recall still works.
		if approach_time > 5.0:
			cancel()
			return Vector3.ZERO
		return direction.normalized() * minf(pikmin.move_speed, direction.length() * 4.0)
	approach_time = 0.0
	if pikmin.is_on_floor():
		timer += delta
		if timer >= pikmin.attack_interval:
			timer -= pikmin.attack_interval
			GameAudio.play_at(&"attack", pikmin.global_position)
			target.take_work(pikmin.attack_damage, pikmin.pikmin_type)
	return Vector3.ZERO


func cancel() -> void:
	# follow, throwing and death all clear the same work assignment.
	target = null
	requested = null
	timer = 0.0
	approach_time = 0.0
	search_timer = 0.5
	if pikmin.state == Pikmin.State.WORKING:
		pikmin.state = Pikmin.State.IDLE
