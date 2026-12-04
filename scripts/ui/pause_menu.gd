extends CanvasLayer
# Pause menu. Press Esc to open or close it.

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var quit_button: Button = %QuitButton
@onready var main_panel: Control = %MainPanel
@onready var controls_panel: Control = %ControlsPanel
@onready var controls_button: Button = %ControlsButton
@onready var back_button: Button = %BackButton
@onready var main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	hide()
	controls_panel.hide()
	resume_button.pressed.connect(resume_game)
	restart_button.pressed.connect(restart_game)
	quit_button.pressed.connect(get_tree().quit)
	controls_button.pressed.connect(show_controls)
	back_button.pressed.connect(hide_controls)
	main_menu_button.pressed.connect(go_to_title_screen)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if controls_panel.visible:
		# Esc goes back instead of closing the pause menu.
		hide_controls()
	elif visible:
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
	controls_panel.hide()
	main_panel.show()
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func show_controls() -> void:
	main_panel.hide()
	controls_panel.show()
	back_button.grab_focus()


func hide_controls() -> void:
	controls_panel.hide()
	main_panel.show()
	controls_button.grab_focus()


func go_to_title_screen() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
