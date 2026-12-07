extends ItemStorage
#var inventory:Dictionary
#signal inventory_updated(item_name: String, new_count: int)
	
#func _add_item(item:Meat):
	#var curr_count = inventory.get(item.name, [item, 0])[1]
	#curr_count += 1
	#
	#inventory[item.name] = [item, curr_count]
	#if item is Meat:
		#TickManager._start_meat_timer(item, "player_inventory")
	#inventory_updated.emit(item.name, curr_count)
#
#func _delete_item(item:Item):
	#var curr_count = inventory.get(item.name, [item, 0])[1]
	#curr_count -= 1
	#
	#inventory[item.name] = [item, curr_count]
	#inventory_updated.emit(item.name, curr_count)
func _init() -> void: 
	display_name = "storehouse_inventory"
