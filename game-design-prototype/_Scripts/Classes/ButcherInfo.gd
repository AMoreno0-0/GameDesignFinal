extends ShopInfo
class_name ButcherInfo

func _init(shop_name:String = "Butcher", possible_inv:Array[Item] = [], stock:int = 4) -> void:
	possible_inv = [Animal.new("Deer", 40), Animal.new("Rabbit", 25), Animal.new("Boar", 40), Animal.new("Squirrel", 25)]
	super(shop_name, possible_inv, stock)
	
