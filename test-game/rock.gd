extends StaticBody3D

var hp: int = 5

func take_damage(amount: int):
	hp -= amount
	show_floating_text("-" + str(amount), Color.WHITE)
	
	var tween = create_tween()
	tween.tween_property(self, "scale", scale * 0.9, 0.05)
	tween.tween_property(self, "scale", scale, 0.05)
	
	if hp <= 0:
		die()

func die():
	GameState.add_item("stone", 3)
	show_floating_text("+3 Stone", Color.GRAY)
	
	$CollisionShape3D.disabled = true
	await get_tree().create_timer(0.5).timeout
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
