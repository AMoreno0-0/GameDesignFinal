class_name ItemStorage
extends Node

signal inventory_updated(item_name: String, new_count: int)
signal item_spoiled(item_name: String)

var inventory = {}
var display_name = "inventory"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_connect_clock.call_deferred()

func _connect_clock() -> void: # When time passes calls on_ticked to update meat
	TickManager.ticked.connect(_on_ticked)
	
# -------- Adding and Removing Items --------
func _add_item(item:Item):
	if not inventory.has(item.name):
		inventory[item.name] = []
	inventory[item.name].append(item)
	inventory_updated.emit(item.name, count_items(item.name))
	
func remove_one(item_name: String):
	var item_pieces = inventory.get(item_name, [])
	if item_pieces.size() == 0:
		return null #prevents item counts from going below zero 
		
	#removes meat closest to spoiling 
	var best_piece = item_pieces[0] 
	for piece in item_pieces:
		if piece is Meat and best_piece is Meat: 
			if piece.hours_left < best_piece.hours_left:
				best_piece = piece
				
	item_pieces.erase(best_piece)
	inventory_updated.emit(item_name, item_pieces.size())
	return best_piece
	
func _delete_item(item: Item):
	return remove_one(item.name)
	
# ---- Spoiling ----
func _on_ticked(game_minutes: float): #Updates meat age and checks for spoilage 
	var hours = game_minutes / 60.0
	for item_name in inventory.keys():
		var item_pieces = inventory[item_name]
		var fresh_pieces = []
		var spoiled_count = 0
		
		for piece in item_pieces: 
			if piece is Meat and piece._get_age(hours):
				spoiled_count += 1
			else:
				fresh_pieces.append(piece)
		inventory[item_name] = fresh_pieces
			
		if spoiled_count > 0:
			print(str(spoiled_count) + " " + item_name + " meat spoiled" )
			for i in spoiled_count:
				item_spoiled.emit(item_name)
			inventory_updated.emit(item_name, fresh_pieces.size())
				
func hours_until_spoil(item_name: String):
	var soonest = -1.0 #-1.0 for if none	
	for piece in inventory.get(item_name, []):
		if piece is Meat:
			if soonest < 0.0 or piece.hours_left < soonest:
				soonest = piece.hours_left
	return soonest
					
func count_spoiling_on(item_name: String, phase_name: String) -> int:
	var total = 0
	for piece in inventory.get(item_name, []):
		if piece is Meat:
			var days_ahead = int((TickManager.hours_into_day() + piece.hours_left) / 24.0)
			var index = (MoonPhaseHandler.moon_index + days_ahead) % MoonPhaseHandler.phase.size()
			if MoonPhaseHandler.phase[index] == phase_name:
				total += 1
	return total
# ---- Other ----
func count_items(item_name: String) -> int: #counts number of pieces by kind
	var item_pieces = inventory.get(item_name, [])
	return item_pieces.size()	
	
func has_any(item_names: Array): #Checks if there is at least one piece ex.) has_any(['raw'])
	for item_name in item_names:
		if count_items(item_name) > 0:
			return true
	return false
			
			
	
