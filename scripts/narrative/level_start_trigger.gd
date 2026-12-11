extends Node

@export var use_cutscene: bool = false
@export var sequence: NarrativeSequence

func _ready() -> void:
	call_deferred("start_sequence")

func start_sequence() -> void:
	if sequence != null:
		if use_cutscene:
			var cutscene_manager = get_parent().get_node("CutsceneManager")
			if cutscene_manager == null:
				push_warning("No CutsceneManager found in this level.")
				return

			cutscene_manager.play_cutscene(sequence)
		else:
			var narrative_manager = get_parent().get_node("NarrativeManager")
			narrative_manager.play_sequence(sequence)
