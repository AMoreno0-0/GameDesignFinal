extends Node

@export var location:String
@export var start:String

func change_location(destination: String, scene_path: String) -> void:
	location = destination.strip_edges().to_lower().replace(" ", "")
	start = get_tree().current_scene.name.strip_edges().to_lower().replace(" ", "")
	print(start)
	if location == "town":
		TickManager.phases_away_from_town = 0
		TickManager.town_visited += 1
	get_tree().call_deferred("change_scene_to_file", scene_path)
