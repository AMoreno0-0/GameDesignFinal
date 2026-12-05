extends CanvasLayer

func _on_start_button_button_down() -> void:
	TickManager.start_timer(10.0)
	LocationHandler.start = "main menu"
	LocationHandler.location = "homestead"
	get_tree().change_scene_to_file("res://_Scenes/Homestead.tscn")

func _on_quit_button_button_down() -> void:
	get_tree().quit()
