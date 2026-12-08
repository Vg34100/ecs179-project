extends CharacterBody3D

@export var jump_velocity: float = 5.0
@export var move_speed: float = 6.0
@export var acceleration: float = 24.0
@export var deceleration: float = 36.0
@export var rotation_speed: float = 12.0
@export var stick_look_speed: float = 2.5
@export var mouse_sensitivity: float = 0.003
@export var max_health: int = 5

var knockback := Vector3.ZERO
var knockback_time: float = 0.0

var health: int = 0
var camera_turn: Tween

@onready var camera_pivot: Node3D = $CameraPivot
@onready var olimar: Node3D = $Olimar
@onready var animation_player: AnimationPlayer = $Olimar/AnimationPlayer
@onready var aim: PlayerAim = $Aim
@onready var squad: PlayerSquad = $Squad

signal died

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	animation_player.play("Idle")
	var music := get_node_or_null("BackgroundMusic") as AudioStreamPlayer
	if music != null and music.stream is AudioStreamOggVorbis:
		var track := music.stream as AudioStreamOggVorbis
		track.loop = true
	
	health = max_health


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if aim.mouse_aim and not Input.is_action_pressed("camera_drag"):
			aim.move_cursor(event.relative, camera_pivot.rotation.y)
		else:
			rotate_camera(event.relative * mouse_sensitivity)


func _physics_process(delta: float) -> void:
	squad.remove_deleted_members()

	var look_input := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	rotate_camera(look_input * stick_look_speed * delta)
	if Input.is_action_just_pressed("look_ahead"):
		look_ahead()

	# Move along the ground relative to the camera's horizontal direction.
	var move_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(move_input.x, 0.0, move_input.y)
	direction = direction.rotated(Vector3.UP, camera_pivot.rotation.y)
	var horizontal := Vector2(velocity.x, velocity.z)
	var target := Vector2(direction.x, direction.z) * move_speed
	var rate := acceleration if target.length_squared() > 0.0 else deceleration
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	if direction.length_squared() > 0.01:
		squad.formation_heading = lerp_angle(squad.formation_heading, atan2(-direction.x, -direction.z), minf(rotation_speed * delta, 1.0))
	if knockback_time > 0.0:
		knockback_time = maxf(0.0, knockback_time - delta)
		velocity.x = knockback.x
		velocity.z = knockback.z

	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		squad.wave_jump()
	move_and_slide()

	if direction.length_squared() > 0.0:
		olimar.rotation.y = lerp_angle(olimar.rotation.y, atan2(-direction.x, -direction.z), minf(rotation_speed * delta, 1.0))

	var horizontal_velocity := Vector2(get_real_velocity().x, get_real_velocity().z)
	var animation := "Walk" if horizontal_velocity.length() > 0.01 else "Idle"
	if animation_player.current_animation != animation:
		animation_player.play(animation, 0.15, 4.0 if animation == "Walk" else 1.0)

	# Aim first so both actions use the circle shown in this frame.
	aim.update_aim(direction, delta)
	aim.update_trajectory()
	if Input.is_action_just_pressed("dismiss"):
		squad.dismiss_squad()
	if Input.is_action_just_pressed("previous_type"):
		squad.cycle_type(-1)
	if Input.is_action_just_pressed("next_type"):
		squad.cycle_type(1)
	if Input.is_action_just_pressed("throw"):
		squad.throw_selected()
	if Input.is_action_just_pressed("charge"):
		squad.charge()
	squad.update_rush(delta)
	squad.update_whistle(delta)
	$PlayerAudio.update_movement(delta, horizontal_velocity.length(), is_on_floor())


func rotate_camera(amount: Vector2) -> void:
	if amount.length_squared() > 0.0 and camera_turn != null:
		# Manual camera input takes over from the look-ahead turn.
		camera_turn.kill()
	camera_pivot.rotation.y -= amount.x
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - amount.y, deg_to_rad(-70.0), deg_to_rad(-7.0)
	)


func look_ahead() -> void:
	if camera_turn != null:
		camera_turn.kill()
	# Use the shortest turn, even when the angles cross -180 / 180 degrees.
	var target := camera_pivot.rotation.y + angle_difference(camera_pivot.rotation.y, olimar.rotation.y)
	camera_turn = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	camera_turn.tween_property(camera_pivot, "rotation:y", target, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func get_hit(source: Vector3) -> void:
	if knockback_time > 0.0 or health <= 0:
		return
	var direction := global_position - source
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		direction = Vector3.BACK
	# a brief push wins over movement input.
	knockback = direction.normalized() * 7.0
	knockback_time = 0.25
	health -= 1
	if health <= 0:
		died.emit()

# get_hit was already implemented, and anything with get_bitten
# can get attacked by enemies, so I just made get_bitten call get_hit
func get_bitten(source: Vector3) -> void:
	get_hit(source)
