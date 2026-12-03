extends Node
var inventory:Dictionary
signal inventory_updated(item_name: String, new_count: int)
	
func _add_item(item:Item):
	inventory[item.name] = inventory.get(item.name, 0) + 1
	inventory_updated.emit(item.name, inventory[item.name])
