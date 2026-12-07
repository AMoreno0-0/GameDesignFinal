extends ItemStorage

func _init() -> void: 
	display_name = "player's inventory"
	
# Adding and removing items has been moved to item_storage.gd
# This allows the player's inventory and the storehouse inventory 
# to use the same logic for adding/removing items. 
# Also allows the user to eat the meat that will spoil next. 
	
	
	
	
#var inventory:Dictionary
#signal inventory_updated(item_name: String, new_count: int)
	
#func _add_item(item:Item):
#	var curr_count = inventory.get(item.name, [item, 0])[1]
#	curr_count += 1
	
#	inventory[item.name] = [item, curr_count]
#	if item is Meat:
#	inventory_updated.emit(item.name, curr_count)

#func _delete_item(item:Item):
#	var curr_count = inventory.get(item.name, [item, 0])[1]
#	if curr_count < 1: 
#		return null #prevents item count from going negative
#	curr_count -= 1
#	
#	inventory[item.name] = [item, curr_count]
#	inventory_updated.emit(item.name, curr_count)
