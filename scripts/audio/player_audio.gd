extends Node

@export var stride_length: float = 1.6
var distance_since_step: float = 0.0

func update_movement(delta: float, speed: float, grounded: bool) -> void:
	if not grounded or speed < 0.15:
		distance_since_step = 0.0
		return
	distance_since_step += speed * delta
	if distance_since_step >= stride_length:
		distance_since_step = fmod(distance_since_step, stride_length)
		GameAudio.play_at(&"footstep", (get_parent() as Node3D).global_position)
