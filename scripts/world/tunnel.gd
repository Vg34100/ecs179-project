@tool
class_name Tunnel
extends Node3D
# A passage through rock, running along this node's z axis. Olimar, Pikmin,
# enemies and carried treasure can all go through it. The roof fades out while
# Olimar is inside so the camera can still see him and his squad.
# Line the tunnel up with the path from a treasure to the ship, because carried
# objects walk in a straight line to their delivery point.

@export var length: float = 6.0:
	set(value):
		length = value
		rebuild()
@export var inner_width: float = 5.0:
	set(value):
		inner_width = value
		rebuild()
@export var inner_height: float = 2.6:
	set(value):
		inner_height = value
		rebuild()
@export var wall_thickness: float = 2.0:
	set(value):
		wall_thickness = value
		rebuild()
@export var total_height: float = 4.5:
	set(value):
		total_height = value
		rebuild()
@export var rock_color := Color(0.29, 0.30, 0.31):
	set(value):
		rock_color = value
		rebuild()
@export var floor_color := Color(0.22, 0.20, 0.17):
	set(value):
		floor_color = value
		rebuild()
@export_range(0.0, 1.0) var faded_alpha: float = 0.12
@export var fade_time: float = 0.25

var rock: StaticBody3D
var roof_material: StandardMaterial3D
var inside: Area3D
var fade_tween: Tween


func _ready() -> void:
	rebuild()


func rebuild() -> void:
	if not is_node_ready():
		return
	for child in get_children():
		if child.name.begins_with("Generated"):
			remove_child(child)
			child.queue_free()

	rock = StaticBody3D.new()
	rock.name = "GeneratedRock"
	add_child(rock)
	var wall_material := make_material(rock_color)
	var wall_x := (inner_width + wall_thickness) * 0.5
	var wall_size := Vector3(wall_thickness, total_height, length)
	add_box(rock, "LeftWall", Vector3(-wall_x, total_height * 0.5, 0.0), wall_size, wall_material)
	add_box(rock, "RightWall", Vector3(wall_x, total_height * 0.5, 0.0), wall_size, wall_material)

	roof_material = make_material(rock_color)
	var roof_height := total_height - inner_height
	add_box(rock, "Roof", Vector3(0.0, inner_height + roof_height * 0.5, 0.0),
		Vector3(inner_width, roof_height, length), roof_material)

	# a darker strip on the floor so the entrance reads from far away.
	var strip := MeshInstance3D.new()
	strip.name = "GeneratedFloor"
	var plane := PlaneMesh.new()
	plane.size = Vector2(inner_width, length)
	plane.material = make_material(floor_color)
	strip.mesh = plane
	strip.position.y = 0.01
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(strip)

	inside = Area3D.new()
	inside.name = "GeneratedInside"
	inside.collision_layer = 0
	inside.collision_mask = 2
	var area_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(inner_width, inner_height, length)
	area_shape.shape = box
	area_shape.position.y = inner_height * 0.5
	inside.add_child(area_shape)
	add_child(inside)
	if not Engine.is_editor_hint():
		inside.body_entered.connect(_on_body_entered)
		inside.body_exited.connect(_on_body_exited)


func add_box(body: StaticBody3D, part: String, at: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var visual := MeshInstance3D.new()
	visual.name = part + "Mesh"
	visual.mesh = mesh
	visual.position = at
	body.add_child(visual)
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.name = part + "Collision"
	collider.shape = shape
	collider.position = at
	body.add_child(collider)


func make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		fade_roof(faded_alpha)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		fade_roof(1.0)


func fade_roof(alpha: float) -> void:
	if fade_tween != null:
		fade_tween.kill()
	# only use transparency while faded. opaque rock sorts and shadows better.
	roof_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fade_tween = create_tween()
	fade_tween.tween_property(roof_material, "albedo_color:a", alpha, fade_time)
	if alpha >= 1.0:
		fade_tween.tween_callback(func() -> void:
			roof_material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED)


func is_roof_faded() -> bool:
	return roof_material.albedo_color.a < 0.5
