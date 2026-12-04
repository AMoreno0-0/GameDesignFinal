extends Node

var layer:int = 0
var layer_exit:Area3D
var curr_layer:Node3D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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
	if layer < index:
		Player.player.global_position.z -= 30
		animal_z = Player.player.global_position.z - 2
	elif layer > index:
		Player.player.global_position.z += 30
		animal_z = Player.player.global_position.z - 2
	layer = index
	get_parent().spawn_animals(animal_z)
	
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		layer_exit.get_node("Enter").visible = true
		
func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		layer_exit.get_node("Enter").visible = false
