extends Node

@export var location:String = "mapoverview"
@export var start:String

func change_location(destination: String, scene_path: String) -> void:
	location = destination.strip_edges().to_lower()
	start = get_tree().current_scene.name.strip_edges().to_lower()
	get_tree().call_deferred("change_scene_to_file", scene_path)
