class_name DialogueTrigger3D
extends Area3D
#trigger dialogue first time area is entered
@export var sequence: NarrativeSequence
@onready var narrative_manager = get_tree().current_scene.get_node("NarrativeManager")

var triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if triggered:
		return
	
	if body.is_in_group("player"):
		triggered = true
		narrative_manager.play_sequence(sequence)
