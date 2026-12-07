extends Node3D
const player_scene:PackedScene = preload("res://_Scenes/Player.tscn")
const werewolf_scene:PackedScene = preload("res://_Scenes/Werewolf.tscn")

# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
  	#TickManager.phase_updated.connect(_werewolf_transform)
	#if MoonPhaseHandler.phase[MoonPhaseHandler.moon_index] != "full":
		#Player.player = player_scene.instantiate()
		#Player.player.scale = Vector3(2.5, 2.5, 2.5)
		#add_child(Player.player)
	#else:
		#Werewolf.werewolf = werewolf_scene.instantiate()
		#Werewolf.werewolf.scale = Vector3(5, 5, 5)
		#add_child(Werewolf.werewolf)
	#var start:String = LocationHandler.start
	#var location:String = LocationHandler.location
	#var pos:Vector3
func _ready() -> void:
	TickManager.werewolf_night_changed.connect(_on_werewolf_night_changed)
	add_child(preload("res://_Scripts/day_night_light.gd").new())   # dims the scene at night
	if TickManager.is_werewolf_night:
		_spawn_werewolf()
	else:
		_spawn_player()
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
			pos = Vector3(13, 1, -27)
	elif location == "town":
		if start == "forest":
			pos = Vector3(-10, 1, 3)
		elif start == "butcherinterior":
			pos = Vector3(4.8, 1, 3)
		elif start == "generalstoreinterior":
			pos = Vector3(-2.6, 1, 3)

	if is_instance_valid(Player.player):
		Player.player.global_position = pos
	elif is_instance_valid(Werewolf.werewolf):
		Werewolf.werewolf.global_position = Vector3(pos.x, pos.y + 1, pos.z)

####
func _spawn_player() -> void:
	Player.player = player_scene.instantiate()
	Player.player.scale = Vector3(2.5, 2.5, 2.5)
	add_child(Player.player)
	Player.player.get_node("Camera3D").make_current()

func _spawn_werewolf() -> void:
	Werewolf.werewolf = werewolf_scene.instantiate()
	Werewolf.werewolf.scale = Vector3(5, 5, 5)
	add_child(Werewolf.werewolf)
	Werewolf.werewolf.get_node("Camera3D").make_current()

# Dusk on a full-moon day (active = true) and the next dawn (active = false)
func _on_werewolf_night_changed(active:bool) -> void:
	if active and is_instance_valid(Player.player) and not is_instance_valid(Werewolf.werewolf):
		# Dusk on the full moon: the player turns into the werewolf where they stand
		var pos:Vector3 = Player.player.global_position
		_spawn_werewolf()
		Werewolf.werewolf.global_position = Vector3(pos.x, pos.y + 1, pos.z)
		Player.player.queue_free()
	###		
		if LocationHandler.location == "town":
			TownValues.update_fear(1)
			TownValues.update_trust(-1)
	###
		Player.player = null
	elif not active and is_instance_valid(Werewolf.werewolf):
		# Dawn: the werewolf turns back into the player where it stands
		var pos:Vector3 = Werewolf.werewolf.global_position
		_spawn_player()
		Player.player.global_position = Vector3(pos.x, pos.y - 1, pos.z)
		Werewolf.werewolf.queue_free()
		Werewolf.werewolf = null
