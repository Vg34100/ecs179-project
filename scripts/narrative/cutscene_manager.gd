extends Node
#Controls animations, which can play alongside dialogue

@onready var cutscene_player: AnimationPlayer = $AnimationPlayer
@onready var cutscene_camera: Camera3D = $CutsceneCamera
@onready var player_camera: Camera3D =  $"../Player/CameraPivot/Camera3D"
@onready var narrative_manager = $"../NarrativeManager"
@onready var npc_animation_player: AnimationPlayer = $PikminPlayer

var cutscene_active := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	cutscene_player.process_mode = Node.PROCESS_MODE_ALWAYS
	npc_animation_player.process_mode = Node.PROCESS_MODE_ALWAYS
	narrative_manager.sequence_finished.connect(_on_sequence_finished)


func play_cutscene(sequence: NarrativeSequence) -> void:
	if cutscene_active:
		return
		
	if sequence == null:
		push_warning("cutscene has no dialogue sequence")
		return
	
	cutscene_active = true
		
	cutscene_camera.make_current()
	cutscene_player.play("intro_cutscene")
	npc_animation_player.play("pikmin_square")
	narrative_manager.play_sequence(sequence)
	
func _on_sequence_finished(_sequence: NarrativeSequence) -> void:
	if not cutscene_active:
		return
		
	cutscene_player.stop()
	npc_animation_player.stop()
	player_camera.make_current()
	cutscene_active = false
