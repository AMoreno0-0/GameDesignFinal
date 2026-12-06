extends Node

var fear:float
var trust:float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	TownValues.fear_updated.connect(_on_fear_updated)
	TownValues.trust_updated.connect(_on_trust_updated)
	fear = 0
	trust = 5

func _on_fear_updated(fear_change:float) -> void:	
	fear += fear_change
	$Fear.text = "Fear: " + str(fear)
	
func _on_trust_updated(trust_change:int) -> void:
	trust += trust_change
	$Trust.text = "Trust: " + str(trust)
