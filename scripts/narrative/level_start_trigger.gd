extends Node

@export var sequence: NarrativeSequence
@onready var narrative_manager = get_parent().get_node("NarrativeManager")

func _ready() -> void:
	call_deferred("start_sequence")

func start_sequence() -> void:
	if sequence != null:
		narrative_manager.play_sequence(sequence)
