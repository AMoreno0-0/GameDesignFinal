extends Node

signal fullness_changed(value: float, max_value: float)
signal starving_changed(is_starving: bool)
signal wolf_fullness_changed(value: float, max_value: float)
signal wolf_night_changed(is_wolf_night: bool)   # werewolf night started (dusk) / ended (dawn)
signal village_raided(total_raids: int)

const MAX_FULLNESS := 100.0
const MAX_WOLF_FULLNESS := 100.0

@export var drain_per_game_hour := 2.0   # player fullness lost per game hour at the base rate
@export var starving_threshold := 20.0
@export var satiation_scale := 25.0      # Meat.satiation 1.0 -> 25 player fullness

@export var raid_threshold := 10.0       # wolf heads for the village below this (percent)
@export var wolf_satiation_scale := 30.0 # Meat.satiation 1.0 -> 30 wolf fullness

# How strongly each phase speeds up hunger (moon_phase_handler uses these names)
const PHASE_DRAIN := {
	"new": 0.8, "waxing crescent": 0.9, "first quarter": 1.0, "waxing gibbous": 1.2,
	"full": 1.5, "waning gibbous": 1.2, "last quarter": 1.0, "waning crescent": 0.9,
}

var fullness := MAX_FULLNESS
var starving := false
var wolf_fullness := MAX_WOLF_FULLNESS
var is_wolf_night := false
var village_raids := 0
var _phase := "new"

func _ready() -> void:
	TickManager.ticked.connect(_on_ticked) 
	TickManager.phase_updated.connect(_on_phase_updated)
	TickManager.werewolf_night_changed.connect(_on_werewolf_night_changed)
	_phase = MoonPhaseHandler.phase[MoonPhaseHandler.moon_index]
	is_wolf_night = TickManager.is_werewolf_night

# Hunger runs on game time from the clock, so it stops when the game is paused
# and speeds up with the clock's test mode.
func _on_ticked(game_minutes: float) -> void:
	var hours := game_minutes / 60.0
	if is_wolf_night:
		# The wolf's bar empties over exactly one night (dusk to dawn) if it never eats
		set_wolf_fullness(wolf_fullness - MAX_WOLF_FULLNESS / maxf(TickManager.night_hours(), 1.0) * hours)
	else:
		set_fullness(fullness - drain_per_game_hour * PHASE_DRAIN.get(_phase, 1.0) * hours)

# ---- player ----

func eat(meat_satiation: float, meat: Meat) -> void:
	set_fullness(fullness + meat_satiation * satiation_scale)

	for phase in TickManager.meat_tracker:
		if TickManager.meat_tracker[phase].has(meat.name):
			TickManager.meat_tracker[phase][meat.name][1] -= 1
			if TickManager.meat_tracker[phase][meat.name][1] <= 0:
				TickManager.meat_tracker[phase].erase(meat.name)
			break

func set_fullness(v: float) -> void:
	fullness = clampf(v, 0.0, MAX_FULLNESS)
	fullness_changed.emit(fullness, MAX_FULLNESS)
	var now_starving := fullness <= starving_threshold
	if now_starving != starving:
		starving = now_starving
		starving_changed.emit(starving)

# ---- werewolf ----

func feed_wolf(meat_satiation: float) -> void:
	set_wolf_fullness(wolf_fullness + meat_satiation * wolf_satiation_scale)

func wolf_wants_village() -> bool:
	return is_wolf_night and wolf_fullness < raid_threshold

func raid_village() -> void:
	village_raids += 1
	print("The werewolf raided the village! (raid #%d)" % village_raids)
	village_raided.emit(village_raids)
	set_wolf_fullness(MAX_WOLF_FULLNESS)

func set_wolf_fullness(v: float) -> void:
	wolf_fullness = clampf(v, 0.0, MAX_WOLF_FULLNESS)
	wolf_fullness_changed.emit(wolf_fullness, MAX_WOLF_FULLNESS)

func _on_phase_updated(index: int) -> void:
	_phase = MoonPhaseHandler.phase[index]   # only used for how fast the player gets hungry

# Dusk on a full-moon day (true) / the next dawn (false)
func _on_werewolf_night_changed(active: bool) -> void:
	is_wolf_night = active
	if is_wolf_night:
		# The wolf wakes up as hungry as the player was going into the night
		set_wolf_fullness(fullness)
	wolf_night_changed.emit(is_wolf_night)
