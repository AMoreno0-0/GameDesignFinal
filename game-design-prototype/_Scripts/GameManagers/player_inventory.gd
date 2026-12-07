extends ItemStorage

func _init() -> void: 
	display_name = "player_inventory"
	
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

#func _add_item(item:Item):
	#var curr_count = inventory.get(item.name, [item, 0])[1]
	#curr_count += 1
	#inventory[item.name] = [item, curr_count]
	#if item is Meat:
		#TickManager._start_meat_timer(item, "player_inventory")
	#inventory_updated.emit(item.name, curr_count)
#
#func _delete_item(item:Item):
	#var curr_count = inventory.get(item.name, [item, 0])[1]
	#if curr_count <= 0:
		#return
	#curr_count -= 1
#
	#inventory[item.name] = [item, curr_count]
	#inventory_updated.emit(item.name, curr_count)

func _buy_item(item:Item) -> bool:
	if item.name == "gold" or item.price <= 0 or inventory["gold"][1] < item.price:
		return false

	inventory["gold"][1] -= item.price
	_add_item(item)
	inventory_updated.emit("gold", inventory["gold"][1])
	return true
#
func _sell_item(item:Item) -> bool:
	if item.name == "gold" or not inventory.has(item.name) or inventory[item.name][1] <= 0 or item.price <= 0:
		return false

	# The current clock tracks spoilage by moon phase, rather than Timer nodes.
	if item is Meat:
		for offset in range(MoonPhaseHandler.phase.size()):
			var phase: String = MoonPhaseHandler.phase[(MoonPhaseHandler.moon_index + offset) % MoonPhaseHandler.phase.size()]
			var records: Dictionary = TickManager.meat_tracker.get(phase, {})
			if records.has(item.name):
				var record: Array = records[item.name]
				if record[0] == "player_inventory" and record[1] > 0:
					record[1] -= 1
					break
#
	_delete_item(item)
	inventory["gold"][1] += item.price
	inventory_updated.emit("gold", inventory["gold"][1])
	return true
