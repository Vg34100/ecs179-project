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
	InputHints.changed.connect(update_control_hints)
	update_control_hints()
	panel.hide()
	cards = [%RedCard, %YellowCard, %BlueCard]
	var group := ButtonGroup.new()
	for color in cards.size():
		cards[color].button_group = group
		cards[color].pressed.connect(select_color.bind(color))
		# use the existing selected style when the controller focuses a color.
		cards[color].focus_entered.connect(select_color.bind(color))
		cards[color].focus_neighbor_bottom = cards[color].get_path_to(amount.get_line_edit())
	for button in [%Deposit, withdraw_button]:
		button.focus_neighbor_top = button.get_path_to(amount.get_line_edit())
		button.focus_neighbor_bottom = button.get_path_to(%Close)
	%Deposit.focus_neighbor_right = %Deposit.get_path_to(withdraw_button)
	withdraw_button.focus_neighbor_left = withdraw_button.get_path_to(%Deposit)
	%Close.focus_neighbor_top = %Close.get_path_to(withdraw_button)
	%Deposit.pressed.connect(transfer.bind(true))
	withdraw_button.pressed.connect(transfer.bind(false))
	%Close.pressed.connect(close_menu)


func update_control_hints() -> void:
	hint.text = "D-pad Up: Open Onion" if InputHints.using_controller else "F: Open Onion"
	$Panel/Center/Box/Rows/CloseHint.text = "B / + to close" if InputHints.using_controller else "F / Esc to close"


func _process(_delta: float) -> void:
	if panel.visible:
		update_counts()
	else:
		hint.visible = not get_tree().paused and find_storage() != null


func _input(event: InputEvent) -> void:
	# close before the pause menu sees Esc, regardless of scene order.
	# D-pad Up opens the Onion, but becomes navigation once we're inside.
	var keyboard_toggle := event is InputEventKey and event.is_action_pressed("onion")
	if panel.visible and (event.is_action_pressed("pause") or keyboard_toggle or event.is_action_pressed("ui_cancel")):
		close_menu()
		get_viewport().set_input_as_handled()
	elif panel.visible:
		if event.is_action_pressed("previous_type"):
			cycle_color(-1)
		elif event.is_action_pressed("next_type"):
			cycle_color(1)
		elif amount.get_line_edit().has_focus():
			# left/right changes the amount; up/down leaves the number field.
			if pressed_once(event, "ui_left"):
				amount.value -= amount.step
			elif pressed_once(event, "ui_right"):
				amount.value += amount.step
			elif pressed_once(event, "ui_up"):
				cards[selected_color].grab_focus()
			elif pressed_once(event, "ui_down"):
				withdraw_button.grab_focus()
			else:
				return
		else:
			return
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
	update_counts()
	cards[selected_color].grab_focus()


func select_color(color: int) -> void:
	selected_color = color
	cards[color].button_pressed = true


func cycle_color(direction: int) -> void:
	for step in range(1, cards.size() + 1):
		var color := posmod(selected_color + direction * step, cards.size())
		if storage.is_unlocked(color):
			select_color(color)
			cards[color].grab_focus()
			return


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
	# Say why nothing happened, instead of just reporting a transfer of zero.
	if not storage.can_interact(squad):
		status.text = "Move closer to the Onion."
		return
	if not storage.is_unlocked(selected_color):
		status.text = "This Pikmin color is still locked."
		return
	if not depositing and storage.count_stored(selected_color) == 0:
		status.text = "No %s Pikmin in storage." % COLOR_NAMES[selected_color].to_lower()
		return
	if not depositing and storage.room_left() == 0:
		status.text = "Field is full. Deposit Pikmin first."
		return
	var moved := 0
	if depositing:
		moved = storage.deposit(squad, selected_color, int(amount.value))
	else:
		moved = storage.withdraw(squad, selected_color, int(amount.value))
	status.text = "%s %d %s Pikmin." % ["Stored" if depositing else "Withdrew", moved, COLOR_NAMES[selected_color]]
	if depositing and moved == 0:
		status.text = "No following %s Pikmin to deposit." % COLOR_NAMES[selected_color].to_lower()
	update_counts()


func close_menu() -> void:
	panel.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func pressed_once(event: InputEvent, action: String) -> bool:
	# a stick sends many small changes during one push. count only the first.
	return event.is_action_pressed(action) and (not event is InputEventJoypadMotion or Input.is_action_just_pressed_by_event(action, event))
