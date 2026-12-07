extends Item
class_name Meat

var hunted:bool
var size:int
var freshness:float
var hours_left: float
var satiation:float

const FRESHNESS_HOURS := {"raw": 24.0, "smoked": 48.0, #Meat shelf life in game hours
	"brined": 72.0, "salted": 96.0, "cooked": 144.0}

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
		"smoked":
			item_price = 2
		"brined":
			item_price = 3
		"salted":
			item_price = 4
		"cooked":	
			item_price = 5
	freshness = FRESHNESS_HOURS.get(item_name)
	hours_left = freshness
	
	
			
	satiation = 1 if size == LARGE else 0.5
	item_price += modifier[size]
	super(item_name, item_price)
	
func _get_freshness():
	return freshness
	
func _get_age(game_hours: float) -> bool:
	hours_left -= game_hours
	if hours_left <= 0.0:
		return true
	return false
