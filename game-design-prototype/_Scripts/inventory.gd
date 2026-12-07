extends CanvasLayer

func _ready() -> void:
	PlayerInventory.inventory_updated.connect(_on_inventory_updated)

func _on_inventory_updated(item_name: String, count: int) -> void:
	match item_name:
		"raw":
			$RawMeat.text = "Raw Meat: " + str(count)
		"smoked":
			$SmokedMeat.text = "Smoked Meat: " + str(count)
		"brined":
			$BrinedMeat.text = "Brined Meat: " + str(count)
		"salted":
			$SaltedMeat.text = "Salted Meat: " + str(count)
		"cooked":
			$CookedMeat.text = "Cooked Meat: " + str(count)
		"salt":
			$Salt.text = "Salt: " + str(count)
		"brine":
			$Brine.text = "Brine: " + str(count)
		"gold":
			$Gold.text = "Gold: " + str(count)
		"firewood":
			$Firewood.text = "Firewood: " + str(count)
