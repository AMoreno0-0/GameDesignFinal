extends Node

var layer:int = 0
var layer_exit:Area3D
var curr_layer:Node3D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Werewolf.no_food.connect(_on_no_food)
	for child in get_children():
		child.visible = false
		var layer_exit: Area3D = child.get_node("ForestLayer")
		layer_exit.monitoring = false
		layer_exit.get_node("Enter").visible = false
		layer_exit.body_entered.connect(_on_body_entered)
		layer_exit.body_exited.connect(_on_body_exited)
	
	_change_layer(0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and layer_exit.get_node("Enter").visible:
		_change_layer(layer + 1)
	if Input.is_action_just_pressed("back") and layer_exit.get_node("Enter").visible:
		_change_layer(layer - 1)
		
func _on_no_food() -> void:
	_change_layer(layer + 1)
	if is_instance_valid(Werewolf.werewolf):
		Werewolf.werewolf.global_position.z -= 27
		
	get_parent().get_parent().get_node("TownEntrance").add_to_group("werewolf_food")
	
func _change_layer(index:int) -> void:
	if index < 0 or index > get_child_count() - 1:
		return
	
	if curr_layer:
		curr_layer.visible = false
		layer_exit.monitoring = false
		layer_exit.get_node("Enter").visible = false
	
	curr_layer = get_child(index)
	curr_layer.visible = true
	
	layer_exit = curr_layer.get_node("ForestLayer")
	layer_exit.monitoring = true
	layer_exit.get_node("Enter").visible = false
	get_tree().call_group("animal", "queue_free")
	
	var animal_z:int = 1
	var z_change:int = -30 if layer < index else 30
	
	if is_instance_valid(Player.player):
		Player.player.global_position.z += z_change
		
	animal_z = z_change - 2
	layer = index
	get_parent().spawn_animals(animal_z)
	
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		layer_exit.get_node("Enter").visible = true
		
func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		layer_exit.get_node("Enter").visible = false
