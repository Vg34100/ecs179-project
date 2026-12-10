extends CanvasLayer

@export var characters_per_sec: float = 35.0

@onready var character_name: Label = $DialogueBox/VBoxContainer/Character
@onready var dialogue_text: Label = $DialogueBox/VBoxContainer/Text
@onready var continue_prompt: Label = $DialogueBox/VBoxContainer/ContinuePrompt


var typing: bool = false
var character_acc: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func _process(delta: float) -> void:
	if not typing:
		return
		
	if get_parent().is_pause_menu_open():
		return
		
	character_acc += delta * characters_per_sec
	
	var characters_to_show := int(character_acc)
	
	if characters_to_show > 0:
		dialogue_text.visible_characters += characters_to_show
		character_acc -= characters_to_show
		
	if dialogue_text.visible_characters >= dialogue_text.get_total_character_count():
		finish_typing()
		
func show_line(line: DialogueLine) -> void:
	visible = true
	character_name.text = line.character_name
	dialogue_text.text = line.dialogue_text
	
	dialogue_text.visible_characters = 0
	
	character_acc = 0.0
	typing = true
	
	#continue_prompt.hide()

func finish_typing() -> void:
	dialogue_text.visible_characters = -1
	typing = false
	#continue_prompt.show()
	
func is_typing() -> bool:
	return typing
	
func hide_dialogue()-> void:
	hide()
	typing = false
	character_acc = 0.0
	
