extends Node

@export var test_sequence: NarrativeSequence

signal sequence_started(sequence: NarrativeSequence)
signal sequence_finished(seqence:NarrativeSequence)
signal dialogue_advanced(line_index: int)

enum NarrativeState {
	IDLE,
	PLAYING
}

var state: NarrativeState = NarrativeState.IDLE
var current_sequence: NarrativeSequence
var current_line_index: int = 0

@onready var dialogue_ui: CanvasLayer = $DialogueUI
@onready var pause_menu = get_parent().get_node("PauseMenu")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
func test_narrative() -> void:
	play_sequence(test_sequence)
	
func is_pause_menu_open() -> bool:
	return pause_menu.visible
	
func _unhandled_input(event: InputEvent) -> void:
	#TEMP
	if event.is_action_pressed("debug_play_narrative"):
		if state == NarrativeState.IDLE:
			play_sequence(test_sequence)
		
		get_viewport().set_input_as_handled()
		return
	
	if state != NarrativeState.PLAYING:
		return
	
	#if get_tree().paused:
		#return
	
	if event.is_action_pressed("skip_cutscene"):
		if current_sequence.skippable:
			finish_seqence()
			
		get_viewport().set_input_as_handled()
		return
	
	if event.is_action_pressed("confirm"):
		if  dialogue_ui.is_typing():
			dialogue_ui.finish_typing()
		else:
			advance_dialogue()
		
		get_viewport().set_input_as_handled()

func play_sequence(sequence: NarrativeSequence) -> void:
	if state !=  NarrativeState.IDLE:
		return
	
	if sequence == null or sequence.dialogue_lines.is_empty():
		return
		
	#if get_tree().paused:
		#return
	
	current_sequence = sequence
	current_line_index = 0
	state = NarrativeState.PLAYING
	
	get_tree().paused = true
	
	dialogue_ui.show_line(current_sequence.dialogue_lines[0])
	sequence_started.emit(current_sequence)
	
func finish_seqence() -> void:
	if state != NarrativeState.PLAYING:
		return
	
	var finished_sequence := current_sequence
	
	dialogue_ui.hide_dialogue()
	
	current_sequence= null
	current_line_index = 0
	
	state = NarrativeState.IDLE
	
	get_tree().paused = false
	sequence_finished.emit(finished_sequence)
	
func advance_dialogue() -> void:
	if state != NarrativeState.PLAYING:
		return
	
	current_line_index += 1
	
	if current_line_index >= current_sequence.dialogue_lines.size():
		finish_seqence()
		return
		
	dialogue_ui.show_line(current_sequence.dialogue_lines[current_line_index])
	dialogue_advanced.emit(current_line_index)
