extends Node

var cauldron_hover:bool = false
var bed_hover:bool = false
var table_hover:bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Cauldron/CookButton.visible = false
	$Cauldron/CookUI.visible = false
	$Table/EatUI.visible = false
	$Table/EatButton.visible = false
	$Bed/SleepButton.visible = false
	
	$Cauldron/Area3D.mouse_entered.connect(_on_mouse_entered.bind("cauldron"))
	$Cauldron/Area3D.mouse_exited.connect(_on_mouse_entered.bind("cauldron"))
	$Bed/Area3D.mouse_entered.connect(_on_mouse_entered.bind("bed"))
	$Bed/Area3D.mouse_exited.connect(_on_mouse_entered.bind("bed"))
	$Table/Area3D.mouse_entered.connect(_on_mouse_entered.bind("table"))
	$Table/Area3D.mouse_exited.connect(_on_mouse_entered.bind("table"))
	
	$Cauldron/CookUI/Raw.pressed.connect(_on_cook_meat_pressed.bind("raw"))
	$Cauldron/CookUI/Smoked.pressed.connect(_on_cook_meat_pressed.bind("smoked"))
	$Cauldron/CookUI/Brined.pressed.connect(_on_cook_meat_pressed.bind("brined"))
	$Cauldron/CookUI/Salted.pressed.connect(_on_cook_meat_pressed.bind("salted"))
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("left_click"):
		if cauldron_hover:
			$Cauldron/CookButton.visible = true
		elif bed_hover:
			$Bed/SleepButton.visible = true
		elif table_hover:
			$Table/EatButton.visible = true
			
func _on_mouse_entered(object:String) -> void:
	match object:
		"cauldron":
			cauldron_hover = true
		"bed":
			bed_hover = true
		"table":
			table_hover = true
	
func _on_mouse_exited(object:String) -> void:
	match object:
		"cauldron":
			cauldron_hover = false
		"bed":
			bed_hover = false
		"table":
			table_hover = false

func _on_cook_button_down() -> void: #Updated to fit with item_storage.gd
	if PlayerInventory.has_any(['raw', 'smoked', 'brined', 'salted']):
		$Cauldron/CookUI.visible = true
	if $Cauldron/CookUI.visible == false:
		$Cauldron/CookButton/Label3D.text = "No meat available to cook"
		$Cauldron/CookButton/Label3D.visible = true
	
	
	#for item in PlayerInventory.inventory.values():
	#	if item[0] is Meat and item[1] > 0:
	#		$Cauldron/CookUI.visible = true
	#		break
			
	#if $Cauldron/CookUI.visible == false:
	#	$Cauldron/CookButton/Label3D.text = "No meat available to cook"
	#	$Cauldron/CookButton/Label3D.visible = true

func _on_cook_meat_pressed(type:String) -> void: #Cooks one piece of a chosen kind
	var piece = PlayerInventory.remove_one(type) as Meat
	if piece == null:
		return #Prevents cooking meat the player does not have 
	PlayerInventory._add_item(Meat.new("cooked", piece.size, piece.hunted))
	#PlayerInventory._delete_item(Meat.new(type, 2, false))
	#PlayerInventory._add_item(Meat.new("cooked", 1, false))

func _on_eat_pressed() -> void:
	if PlayerInventory.count_items("cooked") > 0:
		if $Table/EatButton/Eat.text == "Eat":
			$Table/EatButton/Eat.text = "Close"
			$Table/EatUI.visible = true
		elif $Table/EatButton/Eat.text == "Close":
			$Table/EatUI/Eat.visible = false

func _on_big_pressed() -> void:
	$Table/EatButton.visible = false
	if PlayerInventory.remove_one("cooked") == null:
		return #Only eat if there is cooked meat to take 
	HungerManager.eat(1.0)

func _on_small_pressed() -> void:
	$Table/EatButton.visible = false
	if PlayerInventory.remove_one("cooked") == null:
		return #Only eat if there is cooked meat to take 
	HungerManager.eat(0.5)

func _on_sleep_pressed() -> void:
	TickManager.clock.timeout.emit()
	
