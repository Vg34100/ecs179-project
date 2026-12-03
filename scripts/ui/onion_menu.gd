extends CanvasLayer

var storage: OnionStorage
@onready var panel: Control = $Panel
@onready var colors: OptionButton = $Panel/Center/Box/Rows/Colors
@onready var amount: SpinBox = $Panel/Center/Box/Rows/Amount
@onready var counts: Label = $Panel/Center/Box/Rows/Counts
@onready var status: Label = $Panel/Center/Box/Rows/Status
@onready var withdraw_button: Button = $Panel/Center/Box/Rows/Withdraw


func _ready() -> void:
	panel.hide()
	for color in ["Red", "Yellow", "Blue"]:
		colors.add_item(color)
	$Panel/Center/Box/Rows/Deposit.pressed.connect(transfer.bind(true))
	withdraw_button.pressed.connect(transfer.bind(false))
	$Panel/Center/Box/Rows/Close.pressed.connect(close_menu)


func _process(_delta: float) -> void:
	if panel.visible:
		update_counts()
	else:
		$Hint.visible = not get_tree().paused and find_storage() != null


func _input(event: InputEvent) -> void:
	# close before the pause menu sees Esc, regardless of scene order.
	if panel.visible and (event.is_action_pressed("pause") or event.is_action_pressed("onion")):
		close_menu()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("onion") and not get_tree().paused:
		storage = find_storage()
		if storage != null:
			open_menu()
			get_viewport().set_input_as_handled()


func find_storage() -> OnionStorage:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return null
	for onion in get_tree().get_nodes_in_group("onions"):
		if player.global_position.distance_to(onion.global_position) <= 3.0:
			return onion.get_node("Storage")
	return null


func open_menu() -> void:
	if not is_instance_valid(storage):
		return
	var selected := false
	for color in range(3):
		colors.set_item_disabled(color, not storage.is_unlocked(color))
		if storage.is_unlocked(color) and not selected:
			colors.select(color)
			selected = true
	status.text = "Only following Pikmin are deposited."
	$Hint.hide()
	panel.show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	withdraw_button.grab_focus()
	update_counts()


func update_counts() -> void:
	counts.text = "Stored: Red %d | Yellow %d | Blue %d\nOn field: %d / %d" % [
		storage.count_stored(0), storage.count_stored(1), storage.count_stored(2), storage.count_field(), storage.field_limit
	]


func transfer(depositing: bool) -> void:
	var player := get_tree().get_first_node_in_group("player")
	var squad: PlayerSquad = player.get_node("Squad")
	var moved := 0
	if depositing:
		moved = storage.deposit(squad, colors.selected, int(amount.value))
	else:
		moved = storage.withdraw(squad, colors.selected, int(amount.value))
	status.text = "%s %d Pikmin." % ["Stored" if depositing else "Withdrew", moved]
	update_counts()


func close_menu() -> void:
	panel.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
