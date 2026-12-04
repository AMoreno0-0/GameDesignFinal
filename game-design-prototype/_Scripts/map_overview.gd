extends Node2D

func _ready() -> void:
	Ui.get_node("Node2D/Map").hide()
	Ui.get_node("Node2D/Inventory").hide()
	Ui.get_node("Node2D/Moon").hide()

func _exit_tree() -> void:
	Ui.get_node("Node2D/Map").show()
	Ui.get_node("Node2D/Inventory").show()
	Ui.get_node("Node2D/Moon").show()

func _on_button_pressed() -> void:
	LocationHandler.change_location(LocationHandler.start, LocationHandler.previous_location)
