extends PanelContainer
# One message at a time, so two deliveries don't hide each other's rewards.

const PORTRAITS = [
	preload("res://assets/ui/red_pikmin.png"),
	preload("res://assets/ui/yellow_pikmin.png"),
	preload("res://assets/ui/blue_pikmin.png"),
]

var messages: Array[Dictionary] = []
var time_left: float = 0.0


func _ready() -> void:
	hide()


func add_notice(title: String, detail: String, pikmin_type: int = -1) -> void:
	messages.append({"title": title, "detail": detail, "type": pikmin_type})
	if not visible:
		show_next()


func show_next() -> void:
	if messages.is_empty():
		hide()
		return
	var message: Dictionary = messages.pop_front()
	$Row/Portrait.visible = message.type >= 0
	if message.type >= 0:
		$Row/Portrait.texture = PORTRAITS[message.type]
	$Row/Text/Title.text = message.title
	$Row/Text/Detail.text = message.detail
	time_left = 4.0
	modulate.a = 0.0
	show()


func _process(delta: float) -> void:
	if not visible:
		return
	time_left -= delta
	# A quick fade at either end. Gameplay keeps going underneath.
	modulate.a = minf((4.0 - time_left) * 5.0, 1.0) * clampf(time_left * 4.0, 0.0, 1.0)
	if time_left <= 0.0:
		show_next()
