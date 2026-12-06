extends Node
# The game clock. Everything that depends on time listens to these signals
# instead of running its own timer.

# The whole clock is one number: `minutes`, game minutes since the game started.
# Day, hour and minute are all worked out from it. The moon moves to its next
# phase at dawn.

# Pausing: the clock stops by itself when the game is paused (see PauseHandler),
# because this node doesn't process while the scene tree is paused.

signal ticked(game_minutes: float)                      
signal time_changed(day: int, hour: int, minute: int)   # every 10 game minutes (for the on-screen clock)
signal hour_passed(hour: int)
signal dawn(day: int)
signal dusk(day: int)
signal phase_updated(phase: int)                       
signal werewolf_night_changed(active: bool)             # dusk on a full moon (true) / the next dawn (false)

const MINUTES_PER_HOUR := 60
const MINUTES_PER_DAY := 24 * 60
const DAWN_HOUR := 6
const DUSK_HOUR := 20
const START_HOUR := 8

# Test mode: one switch speeds up the whole game (moon, hunger, the wolf's night).
@export var test_mode := true
@export var seconds_per_hour_full := 30.0   # 30 real seconds per game hour = 12-minute days
@export var seconds_per_hour_test := 2.0    # 2 real seconds per game hour = 48-second days

var running := false
# True from dusk on a full-moon day until the next dawn. The night crosses
# midnight, so it's tracked here instead of worked out from the hour.
var is_werewolf_night := false
var minutes := START_HOUR * 60.0
var _hours_done := START_HOUR               # whole hours already announced
var _ten_minutes_done := START_HOUR * 6     # 10-minute steps already announced

# Meat spoil timers (still real-time Timers for now; they pause with the game)
var active_timers:Dictionary = {}
var meat_location:String

# Called by the main menu's Start button.
func start() -> void:
	running = true
	time_changed.emit(day(), hour(), minute())

func _process(delta: float) -> void:
	if not running:
		return
	var seconds_per_hour := seconds_per_hour_test if test_mode else seconds_per_hour_full
	_advance(delta * MINUTES_PER_HOUR / seconds_per_hour)

# Moves the clock forward in pieces that stop exactly at each hour boundary.
# A big frame jump (lag spike, breakpoint, window drag) is played through hour
# by hour, so no dawn or dusk is ever skipped and everything listening sees the
# events in the right order with the right amount of time between them.
func _advance(game_minutes: float) -> void:
	var remaining := game_minutes
	while remaining > 0.0:
		var next_hour_at := float((_hours_done + 1) * MINUTES_PER_HOUR)
		var step := minf(remaining, next_hour_at - minutes)
		remaining -= step
		minutes += step
		if step > 0.0:
			ticked.emit(step)
		if minutes >= next_hour_at:
			minutes = next_hour_at   # land exactly on the hour (no float drift)
			_hours_done += 1
			_on_new_hour(_hours_done % 24)
		_announce_time()

func _on_new_hour(new_hour: int) -> void:
	hour_passed.emit(new_hour)
	if new_hour == DAWN_HOUR:
		# End the werewolf night first, then move the moon on. The full moon's
		# night belongs to the full-moon day, even though it ends the next morning.
		if is_werewolf_night:
			is_werewolf_night = false
			werewolf_night_changed.emit(false)
		MoonPhaseHandler.moon_index = (MoonPhaseHandler.moon_index + 1) % MoonPhaseHandler.phase.size()
		phase_updated.emit(MoonPhaseHandler.moon_index)
		dawn.emit(day())
	elif new_hour == DUSK_HOUR:
		dusk.emit(day())
		if is_full_moon():
			is_werewolf_night = true
			werewolf_night_changed.emit(true)

func _announce_time() -> void:
	var steps := int(minutes / 10.0)
	if steps != _ten_minutes_done:
		_ten_minutes_done = steps
		time_changed.emit(day(), hour(), minute())

# ---- reading the time ----

func day() -> int:
	return int(minutes / MINUTES_PER_DAY)

func hour() -> int:
	return int(minutes / MINUTES_PER_HOUR) % 24

func minute() -> int:
	return int(minutes) % MINUTES_PER_HOUR

func is_night() -> bool:
	return hour() >= DUSK_HOUR or hour() < DAWN_HOUR

func is_full_moon() -> bool:
	return MoonPhaseHandler.phase[MoonPhaseHandler.moon_index] == "full"

# Length of a night in game hours (dusk to dawn): 10 with the defaults.
func night_hours() -> float:
	return float(24 - DUSK_HOUR + DAWN_HOUR)

# How light it is outside: 1 = full day, 0 = full night. Fades over an hour
# around dawn (05:30-06:30) and dusk (19:30-20:30). Used for scene lighting.
func daylight() -> float:
	var h := fmod(minutes / MINUTES_PER_HOUR, 24.0)
	var up := clampf(h - (DAWN_HOUR - 0.5), 0.0, 1.0)     # rises 05:30 -> 06:30
	var down := clampf((DUSK_HOUR + 0.5) - h, 0.0, 1.0)   # falls 19:30 -> 20:30
	return minf(up, down)

# Real seconds one game day takes at the current speed.
func real_seconds_per_day() -> float:
	var seconds_per_hour := seconds_per_hour_test if test_mode else seconds_per_hour_full
	return seconds_per_hour * 24.0

# ---- meat spoil timers (unchanged; moving these onto the clock is a later step) ----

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


#var phases_away_from_town:int
#var town_visited:int
#signal phase_updated(phase: int)

#func _ready() -> void:
	#timer = Timer.new()
	#timer.wait_time = 300.0
	#timer.one_shot = false
	#timer.timeout.connect(_on_timer_timeout)
	#add_child(timer) 
	#phases_away_from_town = 0
	#town_visited = 0

#func start_timer(duration: float = 300.0) -> void:
	#timer.start(duration)

#func _on_timer_timeout() -> void:
	#if MoonPhaseHandler.moon_index == 7:
		#MoonPhaseHandler.moon_index = 0
	#else:
		#MoonPhaseHandler.moon_index += 1
	
	#Ui.get_node("MoonUI").change_moon_ui(MoonPhaseHandler.moon_index)
	
	#phase_updated.emit(MoonPhaseHandler.moon_index)
	#if town_visited == 0:
		#phases_away_from_town += 1
	#if phases_away_from_town % 3 == 0: 
		#TownValues.update_trust(-1)


#extends Node2D

#var timer:Timer
#var active_timers:Dictionary = {}
#var meat_location:String
#signal phase_updated(phase: int)

#func _ready() -> void:
	#timer = Timer.new()
	#timer.wait_time = 300.0
	#timer.one_shot = false
	#timer.timeout.connect(_on_timer_timeout)
	#add_child(timer) 

#func start_timer(duration: float = 300.0) -> void:
	#timer.start(duration)

#func _on_timer_timeout() -> void:
	#if MoonPhaseHandler.moon_index == 7:
		#MoonPhaseHandler.moon_index = 0
	#else:
		#MoonPhaseHandler.moon_index += 1
	#phase_updated.emit(MoonPhaseHandler.moon_index)
		
#func _start_meat_timer(meat:Meat, location:String) -> void:
	#if active_timers.has(meat):
		#return