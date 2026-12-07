extends CanvasLayer

func _on_start_button_button_down() -> void:
	TickManager.start()   # starts the game clock (speed: TickManager's test_mode)
	LocationHandler.start = "mainmenu"
	LocationHandler.location = "homestead"
	Ui.visible = true
	var main_ui:Node2D = Ui.get_node("MainUI")
	main_ui.visible = true
	for child in main_ui.get_children():
		if child.name != "Pause Menu":
			child.visible = true
		
	var moon_ui:Node2D = Ui.get_node("MoonUI")
	moon_ui.visible = true
	for child in moon_ui.get_children():
		if child.name != "Calendar" and child.name != "ReferenceRect" and child.name != "SpoilTracker":
			child.visible = true
		
	#Ui.get_node("MoonUI/Moon").visible = true
		
	get_tree().change_scene_to_file("res://_Scenes/Homestead.tscn")

func _on_quit_button_button_down() -> void:
	get_tree().quit()
