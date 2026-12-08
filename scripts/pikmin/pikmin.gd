class_name Pikmin
extends CharacterBody3D

enum Type { RED, YELLOW, BLUE }

# just the color for now. each type uses the same movement and combat.
@export var pikmin_type: Type = Type.RED

enum State { IDLE, FOLLOWING, THROWN, ATTACKING, LATCHED, MOVING_TO_CARRY, CARRYING, WORKING, PANICKING, CHARGING }

@export var jump_velocity: float = 4.5
@export var move_speed: float = 8.0
@export var acceleration: float = 24.0
@export var start_distance: float = 0.9
@export var stop_distance: float = 0.3
@export var reaction_delay: float = 0.15
@export var catchup_bonus: float = 3.0
@export var separation_radius: float = 0.55
@export var separation_speed: float = 2.5

@export var attack_damage: int = 5
@export var attack_interval: float = 0.8
@export var attack_range: float = 1.2
@export var guidance_speed_limit: float = 14.0

# Added this exclusively for the red pikmin
# because attack damage affects obstacles too. Maybe we 
# can separate different types of bonuses later if we add
# rock pikmin.
@export var enemy_damage_bonus: int = 0

var throw_target: Enemy
var flight_time_left: float = 0.0
var attack_target: Enemy
var attack_timer: float = 0.0
var latch_allowed: bool = true
var follow_target: Node3D
var follow_offset := Vector3.ZERO
var state: State = State.IDLE
var is_catching_up: bool = false
var follow_timer: float = 0.0
var jump_timer: float = -1.0
var charge_point := Vector3.ZERO
var charge_time: float = 0.0

@onready var hazards: PikminHazards = $Hazards
@onready var working: PikminWorking = $Working
@onready var carrying: PikminCarrying = $Carrying
@onready var model: Node3D = $Model
@onready var animation_player: AnimationPlayer = $Model/Visual/AnimationPlayer


func _ready() -> void:
	animation_player.play("Idle")
	animation_player.get_animation("Attack").loop_mode = Animation.LOOP_LINEAR
	animation_player.get_animation("Carry").loop_mode = Animation.LOOP_LINEAR


func _physics_process(delta: float) -> void:
	hazards.update(delta)
	if is_queued_for_deletion():
		return
	carrying.update(delta)
	if state != State.FOLLOWING:
		jump_timer = -1.0
	working.update(delta)
	if state == State.CARRYING:
		update_animation()
		return

	if state == State.LATCHED:
		if is_instance_valid(attack_target) and attack_target.state != Enemy.State.DEAD:
			attack(delta)
			update_animation()
		else:
			detach_from_enemy()
		return

	if state != State.THROWN:
		var desired_velocity := Vector3.ZERO
		if state == State.FOLLOWING:
			if is_instance_valid(follow_target):
				desired_velocity = get_follow_velocity(delta)
			else:
				stop_following()

		if state == State.ATTACKING:
			desired_velocity = get_attack_velocity(delta)
		if state == State.MOVING_TO_CARRY:
			desired_velocity = carrying.get_velocity()
		if state == State.WORKING:
			desired_velocity = working.get_velocity(delta)
		if state == State.PANICKING:
			desired_velocity = hazards.get_velocity()
		if state == State.CHARGING:
			desired_velocity = get_charge_velocity(delta)

		velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)
		if desired_velocity.length_squared() > 0.01:
			var facing := atan2(-desired_velocity.x, -desired_velocity.z)
			model.rotation.y = lerp_angle(model.rotation.y, facing, minf(10.0 * delta, 1.0))

	if state == State.THROWN:
		update_throw_guidance(delta)

	if state == State.THROWN or not is_on_floor():
		velocity += get_gravity() * delta
	update_wave_jump(delta)
	var was_falling := velocity.y < 0.0
	var landing_sound_played := false
	move_and_slide()
	if state == State.THROWN and was_falling:
		for index in range(get_slide_collision_count()):
			var collision := get_slide_collision(index)
			var enemy := collision.get_collider() as Enemy
			if enemy != null and enemy.state != Enemy.State.DEAD:
				if collision.get_normal().y > 0.5:
					GameAudio.play_at(&"landing", global_position)
					landing_sound_played = true
					enemy.receive_landing(self, collision.get_position(), latch_allowed)
				elif latch_allowed:
					GameAudio.play_at(&"landing", global_position)
					landing_sound_played = true
					start_attacking(enemy)
				break
	if state == State.THROWN and is_on_floor():
		if not landing_sound_played:
			GameAudio.play_at(&"landing", global_position)
		if not working.start_landing_work():
			var enemy := find_nearby_enemy() if latch_allowed else null
			if enemy != null:
				start_attacking(enemy)
			else:
				stop_following()
	update_animation()


