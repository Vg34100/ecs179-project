extends Node3D
# The tutorial world. Teaches one control at a time, in the order of the rooms.
# Each lesson is one entry in LESSONS. is_lesson_done() says when it's finished
# and get_marker_spot() says where the yellow arrow points.

# "keys" is what the panel shows for keyboard, "pad" is for a controller.
const LESSONS = [
	{"id": "move", "title": "Run around",
		"text": "Run to the blue ring. Olimar always runs, so there's no sprint button.",
		"keys": ["W", "A", "S", "D"], "pad": ["Left stick"]},
	{"id": "camera", "title": "Look around",
		"text": "Turn the camera until the bar is full.",
		"keys": ["Middle mouse", "or", "Alt", "hold + move the mouse"], "pad": ["Right stick"]},
	{"id": "look_ahead", "title": "Look ahead",
		"text": "Let go of Alt first. This turns the camera to face the same way as Olimar.",
		"keys": ["Tab"], "pad": ["ZL"], "opens": "GateA"},
	{"id": "jump", "title": "Jump",
		"text": "Jump over both logs and reach the ring.",
		"keys": ["Space"], "pad": ["X"]},
	{"id": "punch", "title": "Punch",
		"text": "With no Pikmin in your squad, you punch instead. Try it 3 times.", "goal": 3,
		"keys": ["Left click"], "pad": ["A"], "opens": "GateB"},
	{"id": "whistle", "title": "Whistle for your Pikmin",
		"text": "Hold the whistle near the red Pikmin. Any Pikmin the green circle touches joins your squad.", "goal": 6,
		"keys": ["Right click", "or", "Q", "hold"], "pad": ["B", "hold"]},
	{"id": "throw", "title": "Aim and throw",
		"text": "Move the small yellow circle onto the blue target, then throw 3 Pikmin onto it.", "goal": 3,
		"keys": ["Mouse", "aim", "Left click", "throw"], "pad": ["Left stick", "aim", "A", "throw"]},
	{"id": "disband", "title": "Disband your squad",
		"text": "Tell your squad to stay put while you scout ahead.",
		"keys": ["E"], "pad": ["Y", "hold"]},
	{"id": "regroup", "title": "Call everyone back",
		"text": "Whistle again until every Pikmin is following you.",
		"keys": ["Right click", "or", "Q", "hold"], "pad": ["B", "hold"]},
	{"id": "rush", "title": "Rush the dirt wall",
		"text": "Aim at the dirt wall and rush. Your Pikmin all charge at once and tear it down.",
		"keys": ["R"], "pad": ["Y", "tap"]},
	{"id": "fight", "title": "Attack the enemy",
		"text": "Whistle your Pikmin back, then throw them right on top of the Dwarf Bulborb. Stay back, it bites!",
		"keys": ["Right click", "whistle", "Left click", "throw"], "pad": ["B", "whistle", "A", "throw"]},
	{"id": "food", "title": "Bring the food home",
		"text": "Dead enemies are food. Throw a Pikmin at the body and it carries it to the Onion, which grows more Pikmin.",
		"keys": ["Left click"], "pad": ["A"]},
	{"id": "onion", "title": "Open the Onion",
		"text": "3 yellow Pikmin are inside. Stand next to the Onion, open it, pick Yellow, then press Withdraw.",
		"keys": ["F"], "pad": ["D-pad Up"]},
	{"id": "switch", "title": "Switch Pikmin color",
		"text": "Switch until the box in the bottom right says Yellow. That's the color you throw and rush with.",
		"keys": ["Z", "or", "C"], "pad": ["L", "or", "R"]},
	{"id": "gate", "title": "Open the electric gate",
		"text": "Only yellow Pikmin are safe from electricity. Throw them at the gate. If another color gets shocked, whistle it fast!",
		"keys": ["Left click", "throw yellow"], "pad": ["A", "throw yellow"]},
	{"id": "guard", "title": "Defeat the guard",
		"text": "One more Dwarf Bulborb is guarding the treasure. Get your squad together and take it down.",
		"keys": ["Right click", "whistle", "Left click", "throw"], "pad": ["B", "whistle", "A", "throw"]},
	{"id": "treasure", "title": "Bring the treasure home",
		"text": "Throw at least 3 Pikmin at the rubber duck. They'll carry it back to your ship by themselves.",
		"keys": ["Left click"], "pad": ["A"]},
]

const NEXT_LESSON_DELAY := 1.4
const CAMERA_TURN_NEEDED := 2.0 # radians
const FIRST_ENEMY_LESSON := 10 # "fight" in the list above.
const MIN_RED_PIKMIN := 4 # the Onion grows more if you lose too many.

