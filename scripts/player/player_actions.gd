extends Node
# Walking drives the feet. Commands blend onto the upper body without stopping it.

var action_time: float = 0.0
var punch_cooldown: float = 0.0
var action: StringName = &""
var action_clip: AnimationNodeAnimation

@onready var player: CharacterBody3D = get_parent()
@onready var animations: AnimationPlayer = $"../Olimar/AnimationPlayer"
@onready var animation_tree: AnimationTree = $"../AnimationTree"


func _ready() -> void:
	# Each player gets its own action clip, rather than changing the shared resource.
	animation_tree.tree_root = animation_tree.tree_root.duplicate(true)
	action_clip = animation_tree.tree_root.get_node("Action")
	animation_tree.set("parameters/WalkSpeed/scale", 4.0)


func update_movement(speed: float, delta: float) -> void:
	punch_cooldown = maxf(0.0, punch_cooldown - delta)
	action_time = maxf(0.0, action_time - delta)
	var movement: float = animation_tree.get("parameters/Movement/blend_amount")
	animation_tree.set("parameters/Movement/blend_amount", move_toward(movement, 1.0 if speed > 0.01 else 0.0, delta * 10.0))
	if action_time <= 0.0:
		if Input.is_action_pressed("whistle"):
			if action != &"Whistle":
				start_clip(&"Whistle", 1.0)
			action = &"Whistle"
		else:
			action = &""
	var blend: float = animation_tree.get("parameters/UpperBody/blend_amount")
	animation_tree.set("parameters/UpperBody/blend_amount", move_toward(blend, 0.0 if action == &"" else 1.0, delta * 12.0))


func play_command(animation: String, duration: float = 0.35) -> void:
	if action_time > 0.0 and action == &"Hurt" and animation != "Hurt":
		return
	action_time = duration
	action = StringName(animation)
	start_clip(action, animations.get_animation(animation).length / duration)


func start_clip(animation: StringName, speed: float) -> void:
	action_clip.animation = animation
	animation_tree.set("parameters/ActionSpeed/scale", speed)
	animation_tree.set("parameters/ActionSeek/seek_request", 0.0)


func punch() -> void:
	if punch_cooldown > 0.0 or (action_time > 0.0 and action == &"Hurt"):
		return
	punch_cooldown = 0.45
	play_command("Punch", 0.4)
	# A weak fallback: one nearby enemy in front, not everything around Olimar.
	var forward: Vector3 = -player.get_node("Olimar").global_basis.z.normalized()
	var closest: Enemy
	var distance := 1.25
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.state == Enemy.State.DEAD:
			continue
		var offset: Vector3 = enemy.global_position - player.global_position
		if absf(offset.y) > 1.0:
			continue
		offset.y = 0.0
		if offset.length() < distance and (offset.length() < 0.1 or offset.normalized().dot(forward) > 0.4):
			closest = enemy
			distance = offset.length()
	if closest != null:
		closest.take_damage(2) # normal Pikmin hits do 5; keep the punch weaker.
		GameAudio.play_at(&"attack", closest.global_position)
