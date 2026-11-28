extends ShopInfo
class_name GSInfo

func _init(shop_name:String = "General Store", possible_inv:Array[Item] = [], stock:int = 4) -> void:
	possible_inv = [Preservative.new("Salt"), Preservative.new("Brine"), Preservative.new("Firewood"), 
					Preservative.new("Brining Barrel")]
	super(shop_name, possible_inv, stock)
	