var lesson_index: int = -1
var progress: int = 0
var next_lesson_time: float = 0.0 # above zero while the "Nice!" message shows.
var finished: bool = false

# things that happened during the current lesson.
var button_used: bool = false
var camera_turned: float = 0.0
var last_camera_angle: float = 0.0
var last_punch_cooldown: float = 0.0

var food: Carryable
var food_found: bool = false
var food_delivered: bool = false
var treasure_delivered: bool = false

@onready var player: CharacterBody3D = %Player
@onready var squad: PlayerSquad = player.get_node("Squad")
@onready var actions: Node = player.get_node("Actions")
@onready var camera_pivot: Node3D = player.get_node("CameraPivot")
@onready var storage: OnionStorage = %Onion.get_node("Storage")
@onready var dirt_wall: Obstacle = $NavigationRegion3D/DirtWall
@onready var electric_gate: Obstacle = $NavigationRegion3D/ElectricGate
@onready var marker: Node3D = %ObjectiveMarker
@onready var panel: CanvasLayer = $TutorialPanel
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	%Ship.treasure_collected.connect(func(): treasure_delivered = true)
	# the "Open" text over a broken wall gets in the camera's way here.
	for wall in [dirt_wall, electric_gate]:
		wall.completed.connect(wall.get_node("Progress").hide)
	# only this level gets a skip button in the pause menu.
	var skip_button: Button = $PauseMenu.get_node("%SkipButton")
	skip_button.show()
	skip_button.pressed.connect(skip_tutorial)
	var onion_menu: CanvasLayer = %Onion.get_node("Menu")
	onion_menu.panel.visibility_changed.connect(func(): help_with_onion_menu(onion_menu))
	# move the HUD's messages below the lesson panel.
	hud.get_node("UpgradeNotice").position.y += 130.0
	start_lesson(0)


func _physics_process(delta: float) -> void:
	keep_player_safe()
	track_food()
	if finished:
		return
	update_marker()
	if next_lesson_time > 0.0:
		next_lesson_time -= delta
		if next_lesson_time <= 0.0:
			start_lesson(lesson_index + 1)
		return
	update_tip()
	if is_lesson_done():
		finish_lesson()


func lesson_id() -> String:
	return LESSONS[lesson_index].id


func start_lesson(index: int) -> void:
	lesson_index = index
	if lesson_index >= LESSONS.size():
		finish_tutorial()
		return
	progress = 0
	button_used = false
	camera_turned = 0.0
	last_camera_angle = camera_pivot.rotation.y
	last_punch_cooldown = actions.punch_cooldown
	if lesson_id() == "onion":
		# put the yellow Pikmin in storage so there's a reason to open the menu.
		var types: Array[Pikmin.Type] = [Pikmin.Type.RED, Pikmin.Type.YELLOW]
		%Onion.supported_types = types
		storage.stored[Pikmin.Type.YELLOW] = 3
	panel.show_lesson(LESSONS[lesson_index], lesson_index + 1, LESSONS.size())


func finish_lesson() -> void:
	var lesson: Dictionary = LESSONS[lesson_index]
	if lesson.has("opens"):
		open_gate(get_node("Gates/" + lesson.opens))
	GameAudio.play_at(&"select", player.global_position)
	panel.show_success()
	next_lesson_time = NEXT_LESSON_DELAY


func is_lesson_done() -> bool:
	match lesson_id():
		"move":
			return is_player_near(%MoveSpot, 1.5)
		"camera":
			var angle := camera_pivot.rotation.y
			camera_turned += absf(angle_difference(last_camera_angle, angle))
			last_camera_angle = angle
			panel.show_bar(camera_turned / CAMERA_TURN_NEEDED)
			return camera_turned >= CAMERA_TURN_NEEDED
		"look_ahead":
			return Input.is_action_just_pressed("look_ahead")
		"jump":
			return is_player_near(%JumpSpot, 2.0)
		"punch":
			# the cooldown only goes up on the frame of a punch.
			if actions.punch_cooldown > last_punch_cooldown:
				progress += 1
			last_punch_cooldown = actions.punch_cooldown
			return reached_goal("Punches")
		"whistle":
			progress = squad.squad.size()
			return reached_goal("Pikmin in squad")
		"throw":
			progress = count_pikmin_on_target()
			return reached_goal("Pikmin on target")
		"disband":
			# only count it once they press it, even if the squad is already empty.
			if Input.is_action_just_pressed("dismiss") or Input.is_action_pressed("rush_disband"):
				button_used = true
			return button_used and squad.squad.is_empty()
		"regroup":
			progress = squad.squad.size()
			panel.show_count("Pikmin in squad", progress, storage.count_field())
			return progress >= storage.count_field()
		"rush":
			return dirt_wall.is_complete()
		"fight":
			return is_enemy_dead("DwarfBulborb")
		"food":
			return food_delivered
		"onion":
			return storage.count_field(Pikmin.Type.YELLOW) > 0
		"switch":
			if Input.is_action_just_pressed("previous_type") or Input.is_action_just_pressed("next_type"):
				button_used = true
			return button_used and squad.selected_type == Pikmin.Type.YELLOW
		"gate":
			return electric_gate.is_complete()
		"guard":
			return is_enemy_dead("GuardBulborb")
		"treasure":
			return treasure_delivered
	return false


