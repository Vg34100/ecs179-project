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
@onready var aim_mode_button: CheckButton = %AimModeButton
@onready var sensitivity_slider: HSlider = %SensitivitySlider
@onready var sensitivity_box: VBoxContainer = %SensitivityBox

var pause_enabled: bool = true
var paused_before_menu: bool = false
signal pause_menu_opened
signal pause_menu_closed
var web_document
var pointer_lock_callback

func _ready() -> void:
	if OS.has_feature("web"):
		# The browser can consume Esc before Godot sees it. Listen for capture ending.
		web_document = JavaScriptBridge.get_interface("document")
		pointer_lock_callback = JavaScriptBridge.create_callback(on_pointer_lock_changed)
		web_document.addEventListener("pointerlockchange", pointer_lock_callback)
	InputHints.changed.connect(update_control_hints)
	update_control_hints()
	hide()
	controls_panel.hide()
	resume_button.pressed.connect(resume_game)
	restart_button.pressed.connect(restart_game)
	quit_button.pressed.connect(get_tree().quit)
	controls_button.pressed.connect(show_controls)
	back_button.pressed.connect(hide_controls)
	main_menu_button.pressed.connect(go_to_title_screen)
	
	# Aiming mode toggle + sensitivity
	aim_mode_button.button_pressed = PlayerAim.mouse_aim
	aim_mode_button.toggled.connect(set_mouse_aim)
	
	sensitivity_box.visible = PlayerAim.mouse_aim
	
	sensitivity_slider.value = PlayerAim.mouse_cursor_speed
	sensitivity_slider.value_changed.connect(set_cursor_speed)


func _exit_tree() -> void:
	if web_document != null:
		web_document.removeEventListener("pointerlockchange", pointer_lock_callback)


func on_pointer_lock_changed(_arguments: Array) -> void:
	if web_document.pointerLockElement == null and not get_tree().paused:
		pause_game()


func update_control_hints() -> void:
	controls_panel.get_node("VBoxContainer/Label2").text = InputHints.controls_text()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause") and not (visible and event.is_action_pressed("ui_cancel")):
		return
	if controls_panel.visible:
		# Esc goes back instead of closing the pause menu.
		hide_controls()
	elif visible:
		resume_game()
	elif pause_enabled:
		# Only pause normal gameplay, not end of day screen.
		pause_game()
	get_viewport().set_input_as_handled()


func pause_game() -> void:
	paused_before_menu = get_tree().paused
	
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	resume_button.grab_focus()
	
	pause_menu_opened.emit()


func resume_game() -> void:
	controls_panel.hide()
	main_panel.show()
	hide()
	
	if not paused_before_menu:
		get_tree().paused = false
		
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	pause_menu_closed.emit()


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
	
# Functions to allow for toggling of aim mode and sensitivity
# in the controls menu
func set_mouse_aim(on: bool) -> void:
	PlayerAim.mouse_aim = on
	sensitivity_box.visible = on
	
func set_cursor_speed(value: float) -> void:
	PlayerAim.mouse_cursor_speed = value
