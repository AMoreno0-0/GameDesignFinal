extends Node

var fear:float
var trust:float
signal fear_updated(town_fear:float)
signal trust_updated(town_trust:float)

func update_fear(fear_change:float) -> void:
	fear_updated.emit(fear_change)
	
func update_trust(trust_change:float) -> void:
	trust_updated.emit(trust_change)

		
		
		
