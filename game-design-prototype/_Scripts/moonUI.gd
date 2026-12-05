extends CanvasLayer
# Top-of-screen time UI: moon phase, clock and full-moon countdown.
# Updates when the game clock announces a change, not every frame.
# Hidden on the main menu (until TickManager.start() is called).
#
# The Clock and Countdown labels are made here if UI.tscn doesn't have them.
# To lay them out in the editor instead, add two Labels named "Clock" and
# "Countdown" under Node2D/Moon in UI.tscn and this script will use those.

@onready var moon_label: RichTextLabel = $RichTextLabel
var clock_label: Label
var countdown_label: Label

func _ready() -> void:
	clock_label = _get_or_make_label("Clock", Rect2(610, 6, 380, 50), 40)
	countdown_label = _get_or_make_label("Countdown", Rect2(560, 54, 430, 36), 26)
	TickManager.time_changed.connect(_on_time_changed)
	TickManager.phase_updated.connect(_on_phase_updated)
	TickManager.werewolf_night_changed.connect(_on_werewolf_night_changed)
	_refresh()

func _on_time_changed(_day: int, _hour: int, _minute: int) -> void:
	_refresh()

func _on_phase_updated(_phase: int) -> void:
	_refresh()

func _on_werewolf_night_changed(_active: bool) -> void:
	_refresh()

func _refresh() -> void:
	visible = TickManager.running
	moon_label.text = MoonPhaseHandler.phase[MoonPhaseHandler.moon_index]
	# Days start at 1 on screen. Minutes show in 10-minute steps so they don't flicker.
	var minute := TickManager.minute()
	minute -= minute % 10
	clock_label.text = "Day %d · %02d:%02d" % [TickManager.day() + 1, TickManager.hour(), minute]
	countdown_label.text = _countdown_text()

func _countdown_text() -> String:
	if TickManager.is_werewolf_night:
		return "Werewolf night · dawn in " + _time_until(TickManager.DAWN_HOUR)
	if TickManager.is_full_moon():
		# The full-moon day, before dusk
		if TickManager.hour() >= TickManager.DUSK_HOUR - 2:
			return "The moon is rising… dusk in " + _time_until(TickManager.DUSK_HOUR)
		return "Full moon tonight"
	var days := _days_until_full_moon()
	if days == 1:
		return "Full moon tomorrow"
	return "Full moon in %d days" % days

# The moon changes at dawn, so this counts dawns until the full-moon day.
func _days_until_full_moon() -> int:
	var phases := MoonPhaseHandler.phase.size()
	var full_index := MoonPhaseHandler.phase.find("full")
	return (full_index - MoonPhaseHandler.moon_index + phases) % phases

# "3h 20m" until the given hour (today, or tomorrow if it has passed)
func _time_until(target_hour: int) -> String:
	var now := fmod(TickManager.minutes, TickManager.MINUTES_PER_DAY)
	var left := int(target_hour * 60 - now)
	if left <= 0:
		left += TickManager.MINUTES_PER_DAY
	left -= left % 10
	return "%dh %02dm" % [int(left / 60.0), left % 60]

func _get_or_make_label(label_name: String, rect: Rect2, font_size: int) -> Label:
	var existing := get_node_or_null(label_name) as Label
	if existing:
		return existing
	var label := Label.new()
	label.name = label_name
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	# Dark outline so it stays readable against the sky at night
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	add_child(label)
	return label
