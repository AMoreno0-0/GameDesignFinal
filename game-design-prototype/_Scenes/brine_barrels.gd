extends Node3D

var barrel_hover:bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AddMeat.visible = false
	$OpenButton.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("left_click") and $OpenButton.visible == false:
		if barrel_hover:
			$OpenButton.visible = true

func _on_barrel_mouse_entered() -> void:
	barrel_hover = true

func _on_barrel_mouse_exited() -> void:
	barrel_hover = false

func _on_open_button_down() -> void:
	$OpenButton.visible = false
	$AddMeat.visible = true

func _on_add_button_down() -> void:
	for item in PlayerInventory.inventory:
		if item == "raw" and PlayerInventory.inventory[item][1] > 0:
			StorehouseInventory._add_item(Meat.new("brined", 2, false))
			PlayerInventory._delete_item(Meat.new("raw", 2, false))
			$AddMeat/MeatCount.text = "Brined Meat: " + str(StorehouseInventory.inventory["brined"][1])
