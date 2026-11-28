extends Node2D

var timer:Timer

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
