extends Node


func show_ui(show:bool) -> void:
	Ui.visible = show
	var main_ui:Node2D = Ui.get_node("MainUI")
	main_ui.visible = show
	for child in main_ui.get_children():
		if child.name != "Pause Menu":
			child.visible = show
		
	var moon_ui:Node2D = Ui.get_node("MoonUI")
	moon_ui.visible = show
	for child in moon_ui.get_children():
		if child.name != "Calendar" and child.name != "ReferenceRect" and child.name != "SpoilTracker":
			child.visible = show