func get_marker_spot() -> Node3D:
	match lesson_id():
		"move": return %MoveSpot
		"jump": return %JumpSpot
		"whistle": return %PikminSpot
		"throw": return %ThrowSpot
		"rush": return dirt_wall
		"fight": return get_node_or_null("DwarfBulborb")
		"food": return food if is_instance_valid(food) else null
		"onion": return %Onion
		"gate": return electric_gate
		"guard": return get_node_or_null("GuardBulborb")
		"treasure":
			var treasure := get_node_or_null("Treasure") as Carryable
			# once enough Pikmin have it, point at where it's going.
			if treasure != null and treasure.get_crew().size() < treasure.required_carriers:
				return treasure
			return %Ship.get_node("CollectionPoint")
	return null


func update_marker() -> void:
	var spot: Node3D = null
	if next_lesson_time <= 0.0:
		spot = get_marker_spot()
	marker.visible = spot != null
	if spot != null:
		marker.global_position = spot.global_position
		# Juice: the arrow bobs so it's easy to notice.
		marker.get_node("Arrow").position.y = 1.8 + sin(Time.get_ticks_msec() / 200.0) * 0.2


func update_tip() -> void:
	# new players get stuck when they run out of Pikmin, so remind them to whistle.
	var tip := ""
	if lesson_id() in ["switch", "gate"] and squad.count_type(Pikmin.Type.YELLOW) == 0:
		tip = "No yellow Pikmin in your squad. Whistle them back!"
	elif lesson_id() in ["throw", "rush", "fight", "food", "guard", "treasure"] and squad.squad.is_empty():
		tip = "Your squad is empty. Whistle your Pikmin back!"
	panel.show_tip(tip)


func help_with_onion_menu(menu: CanvasLayer) -> void:
	# the menu covers the lesson box, so repeat what to do inside the menu.
	if menu.panel.visible and not finished and lesson_id() == "onion":
		menu.status.text = "Pick Yellow, then press Withdraw."


func reached_goal(label: String) -> bool:
	var goal: int = LESSONS[lesson_index].goal
	panel.show_count(label, mini(progress, goal), goal)
	return progress >= goal


func is_player_near(spot: Node3D, distance: float) -> bool:
	return player.global_position.distance_to(spot.global_position) <= distance


func is_enemy_dead(enemy_name: String) -> bool:
	var enemy := get_node_or_null(enemy_name) as Enemy
	return enemy == null or enemy.state == Enemy.State.DEAD


func count_pikmin_on_target() -> int:
	var count := 0
	for pikmin in get_tree().get_nodes_in_group("pikmin"):
		if pikmin.state == Pikmin.State.IDLE and pikmin.global_position.distance_to(%ThrowSpot.global_position) <= 2.3:
			count += 1
	return count


func track_food() -> void:
	# the first defeated enemy turns into the food for the food lesson.
	if food_delivered:
		return
	if not food_found:
		for item in get_tree().get_nodes_in_group("carryables"):
			if item.kind == Carryable.Kind.FOOD:
				food = item
				food_found = true
	elif not is_instance_valid(food) or food.delivering:
		food_delivered = true


func open_gate(gate: Node3D) -> void:
	var tween := create_tween()
	tween.tween_property(gate, "position:y", -2.2, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(gate.queue_free)


func keep_player_safe() -> void:
	# nobody should lose during the tutorial.
	if player.health <= 1:
		player.health = player.max_health
		hud.get_node("UpgradeNotice").add_notice("Careful!", "In a real day, running out of health ends the day.")
	if lesson_index < FIRST_ENEMY_LESSON:
		return
	var reds := storage.count_field(Pikmin.Type.RED) + storage.count_stored(Pikmin.Type.RED)
	if reds < MIN_RED_PIKMIN:
		storage.receive_food(Pikmin.Type.RED, MIN_RED_PIKMIN - reds)
		hud.get_node("UpgradeNotice").add_notice("More Pikmin!", "You lost a few, so the Onion grew you some more.", Pikmin.Type.RED)


func finish_tutorial() -> void:
	finished = true
	marker.hide()
	panel.hide()
	hud.end_day(true)


func skip_tutorial() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(hud.next_level)
