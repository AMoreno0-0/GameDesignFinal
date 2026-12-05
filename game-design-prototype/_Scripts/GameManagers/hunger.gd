extends Node

signal fullness_changed(value: float, max_value: float)
signal wolf_appetite_changed(value: float, max_value: float)
signal starving_changed(is_starving: bool)
signal wolf_unsatisfied(leftover: float)   # full moon ended without enough food

const MAX_FULLNESS := 100.0
const MAX_APPETITE := 100.0

@export var drain_per_second := 0.4      # fullness lost per second at the base rate
@export var starving_threshold := 20.0
@export var appetite_from_hunger := 0.5  # how fast going hungry feeds the wolf's appetite
@export var satiation_scale := 25.0      # Meat.satiation 1.0 -> 25 fullness

# How strongly each phase speeds up hunger (moon_phase_handler uses these names)
const PHASE_DRAIN := {
	"new": 0.8, "waxing crescent": 0.9, "first quarter": 1.0, "waxing gibbous": 1.2,
	"full": 1.5, "waning gibbous": 1.2, "last quarter": 1.0, "waning crescent": 0.9,
}

var fullness := MAX_FULLNESS
var wolf_appetite := 0.0
var starving := false
var _phase := "new"

func _ready() -> void:
	TickManager.phase_updated.connect(_on_phase_updated)
	_phase = MoonPhaseHandler.phase[MoonPhaseHandler.moon_index]

func _process(delta: float) -> void:
	if PauseHandler.paused:
		return
	set_fullness(fullness - drain_per_second * PHASE_DRAIN.get(_phase, 1.0) * delta)
	# The design hook: the longer you go hungry, the hungrier the wolf gets
	if starving:
		set_wolf_appetite(wolf_appetite + appetite_from_hunger * delta)

func eat(meat_satiation: float) -> void:
	set_fullness(fullness + meat_satiation * satiation_scale)

func feed_wolf(meat_satiation: float) -> void:
	set_wolf_appetite(wolf_appetite - meat_satiation * satiation_scale)

func set_fullness(v: float) -> void:
	fullness = clampf(v, 0.0, MAX_FULLNESS)
	fullness_changed.emit(fullness, MAX_FULLNESS)
	var now_starving := fullness <= starving_threshold
	if now_starving != starving:
		starving = now_starving
		starving_changed.emit(starving)

func set_wolf_appetite(v: float) -> void:
	wolf_appetite = clampf(v, 0.0, MAX_APPETITE)
	wolf_appetite_changed.emit(wolf_appetite, MAX_APPETITE)

func _on_phase_updated(index: int) -> void:
	var previous := _phase
	_phase = MoonPhaseHandler.phase[index]
	if _phase == "full":
		# Baseline appetite every full moon, plus whatever built up
		set_wolf_appetite(wolf_appetite + 30.0)
	elif previous == "full" and wolf_appetite > 0.0:
		wolf_unsatisfied.emit(wolf_appetite)   # e.g. the wolf raided the town
		set_wolf_appetite(0.0)
