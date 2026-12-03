extends CanvasLayer

func _ready() -> void:
	PlayerInventory.inventory_updated.connect(_on_inventory_updated)

func _on_inventory_updated(item_name: String, count: int) -> void:
	var count_str := str(count)
	match item_name:
		"raw":
			$RawMeat.text = "Raw Meat: " + count_str
		"smoked":
			$SmokedMeat.text = "Smoked Meat: " + count_str
		"brined":
			$BrinedMeat.text = "Brined Meat: " + count_str
		"salted":
			$SaltedMeat.text = "Salted Meat: " + count_str
		"cooked":
			$CookedMeat.text = "Cooked Meat: " + count_str
		"salt":
			$Salt.text = "Salt: " + count_str
		"brine":
			$Brine.text = "Brine: " + count_str
