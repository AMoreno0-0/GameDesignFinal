extends Item
class_name Preservative

var effectiveness:int

func _init(item_name:String = "", item_price:int = 0) -> void:
	match item_name:
		"salt":
			effectiveness = 1200
			item_price = 6
		"brine":
			effectiveness = 900
			item_price = 3
		"firewood":
			effectiveness = 600
			item_price = 2
	super(item_name, item_price)
	
func _get_effectiveness():
	return effectiveness
	
