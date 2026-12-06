extends Node3D

const meat = preload("res://_Scenes/WerewolfMeat.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlaceMeat.visible = false
	$Area3D/Hang.visible = false
	$PlaceMeat/Raw.pressed.connect(_on_meat_button_pressed.bind("raw"))
	$PlaceMeat/Smoked.pressed.connect(_on_meat_button_pressed.bind("smoked"))
	$PlaceMeat/Brined.pressed.connect(_on_meat_button_pressed.bind("brined"))
	$PlaceMeat/Salted.pressed.connect(_on_meat_button_pressed.bind("salted"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and $Area3D/Hang.visible == true:
		$PlaceMeat.visible = true
	
#func hang_meat(size:int) -> void:

func _on_body_entered(body:Node3D) -> void:
	if body.is_in_group("player"):
		for item in PlayerInventory.inventory.values():
			if item[0] is Meat and item[1] > 0:
				$Area3D/Hang.visible = true
				break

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
