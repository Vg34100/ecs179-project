extends Node
#Controls animations, which can play alongside dialogue

@onready var cutscene_player: AnimationPlayer = $AnimationPlayer
@onready var cutscene_camera: Camera3D = $CutsceneCamera
@onready var player_camera: Camera3D =  $"../Player/CameraPivot/Camera3D"
@onready var narrative_manager = $"../NarrativeManager"
@onready var npc_animation_player: AnimationPlayer = $PikminPlayer
@onready var pause_menu = get_parent().get_node("PauseMenu")

var cutscene_active := false

#extra checks so cutscene does not replay from beginning if you pause 
#after the animation is complete but dialogue boxes are not
var camera_animation_was_playing := false
var npc_animation_was_playing := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	cutscene_player.process_mode = Node.PROCESS_MODE_ALWAYS
	npc_animation_player.process_mode = Node.PROCESS_MODE_ALWAYS
	narrative_manager.sequence_finished.connect(_on_sequence_finished)
	
	pause_menu.pause_menu_opened.connect(_on_pause_menu_opened)
	pause_menu.pause_menu_closed.connect(_on_pause_menu_closed)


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
	
func update_cutscene_pause() -> void:
	if not cutscene_active:
		return

	if pause_menu.visible:
		cutscene_player.pause()
		npc_animation_player.pause()
	else:
		cutscene_player.play()
		npc_animation_player.play()

func  _on_pause_menu_opened() -> void:
	if not cutscene_active:
		return
	camera_animation_was_playing = cutscene_player.is_playing()
	npc_animation_was_playing = npc_animation_player.is_playing()
	
	if camera_animation_was_playing:
		cutscene_player.pause()
	if npc_animation_was_playing:
		npc_animation_player.pause()
	

func  _on_pause_menu_closed() -> void:
	if not cutscene_active:
		return
	if camera_animation_was_playing:
		cutscene_player.play()
	if npc_animation_was_playing:
		npc_animation_player.play()
	camera_animation_was_playing = false
	npc_animation_was_playing = false
