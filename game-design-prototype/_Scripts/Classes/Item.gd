class_name Item
extends Resource

var name:String
var price:int

func _init(item_name:String = "", item_price:int = 0) -> void:
	name = item_name
	price = item_price
