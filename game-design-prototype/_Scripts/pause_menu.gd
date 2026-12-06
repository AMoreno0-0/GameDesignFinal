extends CanvasLayer

func _ready() -> void:
	# Keep running while the game is paused, so Space and the buttons still work
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	# Only pause once the game has started (not on the main menu)
	if Input.is_action_just_pressed("pause") and TickManager.running:
		_set_paused(not visible)

func _set_paused(value: bool) -> void:
	visible = value
	PauseHandler.set_paused(value)

func _on_start_button_button_down() -> void:
	_set_paused(false)

func _on_quit_button_button_down() -> void:
	get_tree().quit()
