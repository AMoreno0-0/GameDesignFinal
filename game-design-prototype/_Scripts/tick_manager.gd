extends Node2D

var timer:Timer
var active_timers:Dictionary = {}

func _ready() -> void:
	timer = Timer.new()
	timer.wait_time = 300.0
	timer.one_shot = false
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer) 

func start_timer(duration: float = 300.0) -> void:
	timer.start(duration)

func _on_timer_timeout() -> void:
	if MoonPhaseHandler.moon_index == 7:
		MoonPhaseHandler.moon_index = 0
	else:
		MoonPhaseHandler.moon_index += 1
		
func _start_animal_timer(animal:Animal) -> void:
	if active_timers.has(animal):
		return
		
	var timer:Timer
	timer = Timer.new()
	timer.wait_time = animal.freshness
	timer.one_shot = true
	timer.timeout.connect(_on_meat_spoil.bind(animal))
	add_child(timer) 
	active_timers[animal] = timer
	timer.start()

func _get_time_left(item:Item) -> float:
	if active_timers.has(item):
		return active_timers[item].time_left
	return 0.0
	
func _on_meat_spoil(meat:Meat) -> void:
	if active_timers.has(meat):
		var timer:Timer = active_timers[meat]
		active_timers.erase(meat)
		timer.queue_free()
		
	
