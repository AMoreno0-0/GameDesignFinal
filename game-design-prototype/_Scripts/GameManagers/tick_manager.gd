extends Node

@export var test_mode := true

var phases_away_from_town: int = 0
var town_visited: int = 0
var clock: Timer
var time_of_day: String
var test_time: int = 40      
var real_time: int = 300     
var time_gates: Array
var gate_index: int = 0
var days: int = 1

var running := false        
var minutes_today := 0.0     

signal time_change(time: int)
signal phase_updated(phase: int)
signal werewolf_night_changed(active: bool)   # dusk on a full moon (true) / the next dawn (false)
signal ticked(game_minutes: float)            

# True from dusk on a full-moon day until the next dawn.
# midnight, so it's tracked here instead of worked out from the hour.
var is_werewolf_night := false

func _ready() -> void:
	time_gates = [40, 30, 20, 10] if test_mode else [300, 225, 150, 75]
	clock = Timer.new()
	add_child(clock)
	clock.timeout.connect(_on_timeout)
	time_change.connect(_on_time_change)
	time_change.connect(Ui.get_node("MoonUI").time_changed)

# Called by the main menu's Start button.
func start() -> void:
	running = true
	clock.start(day_length())

func day_length() -> float:
	return test_time if test_mode else real_time

func _process(delta: float) -> void:
	if PauseHandler.paused:
		clock.paused = true
	else:
		clock.paused = false
		if not clock.is_stopped():
			# NEW: turn real seconds into game minutes and tell everyone
			var game_minutes = delta / day_length() * 1440.0
			minutes_today += game_minutes
			ticked.emit(game_minutes)

			if gate_index < time_gates.size():
				if clock.time_left <= time_gates[gate_index]:
					var current_gate: int = time_gates[gate_index]
					gate_index += 1
					time_change.emit(current_gate)

func _on_time_change(time: int) -> void:
	if time == time_gates[0]:
		time_of_day = "Dawn"
	elif time == time_gates[1]:
		time_of_day = "Morning"
	elif time == time_gates[2]:
		time_of_day = "Dusk"
	elif time == time_gates[3]:
		time_of_day = "Night"

	if is_werewolf_night:
		is_werewolf_night = false
		werewolf_night_changed.emit(false)
	if (MoonPhaseHandler.phase[MoonPhaseHandler.moon_index] == "full" and
		(time == time_gates[2] or time == time_gates[3])):
		is_werewolf_night = true
		werewolf_night_changed.emit(true)

# A day ended (or the player slept).
func _on_timeout() -> void:
	# NEW: count whatever was left of the day, so sleeping still ages meat
	var minutes_left = 1440.0 - minutes_today
	if minutes_left > 0.0:
		ticked.emit(minutes_left)
	minutes_today = 0.0
	clock.start(day_length())   # NEW: always start a FULL new day

	MoonPhaseHandler.moon_index = (MoonPhaseHandler.moon_index + 1) % 8
	gate_index = 0
	days += 1
	phase_updated.emit(MoonPhaseHandler.moon_index)

func daylight() -> float:
	if time_of_day == "Dawn":
		return 0.25
	elif time_of_day == "Morning":
		return 0.75
	elif time_of_day == "Dusk":
		return 0.4
	elif time_of_day == "Night":
		return 0.0
	return 1.0

func night_hours() -> float:
	return time_gates[2] / day_length() * 24.0

# NEW: game hours passed so far today (0 to 24). Used by the moon calendar.
func hours_into_day() -> float:
	return minutes_today / 60.0
	
#var phases_away_from_town:int
#var town_visited:int
#signal phase_updated(phase: int)
#
#func _ready() -> void:
	#timer = Timer.new()
	#timer.wait_time = 300.0
	#timer.one_shot = false
	#timer.timeout.connect(_on_timer_timeout)
	#add_child(timer) 
	#phases_away_from_town = 0
	#town_visited = 0
#
#func start_timer(duration: float = 300.0) -> void:
	#timer.start(duration)
#
#func _on_timer_timeout() -> void:
	#if MoonPhaseHandler.moon_index == 7:
		#MoonPhaseHandler.moon_index = 0
	#else:
		#MoonPhaseHandler.moon_index += 1
	#
	#Ui.get_node("MoonUI").change_moon_ui(MoonPhaseHandler.moon_index)
	#
	#phase_updated.emit(MoonPhaseHandler.moon_index)
	#if town_visited == 0:
		#phases_away_from_town += 1
	#if phases_away_from_town % 3 == 0: 
		#TownValues.update_trust(-1)
#
#
#extends Node2D
#
#var timer:Timer
#var active_timers:Dictionary = {}
#var meat_location:String
#signal phase_updated(phase: int)
#
#func _ready() -> void:
	#timer = Timer.new()
	#timer.wait_time = 300.0
	#timer.one_shot = false
	#timer.timeout.connect(_on_timer_timeout)
	#add_child(timer) 
#
#func start_timer(duration: float = 300.0) -> void:
	#timer.start(duration)
#
#func _on_timer_timeout() -> void:
	#if MoonPhaseHandler.moon_index == 7:
		#MoonPhaseHandler.moon_index = 0
	#else:
		#MoonPhaseHandler.moon_index += 1
	#phase_updated.emit(MoonPhaseHandler.moon_index)
		#
#func _start_meat_timer(meat:Meat, location:String) -> void:
	#if active_timers.has(meat):
		#return
