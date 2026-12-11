extends Node3D

@export var tree_scene: PackedScene
@export var tree_count: int = 600
@export var rock_scene: PackedScene
@export var rock_count: int = 150
@export var wolf_scene: PackedScene
@export var wolf_count: int = 40

func _ready():
	await get_tree().process_frame 
	var terrain = get_parent().get_node("Terrain")
	
	# Spawn Trees
	if tree_scene:
		for i in range(tree_count):
			var rx = randf_range(-380.0, 380.0)
			var rz = randf_range(-380.0, 380.0)
			
			# Keep Village and Castle clear
			if Vector2(rx, rz).distance_to(Vector2(0, 0)) < 45.0: continue
			if Vector2(rx, rz).distance_to(Vector2(250, -200)) < 80.0: continue
			if terrain.is_on_trail(rx, rz): continue # Don't spawn on the trail
			
			var ry = terrain.get_height_at(rx, rz)
			var tree = tree_scene.instantiate()
			tree.position = Vector3(rx, ry, rz)
			tree.rotation.y = randf() * TAU
			tree.scale = Vector3.ONE * randf_range(0.8, 1.8)
			add_child(tree)

	# Spawn Rocks
	if rock_scene:
		for i in range(rock_count):
			var rx = randf_range(-380.0, 380.0)
			var rz = randf_range(-380.0, 380.0)
			if Vector2(rx, rz).distance_to(Vector2(0, 0)) < 35.0: continue
				
			var ry = terrain.get_height_at(rx, rz)
			var rock = rock_scene.instantiate()
			rock.position = Vector3(rx, ry + 0.5, rz)
			rock.rotation.y = randf() * TAU
			add_child(rock)

	# Spawn Wolves
	if wolf_scene:
		for i in range(wolf_count):
			var rx = randf_range(-350.0, 350.0)
			var rz = randf_range(-350.0, 350.0)
			
			# Don't spawn wolves in town
			if Vector2(rx, rz).distance_to(Vector2(0, 0)) < 50.0: continue
				
			var ry = terrain.get_height_at(rx, rz)
			var wolf = wolf_scene.instantiate()
			wolf.position = Vector3(rx, ry + 1.0, rz) 
			add_child(wolf)

	# TEST WOLF
	if wolf_scene:
		var test_wolf = wolf_scene.instantiate()
		test_wolf.position = Vector3(5, 1, 5) # Spawns 5 meters away from the campfire
		add_child(test_wolf)
