extends Node

var hunger:float
var phase_hunger:float
var wolf_hunger:float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PlayerHunger.hunger_updated.connect(_on_hunger_updated)
	WerewolfHunger.hunger_updated.connect(_on_hunger_updated)
	TickManager.phase_updated.connect(_on_phase_updated)
	hunger = 0
	
func _set_wolf_hunger() -> void:
	wolf_hunger = phase_hunger - hunger
	
func _on_hunger_updated(satiation:float = 0, is_wolf:bool = false) -> void:	
	if is_wolf == false:
		hunger += satiation
	else:
		wolf_hunger -= satiation
		
	print(wolf_hunger)
	
func _on_phase_updated(phase:int) -> void:
	match MoonPhaseHandler.phase[phase]:
		"new":
			phase_hunger = 2
		"waxing crescent":
			phase_hunger = 2.5
		"first quarter":
			phase_hunger = 2.75
		"waxing gibbous":
			phase_hunger = 3
		"full":
			phase_hunger = 5
		"waning gibbous":
			phase_hunger = 3
		"last quarter":
			phase_hunger = 2.75
		"waning crescent":
			phase_hunger = 2.5
	_set_wolf_hunger()
