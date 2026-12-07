extends Node

var layer:int = 0
var layer_exit:Area3D
var curr_layer:Node3D
var player_tween:Tween
var wolf_tween:Tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Werewolf.wants_to_reach.connect(_on_wolf_wants_to_reach)
	for child in get_children():
		child.visible = false
		var layer_exit: Area3D = child.get_node("ForestLayer")
		layer_exit.monitoring = false
		layer_exit.get_node("Enter").visible = false
		layer_exit.body_entered.connect(_on_body_entered)
		layer_exit.body_exited.connect(_on_body_exited)
	
	if LocationHandler.start == "homestead":
		_change_layer(0)
	else:
		_change_layer(1)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and layer_exit.get_node("Enter").visible:
		_change_layer(layer + 1)
	if Input.is_action_just_pressed("back") and layer_exit.get_node("Enter").visible:
		_change_layer(layer - 1)
		
# The wolf's target (set-aside meat, or the town entrance) is on another layer.
# Layers are about 30 units apart in z, starting near z = 3.
func _on_wolf_wants_to_reach(target_z: float) -> void:
	var index := clampi(roundi((3.0 - target_z) / 30.0), 0, get_child_count() - 1)
	if index != layer:
		_change_layer(index)
	if is_instance_valid(Werewolf.werewolf):
		if wolf_tween and wolf_tween.is_valid():
			wolf_tween.kill()
			
		wolf_tween = create_tween()
		wolf_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		wolf_tween.tween_property(Werewolf.werewolf, "global_position:z", target_z, 0.4)
	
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
		var target_player_z:float = Player.player.global_position.z + z_change
		animal_z = int(Player.player.global_position.z) - 2
		
		if player_tween and player_tween.is_valid():
			player_tween.kill()
			
		player_tween = create_tween()
		player_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		player_tween.tween_property(Player.player, "global_position:z", target_player_z, 0.3)
		
	layer = index
	get_parent().spawn_animals(animal_z)
	
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		layer_exit.get_node("Enter").visible = true
		
func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		layer_exit.get_node("Enter").visible = false