func get_follow_velocity(delta: float) -> Vector3:
	var offset := follow_offset
	var squad_node := follow_target.get_node_or_null("Squad") as PlayerSquad
	if squad_node != null:
		offset = offset.rotated(Vector3.UP, squad_node.formation_heading)
	var direction := follow_target.global_position + offset - global_position
	direction.y = 0.0
	var distance := direction.length()

	# Wait for a real gap before chasing; stop at a smaller distance.
	# Having two distances keeps tiny target changes from restarting movement.
	if not is_catching_up:
		if distance > start_distance:
			follow_timer += delta
		else:
			follow_timer = 0.0
		if follow_timer >= reaction_delay:
			is_catching_up = true
	elif distance <= stop_distance:
		is_catching_up = false
		follow_timer = 0.0

	if not is_catching_up:
		return get_separation_velocity()

	# Slow down on approach rather than running full speed into the slot.
	var max_speed := move_speed + catchup_bonus * clampf((distance - 2.0) / 4.0, 0.0, 1.0)
	var speed := minf(max_speed, distance * 4.0)
	return (direction.normalized() * speed + get_separation_velocity()).limit_length(max_speed)


func get_separation_velocity() -> Vector3:
	var repulsion := Vector3.ZERO
	for node in get_tree().get_nodes_in_group("pikmin"):
		var other := node as Pikmin
		if other == null or other == self or other.state != State.FOLLOWING:
			continue
		var away := global_position - other.global_position
		if absf(away.y) > 0.6:
			continue
		away.y = 0.0
		var distance := away.length()
		if distance >= separation_radius:
			continue
		if distance < 0.001:
			away = Vector3.RIGHT if get_instance_id() > other.get_instance_id() else Vector3.LEFT
		repulsion += away.normalized() * (1.0 - distance / separation_radius)
	return (repulsion * separation_speed).limit_length(separation_speed)


func follow(target: Node3D, offset: Vector3) -> void:
	working.cancel()
	carrying.cancel()
	if state in [State.ATTACKING, State.LATCHED]:
		detach_from_enemy()
	if follow_target != target or state != State.FOLLOWING:
		jump_timer = -1.0
		is_catching_up = false
		follow_timer = 0.0
	follow_target = target
	follow_offset = offset
	state = State.FOLLOWING


func stop_following() -> void:
	jump_timer = -1.0
	working.cancel()
	carrying.cancel()
	follow_target = null
	state = State.IDLE
	collision_mask = 1
	is_catching_up = false
	follow_timer = 0.0
	velocity.x = 0.0
	velocity.z = 0.0


func update_animation() -> void:
	if state == State.THROWN:
		return

	var horizontal_velocity := Vector2(get_real_velocity().x, get_real_velocity().z)
	var animation := "Walk" if horizontal_velocity.length() > 0.15 else "Idle"
	if state == State.CARRYING:
		animation = "Carry"
	if state == State.LATCHED or (state in [State.ATTACKING, State.WORKING] and animation == "Idle"):
		animation = "Attack"
	if state == State.PANICKING:
		animation = "Hurt" if hazards.effect == PikminHazards.Effect.ELECTRIC else "Run"
	if animation_player.current_animation != animation or not animation_player.is_playing():
		animation_player.play(animation, 0.1, 4.0 if animation in ["Walk", "Run"] else 1.0)


func launch(throw_velocity: Vector3, allow_latch: bool = true) -> void:
	jump_timer = -1.0
	working.cancel()
	carrying.cancel()
	detach_from_enemy()
	latch_allowed = allow_latch
	collision_mask = 5
	follow_target = null
	state = State.THROWN
	is_catching_up = false
	follow_timer = 0.0
	velocity = throw_velocity
	model.rotation.y = atan2(-velocity.x, -velocity.z)
	animation_player.play("Throw", 0.1)
	GameAudio.play_at(&"pikmin_throw", global_position)


func find_nearby_enemy() -> Enemy:
	var closest: Enemy = null
	var best_distance: float = 1.8
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.state == Enemy.State.DEAD:
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			closest = enemy
	return closest


func start_attacking(enemy: Enemy) -> void:
	jump_timer = -1.0
	working.cancel()
	carrying.cancel()
	detach_from_enemy()
	follow_target = null
	attack_target = enemy
	attack_timer = 0.0
	state = State.ATTACKING
	collision_mask = 1


func get_attack_velocity(delta: float) -> Vector3:
	if not is_instance_valid(attack_target) or attack_target.state == Enemy.State.DEAD:
		stop_following()
		return Vector3.ZERO
	var direction := attack_target.global_position - global_position
	direction.y = 0.0
	if direction.length() > attack_range:
		return direction.normalized() * minf(move_speed, direction.length() * 3.0)
	if is_on_floor():
		attack(delta)
	return Vector3.ZERO


