extends Node

@export var sequence: NarrativeSequence
@onready var cutscene_manager = get_parent().get_node("CutsceneManager")

func _ready() -> void:
	call_deferred("start_sequence")

func start_sequence() -> void:
	if sequence != null:
		cutscene_manager.play_cutscene(sequence)
