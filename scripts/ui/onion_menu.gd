extends CanvasLayer
# Onion menu. Store Pikmin in the Onion.

@onready var panel: Control = $Panel
@onready var hint:  Label = $Hint
@onready var amount: SpinBox = %Amount
@onready var status: Label = %Status
@onready var field_text:  Label = %FieldText
@onready var field_bar:  ProgressBar = %FieldBar
@onready var withdraw_button: Button = %Withdraw


const COLOR_NAMES = ["Red", "Yellow", "Blue"]

var storage: OnionStorage
var selected_color: int = 0
var cards: Array[Button] = []


func _ready() -> void:
	panel.hide()
	cards = [%RedCard, %YellowCard, %BlueCard]
	var group := ButtonGroup.new()
	for color in cards.size():
		cards[color].button_group = group
		cards[color].pressed.connect(select_color.bind(color))
	%Deposit.pressed.connect(transfer.bind(true))
	withdraw_button.pressed.connect(transfer.bind(false))
	%Close.pressed.connect(close_menu)


func _process(_delta: float) -> void:
	if panel.visible:
		update_counts()
	else:
		hint.visible = not get_tree().paused and find_storage() != null


func _input(event: InputEvent) -> void:
	# close before the pause menu sees Esc, regardless of scene order.
	if panel.visible and (event.is_action_pressed("pause") or event.is_action_pressed("onion") or event.is_action_pressed("ui_cancel")):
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
	for color in cards.size():
		if storage.is_unlocked(color):
			select_color(color)
			break
	status.text = "Only following Pikmin are deposited."
	hint.hide()
	panel.show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	withdraw_button.grab_focus()
	update_counts()


func select_color(color: int) -> void:
	selected_color = color
	cards[color].button_pressed = true


func update_counts() -> void:
	for color in cards.size():
		var card := cards[color]
		var unlocked := storage.is_unlocked(color)
		card.disabled = not unlocked
		card.modulate.a = 1.0 if unlocked else 0.5
		var count_label: Label = card.get_node("VBoxContainer/Count")
		count_label.text = "Stored: %d" % storage.count_stored(color) if unlocked else "Locked"
	field_text.text = "%d / %d" % [storage.count_field(), storage.field_limit]
	field_bar.max_value = storage.field_limit
	field_bar.value = storage.count_field()


func transfer(depositing: bool) -> void:
	var player := get_tree().get_first_node_in_group("player")
	var squad: PlayerSquad = player.get_node("Squad")
	var moved := 0
	if depositing:
		moved = storage.deposit(squad, selected_color, int(amount.value))
	else:
		moved = storage.withdraw(squad, selected_color, int(amount.value))
	status.text = "%s %d %s Pikmin." % ["Stored" if depositing else "Withdrew", moved, COLOR_NAMES[selected_color]]
	update_counts()


func close_menu() -> void:
	panel.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
