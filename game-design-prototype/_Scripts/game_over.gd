extends Node2D

func _ready() -> void:
	$"Game Over".visible = false
	
func _on_quit_button_pressed() -> void:
	get_tree().quit()