func attack(delta: float) -> void:
	attack_timer += delta
	if attack_timer >= attack_interval:
		attack_timer -= attack_interval
		GameAudio.play_at(&"attack", global_position)
		attack_target.take_damage(attack_damage + enemy_damage_bonus)


func attach_to_enemy(enemy: Enemy, slot: Node3D) -> void:
	jump_timer = -1.0
	working.cancel()
	carrying.cancel()
	attack_target = enemy
	follow_target = null
	attack_timer = 0.0
	state = State.LATCHED
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	reparent(slot, true)
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	model.rotation = Vector3.ZERO
	animation_player.play("Attack", 0.1)


func detach_from_enemy() -> void:
	jump_timer = -1.0
	throw_target = null
	flight_time_left = 0.0
	if state == State.LATCHED:
		reparent(get_tree().current_scene, true)
		rotation = Vector3.ZERO
		scale = Vector3.ONE
	attack_target = null
	state = State.IDLE
	collision_layer = 2
	collision_mask = 1


func can_be_bitten() -> bool:
	return not is_queued_for_deletion() and state in [
		State.IDLE, State.FOLLOWING, State.ATTACKING,
		State.MOVING_TO_CARRY, State.CARRYING, State.WORKING, 
		State.PANICKING, State.CHARGING
	]


func get_bitten() -> void:
	if is_queued_for_deletion():
		return
	var effect := preload("res://scenes/effects/pikmin_death.tscn").instantiate()
	effect.pikmin_color = [Color("ef2b30"), Color("ffe735"), Color("287df5")][pikmin_type]
	var level := get_tree().current_scene
	# Place it before _ready starts the puff, so particles don't begin at world zero.
	effect.position = level.to_local(global_position)
	level.add_child(effect)
	get_tree().call_group("game_hud", "record_pikmin_death")
	GameAudio.play_at(&"death", global_position)
	working.cancel()
	carrying.cancel()
	detach_from_enemy()
	queue_free()
	# check after this death finishes, including other deaths in the same frame.
	get_tree().call_group_flags(SceneTree.GROUP_CALL_DEFERRED, "onions", "restore_extinct_types")


func guide_to(enemy: Enemy, flight_time: float) -> void:
	throw_target = enemy
	flight_time_left = flight_time


func update_throw_guidance(delta: float) -> void:
	if not is_instance_valid(throw_target) or throw_target.state == Enemy.State.DEAD:
		throw_target = null
		return

	# Keep aiming at the original enemy even if Olimar selects another one.
	var destination := throw_target.get_aim_point()
	var target_velocity := throw_target.get_real_velocity()
	var remaining := maxf(flight_time_left, 0.1)
	var correction := (destination - global_position) / remaining
	var horizontal := Vector2(correction.x + target_velocity.x, correction.z + target_velocity.z)
	horizontal = horizontal.limit_length(guidance_speed_limit)
	velocity.x = horizontal.x
	velocity.z = horizontal.y

	# Adjust the arc only during the planned flight. Then let gravity finish
	# the landing, while horizontal guidance keeps up with the moving body.
	if flight_time_left > 0.0:
		var time := maxf(flight_time_left, delta)
		var vertical := (destination.y - global_position.y) / time - get_gravity().y * (time + delta) * 0.5
		velocity.y = clampf(vertical, -12.0, 12.0)
		flight_time_left = maxf(0.0, flight_time_left - delta)
	if horizontal.length_squared() > 0.01:
		model.rotation.y = atan2(-velocity.x, -velocity.z)


func schedule_jump(delay: float) -> void:
	if state == State.FOLLOWING and jump_timer < 0.0:
		jump_timer = maxf(delay, 0.0)


func update_wave_jump(delta: float) -> void:
	if state != State.FOLLOWING or not is_instance_valid(follow_target):
		jump_timer = -1.0
		return
	if jump_timer < 0.0:
		return
	jump_timer -= delta
	if jump_timer <= 0.0:
		jump_timer = -1.0
		if is_on_floor():
			velocity.y = jump_velocity

# Sets the charging state
func charge_to(point: Vector3) -> void:
	jump_timer = -1.0
	working.cancel()
	carrying.cancel()
	detach_from_enemy()
	follow_target = null
	charge_point = point
	charge_time = 0.0
	state = State.CHARGING
	collision_mask = 1

# Carries out the charge
func get_charge_velocity(delta: float) -> Vector3:
	charge_time += delta
	var direction := charge_point - global_position
	direction.y = 0.0
	# Timeout for the charge
	if direction.length() > 1.2 and charge_time < 5.0:
		return direction.normalized() * move_speed
	# Arrived. Idle already finds items and obstacles,
	# so manual check for enemies
	var enemy := find_nearby_enemy()
	if enemy != null:
		start_attacking(enemy)
	else:
		stop_following()
	return Vector3.ZERO
