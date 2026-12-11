extends Control
# Title Screen. Start asks if you want the tutorial first, Quit closes the game.
# Pikmin run in from both sides, group, and wander around the screen.

const PIKMIN_MODELS = [
	preload("res://assets/pikmin/models/red/red_pikmin_leaf.glb"),
	preload("res://assets/pikmin/models/red/red_pikmin_flower.glb"),
	preload("res://assets/pikmin/models/blue/blue_pikmin_bud.glb"),
	preload("res://assets/pikmin/models/blue/blue_pikmin_flower.glb"),
	preload("res://assets/pikmin/models/yellow/yellow_pikmin_leaf.glb"),
	preload("res://assets/pikmin/models/yellow/yellow_pikmin_flower.glb"),
]

const CLOUD_SPEED = 11.0

@export var pikmin_count: int = 20
@export var run_speed: float = 3.0

var runners: Array[Dictionary] = []

@onready var start_button: Button = %StartButton
@onready var quit_button: Button = %QuitButton
@onready var pikmin_root: Node3D = %PikminRoot
@onready var gather_point: Marker3D = %GatherPoint
@onready var clouds: Control = $Background/Clouds


func _ready() -> void:
	# Make sure the mouse is visible. 
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	start_button.pressed.connect(show_start_choice)
	%TutorialButton.pressed.connect(start_level.bind("res://scenes/tutorial.tscn"))
	%SkipTutorialButton.pressed.connect(start_game)
	%StartBackButton.pressed.connect(hide_start_choice)
	%TestButton.pressed.connect(start_test_level)
	%ProgressionButton.pressed.connect(start_progression)
	quit_button.pressed.connect(get_tree().quit)
	start_button.grab_focus()
	spawn_pikmin()
	%Bulborb.get_node("AnimationPlayer").play("Idle")
	%LevelsButton.pressed.connect(show_levels)
	%TutorialLevelButton.pressed.connect(start_level.bind("res://scenes/tutorial.tscn"))
	%Day1Button.pressed.connect(start_level.bind("res://scenes/world.tscn"))
	%Day2Button.pressed.connect(start_level.bind("res://scenes/world_2.tscn"))
	%Day3Button.pressed.connect(start_level.bind("res://scenes/world_3.tscn"))
	%BackButton.pressed.connect(hide_levels)


func _process(delta: float) -> void:
	for runner in runners:
		move_runner(runner, delta)
	drift_clouds(delta)


func drift_clouds(delta: float) -> void:
	var screen_width := get_viewport_rect().size.x
	for cloud in clouds.get_children():
		cloud.position.x += CLOUD_SPEED * cloud.scale.x * delta
		if cloud.position.x > screen_width:
			cloud.position.x = -220.0


func spawn_pikmin() -> void:
	for i in pikmin_count:
		var model: Node3D = PIKMIN_MODELS[i % PIKMIN_MODELS.size()].instantiate()
		model.scale = Vector3.ONE * 0.07
		# Start off screen, half on left and half on right. 
		var side := -1.0 if i % 2 == 0 else 1.0
		model.position = Vector3(side * randf_range(10.0, 14.0), 0.0, randf_range(-0.5, 0.5))
		pikmin_root.add_child(model)
		var anim: AnimationPlayer = model.get_node("AnimationPlayer")
		anim.play("Run")
		runners.append({
			"model": model,
			"anim": anim,
			"target": random_spot(),
			"wait": randf_range(0.0, 4.0),
			"arrived": false,
			"first_time": true,
		})


func random_spot() -> Vector3:
	return gather_point.position + Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-0.5, 0.5))


func move_runner(runner: Dictionary, delta: float) -> void:
	if runner.wait > 0.0:
		runner.wait -= delta
		return
	if runner.arrived:
		runner.arrived = false
		runner.target = random_spot()
		runner.anim.play("Run")
	var model: Node3D = runner.model
	var to_target: Vector3 = runner.target - model.position
	if to_target.length() > 0.1:
		model.position += to_target.normalized() * minf(run_speed * delta, to_target.length())
		model.rotation.y = PI + atan2(to_target.x, to_target.z) * 0.4
	else:
		runner.arrived = true
		runner.wait = randf_range(3.0, 8.0)
		model.rotation.y = 0.0
		if runner.first_time:
			runner.first_time = false
			runner.anim.play("Celebrate")
			runner.anim.queue("Idle")
		else:
			runner.anim.play("Idle")


func start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")


func start_progression() -> void:
	get_tree().change_scene_to_file("res://scenes/progression_demo.tscn")


func start_test_level() -> void:
	get_tree().change_scene_to_file("res://scenes/test_level.tscn")


func main_buttons() -> Array:
	return [%StartButton, %LevelsButton, %QuitButton, %TestButton, %ProgressionButton]


func show_start_choice() -> void:
	# Ask new players if they want the tutorial before Day 1.
	for button in main_buttons():
		button.visible = false
	%StartChoice.visible = true
	%TutorialButton.grab_focus()


func hide_start_choice() -> void:
	for button in main_buttons():
		button.visible = true
	%StartChoice.visible = false
	%StartButton.grab_focus()


func show_levels() -> void:
	# Swap main buttons for day buttons.
	for button in main_buttons():
		button.visible = false
	%LevelButtons.visible = true
	%Day1Button.grab_focus()


func hide_levels() -> void:
	for button in main_buttons():
		button.visible = true
	%LevelButtons.visible = false
	%LevelsButton.grab_focus()


func start_level(path: String) -> void:
	get_tree().change_scene_to_file(path)


func _unhandled_input(event: InputEvent) -> void:
	# Esc / B to go back to main screen.
	if %LevelButtons.visible and event.is_action_pressed("ui_cancel"):
		hide_levels()
	elif %StartChoice.visible and event.is_action_pressed("ui_cancel"):
		hide_start_choice()
