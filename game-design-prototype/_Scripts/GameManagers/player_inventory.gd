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

var gold: int = 10
func _buy_item(item:Item) -> bool:
	if item.price <= 0 or gold < item.price:
		return false
	gold -= item.price
	_add_item(item)
	inventory_updated.emit("gold", gold)
	return true


#func _buy_item(item:Item) -> bool:
#	if item.name == "gold" or item.price <= 0 or inventory["gold"][1] < item.price:
#		return false
#		
#	_add_item(item)
#	inventory_updated.emit("gold", inventory["gold"][1])
#	return true

func _sell_item(item:Item) -> bool:
	var pieces = inventory.get(item.name, [])
	if item.price <= 0 or not pieces.has(item):
		return false
	pieces.erase(item)
	inventory_updated.emit(item.name, pieces.size())
	gold += item.price
	inventory_updated.emit("gold", gold)
	return true 
#	if item.name == "gold" or not inventory.has(item.name) or inventory[item.name][1] <= 0 or item.price <= 0:
#		return false
#		
	# Cancel one existing spoil timer for the sold meat category.
#	if item is Meat:
#		for meat in TickManager.active_timers.keys():
#			if meat == item:
#				TickManager.active_timers[meat].queue_free()
#				TickManager.active_timers.erase(meat)
#				break
				
#	_delete_item(item)
#	inventory["gold"][1] += item.price
#	inventory_updated.emit("gold", inventory["gold"][1])
#	return true
