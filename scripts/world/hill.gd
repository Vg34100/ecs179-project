@tool
class_name Hill
extends StaticBody3D
# One block of terrain for level design: hills, ramps, plateaus and cliffs.
# Each side has its own slope width. A gentle slope (under 45 degrees) can be
# walked on by Olimar, Pikmin, enemies and carried objects. A steep or zero
# slope works as a cliff wall. Change the numbers in the inspector and the
# mesh and collision rebuild right away in the editor.
#
# slope angle = atan(height / slope width)
#   height 2, slope 6 -> 18 deg (easy walk)   height 2, slope 2 -> 45 deg (wall)

@export var top_size := Vector2(4.0, 4.0):
	set(value):
		top_size = value
		rebuild()
@export_range(0.05, 12.0, 0.05) var height: float = 1.0:
	set(value):
		height = value
		rebuild()
# north is -z, south is +z, east is +x, west is -x (before rotating the node).
@export_range(0.0, 30.0, 0.05) var slope_north: float = 2.0:
	set(value):
		slope_north = value
		rebuild()
@export_range(0.0, 30.0, 0.05) var slope_south: float = 2.0:
	set(value):
		slope_south = value
		rebuild()
@export_range(0.0, 30.0, 0.05) var slope_east: float = 2.0:
	set(value):
		slope_east = value
		rebuild()
@export_range(0.0, 30.0, 0.05) var slope_west: float = 2.0:
	set(value):
		slope_west = value
		rebuild()
@export var top_color := Color(0.27, 0.40, 0.18):
	set(value):
		top_color = value
		rebuild()
@export var side_color := Color(0.32, 0.24, 0.16):
	set(value):
		side_color = value
		rebuild()

const SINK_DEPTH := 0.3

# generated children are never saved into the scene, so they're rebuilt on load.
var mesh_instance: MeshInstance3D
var collision: CollisionShape3D


func _ready() -> void:
	rebuild()


func rebuild() -> void:
	if not is_node_ready():
		return
	if mesh_instance == null:
		for child in get_children():
			if child.name.begins_with("Generated"):
				remove_child(child)
				child.free()
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = "GeneratedMesh"
		add_child(mesh_instance)
		collision = CollisionShape3D.new()
		collision.name = "GeneratedCollision"
		add_child(collision)
	var corners := get_corners()
	mesh_instance.mesh = build_mesh(corners)
	var shape := ConvexPolygonShape3D.new()
	shape.points = corners
	collision.shape = shape


func get_corners() -> PackedVector3Array:
	var hx := top_size.x * 0.5
	var hz := top_size.y * 0.5
	# the bottom sits a little under the floor and the slopes keep going down
	# to it. if the ramp started exactly at y = 0, bodies would catch on its
	# bottom edge like a wall instead of walking up.
	var grow := (height + SINK_DEPTH) / height
	return PackedVector3Array([
		# top: 0 north-west, 1 north-east, 2 south-east, 3 south-west
		Vector3(-hx, height, -hz), Vector3(hx, height, -hz),
		Vector3(hx, height, hz), Vector3(-hx, height, hz),
		# bottom, in the same order
		Vector3(-hx - slope_west * grow, -SINK_DEPTH, -hz - slope_north * grow),
		Vector3(hx + slope_east * grow, -SINK_DEPTH, -hz - slope_north * grow),
		Vector3(hx + slope_east * grow, -SINK_DEPTH, hz + slope_south * grow),
		Vector3(-hx - slope_west * grow, -SINK_DEPTH, hz + slope_south * grow),
	])


func build_mesh(c: PackedVector3Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var center := Vector3(0.0, height * 0.5, 0.0)
	# top gets its own grassy material, the four sides share a rock material.
	add_faces(mesh, [[c[0], c[1], c[2], c[3]]], center, top_color)
	add_faces(mesh, [
		[c[0], c[1], c[5], c[4]], # north
		[c[1], c[2], c[6], c[5]], # east
		[c[2], c[3], c[7], c[6]], # south
		[c[3], c[0], c[4], c[7]], # west
	], center, side_color)
	return mesh


func add_faces(mesh: ArrayMesh, quads: Array, center: Vector3, color: Color) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for quad in quads:
		var normal: Vector3 = (quad[1] - quad[0]).cross(quad[2] - quad[0])
		if normal.length_squared() < 0.000001:
			normal = (quad[2] - quad[0]).cross(quad[3] - quad[0])
		if normal.length_squared() < 0.000001:
			continue # a side with no area, nothing to draw.
		var face_center: Vector3 = (quad[0] + quad[1] + quad[2] + quad[3]) * 0.25
		var points: Array = quad
		
		if normal.dot(face_center - center) > 0.0:
			points = [quad[3], quad[2], quad[1], quad[0]]
			normal = -normal
		var outward := -normal.normalized()
		for index in [0, 1, 2, 0, 2, 3]:
			tool.set_normal(outward)
			tool.set_uv(Vector2(points[index].x, points[index].z) * 0.25)
			tool.add_vertex(points[index])
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	tool.set_material(material)
	tool.commit(mesh)
