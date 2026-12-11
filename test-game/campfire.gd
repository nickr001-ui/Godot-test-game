extends StaticBody3D

var base_light_energy = 1.5

func _ready():
	# Create a raycast pointing straight down
	var ray = RayCast3D.new()
	add_child(ray)
	ray.target_position = Vector3(0, -50, 0) # Look 50 meters down
	ray.force_raycast_update()
	
	# If it hits the terrain, snap the campfire exactly to the hit point
	if ray.is_colliding():
		var ground_pos = ray.get_collision_point()
		global_position.y = ground_pos.y
	ray.queue_free() # Delete the raycast, we don't need it anymore

func _process(_delta):
	var fire_light = get_node_or_null("OmniLight3D")
	if fire_light:
		fire_light.light_energy = base_light_energy * randf_range(0.8, 1.2)

func interact():
	GameState.heal(100.0)
	GameState.save_game()
	print("Rested at campfire. Game Saved.")
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3(1.1, 1.1, 1.1), 0.1)
	tween.tween_property(self, "scale", Vector3(1, 1, 1), 0.1)
