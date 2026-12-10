extends CanvasLayer
# The lesson box at the top of the tutorial. Shows what to do and which keys to press.

const KEY_FONT_SIZE := 18
# words next to the keys. everything else is drawn as a key.
const PLAIN_WORDS = ["or", "hold", "tap", "aim", "throw", "whistle", "throw yellow", "hold + move the mouse"]

@export var key_style: StyleBox

var lesson: Dictionary = {}

@onready var box: Control = %Box
@onready var step_label: Label = %StepLabel
@onready var skip_label: Label = %SkipLabel
@onready var title: Label = %Title
@onready var text: Label = %Text
@onready var keys: HBoxContainer = %Keys
@onready var count_label: Label = %CountLabel
@onready var tip_label: Label = %TipLabel
@onready var bar: ProgressBar = %Bar


func _ready() -> void:
	InputHints.changed.connect(update_keys)


func show_lesson(new_lesson: Dictionary, number: int, total: int) -> void:
	lesson = new_lesson
	step_label.text = "LESSON %d OF %d" % [number, total]
	title.text = lesson.title
	title.modulate = Color.WHITE
	text.text = lesson.text
	count_label.hide()
	bar.hide()
	tip_label.hide()
	update_keys()
	pop()


func show_success() -> void:
	title.text = "Nice!"
	title.modulate = Color("7ee06a")
	tip_label.hide()
	pop()


func show_count(label: String, count: int, goal: int) -> void:
	count_label.text = "%s: %d / %d" % [label, count, goal]
	count_label.show()


func show_tip(tip: String) -> void:
	tip_label.text = tip
	tip_label.visible = tip != ""


func show_bar(amount: float) -> void:
	bar.value = amount
	bar.show()


func update_keys() -> void:
	skip_label.text = "+: pause / skip" if InputHints.using_controller else "Esc: pause / skip"
	for child in keys.get_children():
		keys.remove_child(child)
		child.queue_free()
	if lesson.is_empty():
		return
	for word in lesson.pad if InputHints.using_controller else lesson.keys:
		add_key(word)


func add_key(word: String) -> void:
	var label := Label.new()
	label.text = word
	label.add_theme_font_size_override("font_size", KEY_FONT_SIZE)
	if not word in PLAIN_WORDS:
		label.add_theme_stylebox_override("normal", key_style)
		label.add_theme_color_override("font_color", Color("1c1f26"))
	keys.add_child(label)


func pop() -> void:
	box.reset_size() # shrink back down if the last lesson was taller.
	# Juice: a little bounce whenever the box changes.
	box.pivot_offset = Vector2(box.size.x * 0.5, 0.0)
	var tween := create_tween()
	tween.tween_property(box, "scale", Vector2.ONE * 1.05, 0.08)
	tween.tween_property(box, "scale", Vector2.ONE, 0.15)
