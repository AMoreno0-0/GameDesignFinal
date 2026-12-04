extends Node

var stove_hover:bool = false
var bed_hover:bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Stove/CookButton.visible = false
	$Stove/CookUI.visible = false
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("left_click"):
		if stove_hover:
			$Stove/CookButton.visible = true
		elif bed_hover:
			pass

func _on_stove_mouse_entered() -> void:
	stove_hover = true
	
func _on_stove_mouse_exited() -> void:
	stove_hover = false

func _on_bed_mouse_entered() -> void:
	bed_hover = true

func _on_bed_mouse_exited() -> void:
	bed_hover = false

func _on_cook_button_down() -> void:
	for item in PlayerInventory.inventory.values():
		if item[0] is Meat and item[1] > 0:
			$Stove/CookUI.visible = true
			break
			
	if $Stove/CookUI.visible == false:
		$Stove/CookButton/Label3D.text = "No meat available to cook"
		$Stove/CookButton/Label3D.visible = true

func _on_raw_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("raw", 2, false))
	PlayerInventory._add_item(Meat.new("cooked", 1, false))

func _on_smoked_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("smoked", 2, false))
	PlayerInventory._add_item(Meat.new("cooked", 1, false))

func _on_brined_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("brined", 2, false))
	PlayerInventory._add_item(Meat.new("cooked", 1, false))

func _on_salted_button_down() -> void:
	PlayerInventory._delete_item(Meat.new("salted", 2, false))
	PlayerInventory._add_item(Meat.new("cooked", 1, false))
