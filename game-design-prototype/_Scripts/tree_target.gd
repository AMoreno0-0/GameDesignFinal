extends Node3D
# A spot where the player can set meat aside for the werewolf.
# Meat hung here is remembered by the Werewolf autoload, so it is still here
# when the player leaves and comes back.

const meat_scene = preload("res://_Scenes/WerewolfMeat.tscn")
const MEAT_TYPES := ["raw", "smoked", "brined", "salted"]

var player_near := false

func _ready() -> void:
	$PlaceMeat.visible = false
	$Area3D/Hang.visible = false
	for type in MEAT_TYPES:
		get_node("CanvasLayer/" + type.capitalize()).pressed.connect(_on_meat_button_pressed.bind(type))

  # Put back the meat that was hung here earlier
	var pieces: Array = Werewolf.meat_at(_spot_id())
	for i in pieces.size():
		_spawn_meat(pieces[i], i)
    
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and $Area3D/Hang.visible == true:
		$PlaceMeat.visible = true


###
func _spot_id() -> String:
	return str(get_path())

func _player_has_meat() -> bool:
	for type in MEAT_TYPES:
		if PlayerInventory.inventory.has(type) and PlayerInventory.inventory[type][1] > 0:
			return true
	return false

func _update_prompt() -> void:
	$Area3D/Hang.visible = player_near and _player_has_meat()
	if not $Area3D/Hang.visible:
		$CanvasLayer.visible = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_near = true
		_update_prompt()

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_near = false
		_update_prompt()

func _on_meat_button_pressed(type: String) -> void:
	if not PlayerInventory.inventory.has(type) or PlayerInventory.inventory[type][1] <= 0:
		return
	var satiation: float = PlayerInventory.inventory[type][0].satiation
	PlayerInventory._delete_item(Meat.new(type, 2, false))
  
  ###
	Werewolf.set_aside(_spot_id(), satiation)
	_spawn_meat(satiation, Werewolf.meat_at(_spot_id()).size() - 1)
	_update_prompt()

###
func _spawn_meat(satiation: float, index: int) -> void:
	var placed_meat = meat_scene.instantiate()
	placed_meat.spot_id = _spot_id()
	placed_meat.satiation = satiation
	add_child(placed_meat)
	# Spread pieces out under the tree so they don't stack on one spot
	placed_meat.position = Vector3(index * 0.6, 0, -1)
###
  

func _on_body_exited(body:Node3D) -> void:
	if body.is_in_group("player"):
		$Area3D/Hang.visible = false
		$PlaceMeat.visible = false

func _on_meat_button_pressed(type:String) -> void:
	for item in PlayerInventory.inventory:
		if item == type and PlayerInventory.inventory[item][1] > 0:
			PlayerInventory._delete_item(Meat.new(type, 2, false))
			var placed_meat = meat.instantiate()
			add_child(placed_meat)
			var pos:Vector3 = Player.player.global_position
			placed_meat.global_position = Vector3(pos.x, pos.y, pos.z - 2)
			if PlayerInventory.inventory[item][1] == 0:
				$PlaceMeat.visible = false
        
#const meat = preload("res://_Scenes/WerewolfMeat.tscn")

# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#$CanvasLayer.visible = false
	#$Area3D/Hang.visible = false
	#$CanvasLayer/Raw.pressed.connect(_on_meat_button_pressed.bind("raw"))
	#$CanvasLayer/Smoked.pressed.connect(_on_meat_button_pressed.bind("smoked"))
	#$CanvasLayer/Brined.pressed.connect(_on_meat_button_pressed.bind("brined"))
	#$CanvasLayer/Salted.pressed.connect(_on_meat_button_pressed.bind("salted"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#if Input.is_action_just_pressed("interact") and $Area3D/Hang.visible == true:
		#$CanvasLayer.visible = true
    
#func hang_meat(size:int) -> void:

#func _on_body_entered(body:Node3D) -> void:
	#if body.is_in_group("player"):
		#for item in PlayerInventory.inventory.values():
			#if item[0] is Meat and item[1] > 0:
				#$Area3D/Hang.visible = true
				#break



#func _on_meat_button_pressed(type:String) -> void:
	#for item in PlayerInventory.inventory:
		#if item == type and PlayerInventory.inventory[item][1] > 0:
			#PlayerInventory._delete_item(Meat.new(type, 2, false))
			#var placed_meat = meat.instantiate()
			#add_child(placed_meat)
			#var pos:Vector3 = Player.player.global_position
			#placed_meat.global_position = Vector3(pos.x, pos.y, pos.z - 2)
