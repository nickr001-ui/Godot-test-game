extends CharacterBody3D

@export var speed = 7.0
@export var jump_velocity = 7.0
@export var mouse_sensitivity = 0.002
var attack_timer = 0.0
var attack_cooldown = 0.6

@onready var head = $Head
@onready var interact_ray = $Head/InteractRay

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_to_group("player")

func _unhandled_input(event):
	# --- MOUSE LOOK ---
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, -PI/2.0, PI/2.0)

		# --- ATTACK ---
	if event.is_action_pressed("attack") and attack_timer <= 0:
		attack_timer = attack_cooldown
		interact_ray.force_raycast_update()
		if interact_ray.is_colliding():
			var hit = interact_ray.get_collider()
			
			# Check the hit object first, then its parent if needed
			var target = hit
			if not target.has_method("take_damage"):
				target = hit.get_parent()
				
			if target and target.has_method("take_damage"):
				target.take_damage(GameState.get_weapon_damage())

	# --- INTERACT ---
	if event.is_action_pressed("interact"):
		interact_ray.force_raycast_update()
		if interact_ray.is_colliding():
			var hit = interact_ray.get_collider()
			var target = hit
			if not target.has_method("interact"):
				target = hit.get_parent()
				
			if target and target.has_method("interact"):
				target.interact()

func _physics_process(delta):
	attack_timer -= delta

	if not is_on_floor():
		velocity.y -= 22.0 * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backwards")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		
	move_and_slide()

func take_damage(amount: float):
	GameState.take_damage(amount)
