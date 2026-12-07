extends Node3D

var hover:bool = false
@export var meat_type:String
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AddMeat.visible = false
	$AddMeat/MeatCount.visible = false
	$OpenButton.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("left_click") and $OpenButton.visible == false:
		if hover:
			$OpenButton.visible = true

func _on_mouse_entered() -> void:
	hover = true

func _on_mouse_exited() -> void:
	hover = false

func _on_open_pressed() -> void:
	if $OpenButton/Open.text == "Open":
		$OpenButton/Open.text = "Close"
		$AddMeat.visible = true
		$AddMeat/MeatCount.visible = true
	else:
		$OpenButton.visible = false
		$AddMeat.visible = false
		$AddMeat/MeatCount.visible = false

func _on_add_pressed() -> void: #turns raw meat into preserved meat
	var piece = PlayerInventory.remove_one("raw") as Meat #takes a raw piece from the player
	if piece == null:
		return #if the player has no meat to preserve stops here
	StorehouseInventory._add_item(Meat.new(meat_type, piece.size, piece.hunted))
	#for item in PlayerInventory.inventory:
	#	if item == "raw" and PlayerInventory.inventory[item][1] > 0:
	#		StorehouseInventory._add_item(Meat.new(meat_type, 2, false))
	#		PlayerInventory._delete_item(Meat.new("raw", 2, false))
	$AddMeat/MeatCount.text = meat_type.capitalize() + "Meat: " + str(StorehouseInventory.count_items(meat_type))


func _on_take_pressed() -> void:
	var piece = StorehouseInventory.remove_one(meat_type) as Meat
	if piece == null:
		return
	PlayerInventory._add_item(piece)
	$AddMeat/MeatCount.text = meat_type.capitalize() + "Meat: " + str(StorehouseInventory.count_items(meat_type))
	

	
