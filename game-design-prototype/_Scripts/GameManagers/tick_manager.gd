extends Node2D

var timer:Timer
var active_timers:Dictionary = {}
var meat_location:String
var phases_away_from_town:int
var town_visited:int
signal phase_updated(phase: int)

func _ready() -> void:
	timer = Timer.new()
	timer.wait_time = 300.0
	timer.one_shot = false
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer) 
	phases_away_from_town = 0
	town_visited = 0

func start_timer(duration: float = 300.0) -> void:
	timer.start(duration)

func _on_timer_timeout() -> void:
	if MoonPhaseHandler.moon_index == 7:
		MoonPhaseHandler.moon_index = 0
	else:
		MoonPhaseHandler.moon_index += 1
	
	Ui.get_node("MoonUI").change_moon_ui(MoonPhaseHandler.moon_index)
	
	phase_updated.emit(MoonPhaseHandler.moon_index)
	if town_visited == 0:
		phases_away_from_town += 1
	if phases_away_from_town % 3 == 0: 
		TownValues.update_trust(-1)
		
func _start_meat_timer(meat:Meat, location:String) -> void:
	if active_timers.has(meat):
		return
	
	meat_location = location
	var timer:Timer
	timer = Timer.new()
	timer.wait_time = meat.freshness
	timer.one_shot = true
	timer.timeout.connect(_on_meat_spoil.bind(meat))
	add_child(timer) 
	active_timers[meat] = timer
	timer.start()

func _get_time_left(item:Item) -> float:
	if active_timers.has(item):
		return active_timers[item].time_left
	return 0.0
	
func _on_meat_spoil(meat:Meat) -> void:
	if active_timers.has(meat):
		if meat_location == "player_inventory":
			PlayerInventory._delete_item(meat)
		elif meat_location == "storehouse_inventory":
			StorehouseInventory._delete_item(meat)
		
		print(meat.name + " meat spoiled from " + meat_location)
		var timer:Timer = active_timers[meat]
		active_timers.erase(meat)
		timer.queue_free()
		
	
