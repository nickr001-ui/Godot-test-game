extends CharacterBody3D

@export var speed = 4.5
@export var aggro_range = 30.0
@export var leash_range = 50.0
@export var damage = 10.0
@export var attack_cooldown = 1.5

var player = null
var gravity = 22.0
var attack_timer = 0.0
var health = 20.0
var spawn_position = Vector3.ZERO

func _ready():
	spawn_position = global_position

func _physics_process(delta):
	# 1. ALWAYS apply gravity, even if we don't have a player yet
	if not is_on_floor():
		velocity.y -= gravity * delta
		
	attack_timer -= delta

	# 2. Find the player (Try the group first, then look for the node named "Player")
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			player = get_tree().current_scene.find_child("Player", true, false)

	# 3. Chase logic
	if player != null:
		var dist_to_player = global_position.distance_to(player.global_position)
		var dist_to_spawn = global_position.distance_to(spawn_position)
		
		if dist_to_player < aggro_range and dist_to_spawn < leash_range:
			var direction = (player.global_position - global_position).normalized()
			direction.y = 0 
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			
			if direction.length() > 0.1:
				look_at(player.global_position, Vector3.UP)
				rotation.x = 0 
				rotation.z = 0
				
			if dist_to_player < 2.0 and attack_timer <= 0.0:
				attack_timer = attack_cooldown
				player.take_damage(damage)
		else:
			# Return to spawn if too far or player is gone
			if dist_to_spawn > 1.0:
				var home_dir = (spawn_position - global_position).normalized()
				home_dir.y = 0
				velocity.x = home_dir.x * (speed * 0.5)
				velocity.z = home_dir.z * (speed * 0.5)
			else:
				velocity.x = move_toward(velocity.x, 0, speed)
				velocity.z = move_toward(velocity.z, 0, speed)
	else:
		# If we can't find the player, just stop moving horizontally
		velocity.x = 0
		velocity.z = 0
		
	move_and_slide()

func take_damage(amount: float):
	health -= amount
	show_floating_text("-" + str(amount), Color.RED)
	if health <= 0:
		GameState.gold += 5 
		queue_free()

func show_floating_text(text: String, color: Color):
	var label = Label3D.new()
	label.text = text
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 64
	label.outline_size = 12
	add_child(label)
	label.position = Vector3(0, 2.0, 0)
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", 4.0, 1.0)
	tween.tween_property(label, "modulate:a", 0.0, 1.0)
	tween.chain().tween_callback(label.queue_free)
