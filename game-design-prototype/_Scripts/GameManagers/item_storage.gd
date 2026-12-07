class_name ItemStorage
extends Node

signal inventory_updated(item_name: String, new_count: int)
signal item_spoiled(item_name: String)

var inventory = {}
var display_name = "inventory"
	
# -------- Adding and Removing Items --------
func _add_item(item:Item):
	if not inventory.has(item.name):
		inventory[item.name] = []
	inventory[item.name].append(item)
	inventory_updated.emit(item.name, count_items(item.name))
	#print(inventory)
	if item is Meat:
		TickManager._start_meat_timer(item, display_name)
	
func remove_one(item_name: String):
	var item_pieces = inventory.get(item_name, [])
	if item_pieces.size() == 0:
		print(item_name)
		print(inventory.get(item_name))
		print("pieces" + str(item_pieces))
		print("inventory" + str(inventory))
		return null #prevents item counts from going below zero 
		
	#removes meat closest to spoiling 
	var best_piece = item_pieces[0] 
	#for piece in item_pieces:
		#if piece is Meat and best_piece is Meat: 
			#if piece.hours_left < best_piece.hours_left:
				#best_piece = piece
				
	item_pieces.erase(item_pieces[0])
	inventory_updated.emit(item_name, item_pieces.size())
	return best_piece
	
func _delete_item(item: Item):
	return remove_one(item.name)
	
# ---- Other ----
func count_items(item_name: String) -> int: #counts number of pieces by kind
	var item_pieces = inventory.get(item_name, [])
	return item_pieces.size()	
	
func has_any(item_names: Array): #Checks if there is at least one piece ex.) has_any(['raw'])
	for item_name in item_names:
		if count_items(item_name) > 0:
			return true
	return false
			
			
	
