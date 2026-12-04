extends Node

var hunger:float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PlayerHunger.hunger_updated.connect(_on_hunger_updated)
	TickManager.phase_updated.connect(_on_phase_updated)
	hunger = 2
	
func _on_hunger_updated(satiation:float = 0) -> void:	
	hunger -= satiation
	print(hunger)
	
func _on_phase_updated(phase:int) -> void:
	match MoonPhaseHandler.phase[phase]:
		"new":
			hunger = 2
		"waxing crescent":
			hunger = 2.5
		"first quarter":
			hunger = 2.75
		"waxing gibbous":
			hunger = 3
		"full":
			hunger = 5
		"waning gibbous":
			hunger = 3
		"last quarter":
			hunger = 2.75
		"waning crescent":
			hunger = 2.5
