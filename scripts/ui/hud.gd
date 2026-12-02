extends CanvasLayer
# Shows the day timer, squad count, and selected Pikmin type
# Checks the squad every frame, so the player code doesn't have to change

@export var day_length: float = 300.0 # seconds in one day

const TYPE_COLORS = {
	Pikmin.Type.RED: Color("#ef2b30"),
	Pikmin.Type.YELLOW: Color("#ffe735"),
	Pikmin.Type.BLUE: Color("#287df5"),
} 

var time_left: float = 0.0
var squad: PlayerSquad

@onready var day_bar: ProgressBar = %DayBar
@onready var time_label: Label = %TimeLabel
@onready var squad_label: Label = %SquadLabel
@onready var field_label: Label = %FieldLabel
@onready var type_icon: ColorRect = %TypeIcon
@onready var type_label: Label = %TypeLabel


func _ready() -> void:
	time_left = day_length
	day_bar.max_value = day_length
	var player := get_tree().get_first_node_in_group("player")
	if player:
		squad = player.get_node("Squad")

func _process(delta: float) -> void:
	update_timer(delta)
	update_squad_info()

func update_timer(delta: float) -> void:
	time_left = maxf(time_left - delta, 0.0)
	day_bar.value = time_left
	time_label.text = "%d:%02d" % [int(time_left) / 60, int(time_left) % 60]


func update_squad_info() -> void:
	if squad == null:
		return
	var on_field := get_tree().get_nodes_in_group("pikmin").size()
	squad_label.text = str(squad.squad.size())
	field_label.text = "in squad\n%d on field" % on_field
	
	var selected := squad.selected_type
	var count := squad.count_type(selected)
	type_label.text = "%s x%d" % [squad.TYPE_NAMES[selected], count]
	type_icon.color = TYPE_COLORS[selected]
	# Juice addition: fade the icon when you have none of this type
	type_icon.modulate.a = 1.0 if count > 0 else 0.35
