extends CanvasLayer
# Pause menu. Press Esc to open or close it.

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	hide()
	resume_button.pressed.connect(resume_game)
	restart_button.pressed.connect(restart_game)
	quit_button.pressed.connect(get_tree().quit)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if visible:
		resume_game()
	elif not get_tree().paused:
		# Only pause normal gameplay, not end of day screen.
		pause_game()
	get_viewport().set_input_as_handled()


func pause_game() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	resume_button.grab_focus()


func resume_game() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
