extends Node
# Keep the prompts on whichever controls were used last, including in menus.

signal changed

var using_controller: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		set_controller_mode(true)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.35:
		set_controller_mode(true)
	elif event is InputEventKey and event.pressed and not event.echo:
		set_controller_mode(false)
	elif event is InputEventMouseButton and event.pressed:
		set_controller_mode(false)
	elif event is InputEventMouseMotion and event.relative.length() > 3.0:
		# Ignore little mouse bumps and stick drift so the hints don't flicker.
		set_controller_mode(false)


func set_controller_mode(value: bool) -> void:
	if using_controller != value:
		using_controller = value
		changed.emit()


func controls_text() -> String:
	if using_controller:
		return "Move + aim: left stick\nCamera: right stick | Look ahead: ZL\nThrow / punch / confirm: A | Whistle / back: B\nJump: X | Rush: Y | Disband: hold Y\nSwitch Pikmin: L / R\nOnion: D-pad Up | Pause: +"
	return "Move: WASD | Aim: mouse\nCamera: middle mouse / Alt + mouse\nLook ahead: Tab | Jump: Space\nThrow / punch: left click | Whistle: right click / Q\nRush: R | Disband: E\nSwitch Pikmin: Z / C\nOnion: F | Pause: Esc"
