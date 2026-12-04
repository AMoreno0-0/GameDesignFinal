extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasLayer.visible = false
	$Area3D/Hang.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and $Area3D/Hang.visible == true:
		$CanvasLayer.visible = true
	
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

func _on_raw_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("raw", 2, false))

func _on_smoked_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("smoked", 2, false))

func _on_brined_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("brined", 2, false))

func _on_salted_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("salted", 2, false))
