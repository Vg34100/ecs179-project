extends Control
# Title Screen. Start opens the level, Quit closes the game.

@onready var start_button: Button = %StartButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	# Make sure the mouse is visible. 
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	start_button.pressed.connect(start_game)
	%DayTwoButton.pressed.connect(start_day_two)
	%DayThreeButton.pressed.connect(start_day_three)
	%TestButton.pressed.connect(start_test_level)
	%ProgressionButton.pressed.connect(start_progression)
	quit_button.pressed.connect(get_tree().quit)
	start_button.grab_focus()


func start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")


func start_day_two() -> void:
	get_tree().change_scene_to_file("res://scenes/world_2.tscn")


func start_day_three() -> void:
	get_tree().change_scene_to_file("res://scenes/world_3.tscn")


func start_progression() -> void:
	get_tree().change_scene_to_file("res://scenes/progression_demo.tscn")


func start_test_level() -> void:
	get_tree().change_scene_to_file("res://scenes/test_level.tscn")
