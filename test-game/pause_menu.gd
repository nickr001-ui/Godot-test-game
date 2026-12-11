extends CanvasLayer

@onready var resume_btn = $ColorRect/VBoxContainer/ResumeButton
@onready var quit_btn = $ColorRect/VBoxContainer/QuitButton

func _ready():
	# Make sure the menu starts hidden
	hide()
	resume_btn.pressed.connect(_on_resume)
	quit_btn.pressed.connect(_on_quit)

func _input(event):
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			_resume_game()
		else:
			_pause_game()

func _pause_game():
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _resume_game():
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_resume():
	_resume_game()

func _on_quit():
	get_tree().quit()
