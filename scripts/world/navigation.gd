extends NavigationRegion3D

# Check through every single child in the tree for Obstacles and
# connect their completed function to rebake here.
func _ready() -> void:
	for node in get_tree().root.find_children("*", "StaticBody3D", true, false):
		if node is Obstacle:
			node.completed.connect(rebake)

# The navigation mesh has to be rebaked whenever an obstacle is removed.
# We wait a little too to make sure that the obstacle's Passage
# was disabled.
func rebake() -> void:
	await get_tree().physics_frame
	bake_navigation_mesh()
