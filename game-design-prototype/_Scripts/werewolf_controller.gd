extends CharacterBody3D
# Werewolf AI, in priority order:
#   1. Eat set-aside meat in this scene ("wolf_meat" group).
#   2. Walk to the exit that leads to a scene that has set-aside meat.
#   3. Only if no set-aside meat is left anywhere AND its hunger bar is below
#      HungerManager.raid_threshold: head for the village ("village" group).
#   4. Otherwise stay put.

@export var speed := 10.0
# The wolf only moves left/right. A target further away than this in z is on
# another forest layer, so the wolf asks the forest to move it to that layer.
@export var layer_gap := 12.0

var _layer_request_for: Node3D = null

func _physics_process(_delta: float) -> void:
	velocity = Vector3.ZERO
	var target := _pick_target()
	if target != null and not PauseHandler.paused:
		var dz := target.global_position.z - global_position.z
		if absf(dz) > layer_gap:
			if _layer_request_for != target:
				_layer_request_for = target
				Werewolf.wants_to_reach.emit(target.global_position.z)
		else:
			var dx := target.global_position.x - global_position.x
			if absf(dx) > 0.1:
				velocity.x = signf(dx) * speed
				
	move_and_slide()

func _pick_target() -> Node3D:
	var meat := _nearest(get_tree().get_nodes_in_group("wolf_meat"))
	if meat != null:
		return meat

	var meat_exit := _nearest(_exits_toward_meat())
	if meat_exit != null:
		return meat_exit

	if HungerManager.wolf_wants_village() and not Werewolf.has_meat_anywhere():
		return _nearest(get_tree().get_nodes_in_group("village"))
	return null

func _exits_toward_meat() -> Array:
	var here := get_tree().current_scene.name.to_lower()
	var scenes: Array[String] = Werewolf.scenes_with_meat()
	scenes.erase(here)
	var exits := []
	for exit in get_tree().get_nodes_in_group("scene_exit"):
		if exit.destination_name.to_lower() in scenes:
			exits.append(exit)
	return exits

func _nearest(nodes: Array) -> Node3D:
	var closest: Node3D = null
	var closest_dist := INF
	for node in nodes:
		if not node is Node3D or node.is_queued_for_deletion():
			continue
		var dist := global_position.distance_squared_to(node.global_position)
		if dist < closest_dist:
			closest_dist = dist
			closest = node
	return closest
  
  
#@export var speed = 10.0
#@export var acceleration = 30
#@export var deceleration = 100000
#@export var player:CharacterBody3D = null

#var out_of_food:bool = false

#func _ready() -> void:
	#pass
	
#func _find_nearest_meat() -> Node3D:
	#var forest_meat = get_tree().get_nodes_in_group("werewolf_food")
	#var closest_meat: Node3D = null
	#var closest_dist_sq: float = INF
	#for meat in forest_meat:
		#var dist_sq = global_position.distance_squared_to(meat.global_position)
		#if dist_sq < closest_dist_sq:
			#closest_dist_sq = dist_sq
			#closest_meat = meat
			
	#return closest_meat
		
#func _physics_process(delta: float) -> void:
	#var target:Node3D = _find_nearest_meat()
	
	#if target != null:
		#out_of_food = false
		#var direction: Vector3 = global_position.direction_to(target.global_position)
		#direction.y = 0
		#direction.z = 0
		#velocity = direction * speed
	#else:
		#velocity = Vector3.ZERO
		#if not out_of_food:
			#out_of_food = true
			#Werewolf.no_food.emit()
		
	#move_and_slide()
