extends CharacterBody3D

@export var speed = 10.0
@export var acceleration = 30
@export var deceleration = 100000
@export var player:CharacterBody3D = null

var out_of_food:bool = false

func _ready() -> void:
	pass
	
func _find_nearest_meat() -> Node3D:
	var forest_meat = get_tree().get_nodes_in_group("werewolf_food")
	var closest_meat: Node3D = null
	var closest_dist_sq: float = INF
	for meat in forest_meat:
		var dist_sq = global_position.distance_squared_to(meat.global_position)
		if dist_sq < closest_dist_sq:
			closest_dist_sq = dist_sq
			closest_meat = meat
			
	return closest_meat
		
func _physics_process(delta: float) -> void:
	var target:Node3D = _find_nearest_meat()
	
	if target != null:
		out_of_food = false
		var direction: Vector3 = global_position.direction_to(target.global_position)
		direction.y = 0
		direction.z = 0
		velocity = direction * speed
	else:
		velocity = Vector3.ZERO
		if not out_of_food:
			out_of_food = true
			Werewolf.no_food.emit()
		
	move_and_slide()
		

		
