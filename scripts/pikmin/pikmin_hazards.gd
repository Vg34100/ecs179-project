class_name PikminHazards
extends Node

enum Effect { NONE, FIRE, WATER, ELECTRIC }

@export var danger_duration: float = 3.5
@export var rescue_grace: float = 1.0
@export var panic_speed: float = 5.0
var effect: Effect = Effect.NONE
var time_left: float = 0.0
var grace_left: float = 0.0
var escape_direction := Vector3.ZERO
var cue_time: float = 0.0

const DANGER_ICONS = [null,
	preload("res://assets/ui/danger_fire.svg"),
	preload("res://assets/ui/danger_water.svg"),
	preload("res://assets/ui/danger_electric.svg"),
]

@onready var pikmin: Pikmin = get_parent()
@onready var status: Label3D = $"../HazardStatus"
@onready var icon: Sprite3D = $"../DangerIcon"


func affect(kind: Effect, source: Vector3) -> void:
	var immune_type := [-1, Pikmin.Type.RED, Pikmin.Type.BLUE, Pikmin.Type.YELLOW]
	if kind == Effect.NONE or pikmin.pikmin_type == immune_type[kind]:
		return
	if grace_left > 0.0 or effect != Effect.NONE or pikmin.is_queued_for_deletion():
		return
	# leave the old job and squad so an unrelated formation update can't rescue us.
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.get_node("Squad").remove_from_squad(pikmin)
	pikmin.working.cancel()
	pikmin.carrying.cancel()
	pikmin.detach_from_enemy()
	pikmin.follow_target = null
	pikmin.state = Pikmin.State.PANICKING
	effect = kind
	time_left = danger_duration
	escape_direction = pikmin.global_position - source
	escape_direction.y = 0.0
	if escape_direction.length_squared() < 0.01:
		escape_direction = Vector3.BACK
	escape_direction = escape_direction.normalized()
	status.text = ["", "Burning!", "Drowning!", "Shocked!"][kind]
	status.modulate = [Color.WHITE, Color.ORANGE_RED, Color.DEEP_SKY_BLUE, Color.YELLOW][kind]
	status.show()
	icon.texture = DANGER_ICONS[kind]
	icon.modulate = Color.WHITE
	icon.show()
	cue_time = 0.0


func update(delta: float) -> void:
	grace_left = maxf(0.0, grace_left - delta)
	cue_time += delta
	if effect == Effect.NONE:
		return
	# The danger icon pulses faster as the rescue window runs out.
	icon.modulate.a = 0.65 + 0.35 * sin(cue_time * (12.0 if time_left < 1.0 else 6.0))
	icon.position.y = 1.1 + sin(cue_time * 6.0) * 0.05
	# leaving the source doesn't cure it. the whistle gives the player a rescue window.
	time_left -= delta
	if time_left <= 0.0:
		pikmin.get_bitten()


func get_velocity() -> Vector3:
	# electricity holds them in place; fire and water make them scatter.
	return Vector3.ZERO if effect == Effect.ELECTRIC else escape_direction * panic_speed


func rescue() -> void:
	effect = Effect.NONE
	time_left = 0.0
	grace_left = rescue_grace
	status.hide()
	icon.hide()
	pikmin.state = Pikmin.State.IDLE
	pikmin.velocity = Vector3.ZERO
