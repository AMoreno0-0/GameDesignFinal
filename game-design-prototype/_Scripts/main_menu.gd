extends CanvasLayer

func _on_start_button_button_down() -> void:
	TickManager.start()   # starts the game clock (speed: TickManager's test_mode)
	LocationHandler.start = "mainmenu"
	LocationHandler.location = "homestead"
	UiManager.show_ui(true)
	
	get_tree().change_scene_to_file("res://_Scenes/Homestead.tscn")

func _on_quit_button_button_down() -> void:
	get_tree().quit()
