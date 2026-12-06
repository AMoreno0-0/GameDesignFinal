extends Node3D
const player_scene:PackedScene = preload("res://_Scenes/Player.tscn")
const werewolf_scene:PackedScene = preload("res://_Scenes/Werewolf.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	TickManager.phase_updated.connect(_werewolf_transform)
	if MoonPhaseHandler.phase[MoonPhaseHandler.moon_index] != "full":
		Player.player = player_scene.instantiate()
		Player.player.scale = Vector3(2.5, 2.5, 2.5)
		add_child(Player.player)
	else:
		Werewolf.werewolf = werewolf_scene.instantiate()
		Werewolf.werewolf.scale = Vector3(5, 5, 5)
		add_child(Werewolf.werewolf)
	var start:String = LocationHandler.start
	var location:String = LocationHandler.location
	var pos:Vector3
	
	if location == "homestead":
		if start == "forest":
			pos = Vector3(13, 1, 3)
		elif start == "mainmenu" or start == "houseinterior":
			pos = Vector3(-8.5, 1, 3)
		elif start == "storehouseinterior":
			pos = Vector3(0, 1, 3)
	elif location == "forest":
		if start == "homestead":
			pos = Vector3(-16, 1, 3)
		elif start == "town":
			pos = Vector3(13, 1, 3)
	elif location == "town":
		pos = Vector3(-10, 1, 3)
		
	if is_instance_valid(Player.player):
		Player.player.global_position = pos
	elif is_instance_valid(Werewolf.werewolf):
		Werewolf.werewolf.global_position = Vector3(pos.x, pos.y + 1, pos.z)

func _werewolf_transform(phase:int) -> void:
	if MoonPhaseHandler.phase[phase] == "full":
		Werewolf.werewolf = werewolf_scene.instantiate()
		Werewolf.werewolf.scale = Vector3(5, 5, 5)
		add_child(Werewolf.werewolf)
		var pos:Vector3 = Player.player.global_position
		Werewolf.werewolf.global_position = Vector3(pos.x, pos.y + 1, pos.z)
		
		Player.player.queue_free()
		
		if LocationHandler.location == "town":
			TownValues.update_fear(1)
			TownValues.update_trust(-1)
