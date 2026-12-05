extends CanvasLayer

@onready var fullness_bar: ProgressBar = $HungerBar
@onready var wolf_bar: ProgressBar = $WolfBar
var _tween: Tween

func _ready() -> void:
	HungerManager.fullness_changed.connect(_on_fullness_changed)
	HungerManager.wolf_fullness_changed.connect(_on_wolf_changed)
	HungerManager.wolf_night_changed.connect(_on_wolf_night_changed)
	fullness_bar.max_value = HungerManager.MAX_FULLNESS
	fullness_bar.value = HungerManager.fullness
	wolf_bar.max_value = HungerManager.MAX_WOLF_FULLNESS
	wolf_bar.value = HungerManager.wolf_fullness
	wolf_bar.visible = HungerManager.is_wolf_night

func _on_fullness_changed(value: float, max_value: float) -> void:
	fullness_bar.max_value = max_value
	# Small changes from the drain happen every frame. Only animate big jumps like eating.
	if absf(value - fullness_bar.value) > 2.0:
		if _tween: _tween.kill()
		_tween = create_tween()
		_tween.tween_property(fullness_bar, "value", value, 0.3)
	else:
		fullness_bar.value = value
	var fill := fullness_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		fill.bg_color = Color(0.8, 0.15, 0.15) if value <= HungerManager.starving_threshold else Color(0.85, 0.6, 0.2)

func _on_wolf_changed(value: float, max_value: float) -> void:
	wolf_bar.max_value = max_value
	wolf_bar.value = value
	# Flash red when the wolf is hungry enough to go for the village
	wolf_bar.modulate = Color(1.0, 0.4, 0.4) if value < HungerManager.raid_threshold else Color.WHITE

func _on_wolf_night_changed(is_wolf_night: bool) -> void:
	wolf_bar.visible = is_wolf_night
