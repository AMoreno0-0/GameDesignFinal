extends Item
class_name Meat

var hunted:bool
var size:int
var freshness:int
var hours_left: float
var satiation:float

func _init(item_name:String, item_size:int, was_hunted:bool, item_price:int = 0) -> void:
	var prices:Array[int] = [0, 1, 2, 3, 4, 5]
	const LARGE:int = 2
	const SMALL:int = 1
	var modifier = {LARGE: 2, SMALL: 0}
	size = item_size
	hunted = was_hunted

	match item_name:
		"raw":
			if hunted:
				item_price = 4
			else:
				item_price = 1
			freshness = 1
			#300
		"smoked":
			item_price = 2
			freshness = 2
			#600
		"brined":
			item_price = 3
			freshness = 3
			#900
		"salted":
			item_price = 4
			freshness = 4
			#1200
		"cooked":	
			item_price = 5
			freshness = 6
			#1800
		"smoked":
			item_price = 2
			freshness = 2
		"brined":
			item_price = 3
			freshness = 3
		"salted":
			item_price = 4
			freshness = 4
		"cooked":	
			item_price = 5
			freshness = 6
			
	satiation = 1 if size == LARGE else 0.5
	item_price += modifier[size]
	super(item_name, item_price)
	
func _get_freshness():
	return freshness
