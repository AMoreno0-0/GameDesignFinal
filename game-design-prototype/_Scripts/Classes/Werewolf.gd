extends Node

var werewolf: CharacterBody3D = null

# Emitted when the wolf's target is on another forest layer (further away in z),
# so the forest can move the wolf onto that layer. z = the target's z position.
signal wants_to_reach(z: float)

# Meat the player set aside for the wolf, so it survives scene changes.
# Key: the spot's node path, e.g. "/root/forest/Hunting/.../TreeTarget".
# Value: Array of satiation values (one per piece of meat).
var stash: Dictionary = {}

func set_aside(spot_id: String, satiation: float) -> void:
	if not stash.has(spot_id):
		stash[spot_id] = []
	stash[spot_id].append(satiation)

func take(spot_id: String, satiation: float) -> void:
	if stash.has(spot_id):
		stash[spot_id].erase(satiation)   # removes one piece with that value

func meat_at(spot_id: String) -> Array:
	return stash.get(spot_id, [])

func has_meat_anywhere() -> bool:
	for pieces in stash.values():
		if not pieces.is_empty():
			return true
	return false

# Lower-case names of the scenes that have set-aside meat, e.g. ["forest"].
# These match a SceneExit's destination_name.
func scenes_with_meat() -> Array[String]:
	var scenes: Array[String] = []
	scenes.append("res://_Scenes/Town.tscn")
	for spot_id in stash:
		if stash[spot_id].is_empty():
			continue
		var scene_name: String = spot_id.get_slice("/", 2).to_lower()
		if not scenes.has(scene_name):
			scenes.append(scene_name)
	return scenes
