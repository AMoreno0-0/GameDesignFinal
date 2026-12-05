extends Node

var hunger:float
signal hunger_updated(satiation:float)

func eat_food(satiation:float) -> void:
	hunger_updated.emit(satiation, true)

		
		
		
