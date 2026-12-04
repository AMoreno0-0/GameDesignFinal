extends Node

@export var location:String = "mapoverview"
@export var start:String

var previous_location: String

func change_location(destination: String, scene_path: String) -> void:
	location = destination.strip_edges().to_lower()
	start = get_tree().current_scene.name.strip_edges().to_lower()
	get_tree().call_deferred("change_scene_to_file", scene_path)

func open_map() -> void:
	var current_scene = get_tree().current_scene
	
	if current_scene == null:
		return
	if current_scene.scene_file_path == "res://_Scenes/MapOverview.tscn":
		return
	
	previous_location = current_scene.scene_file_path
	get_tree().call_deferred("change_scene_to_file", "res://_Scenes/MapOverview.tscn")


func close_map() -> void:
	if previous_location.is_empty():
		return
	
	get_tree().call_deferred("change_scene_to_file", previous_location)
	previous_location = ""
