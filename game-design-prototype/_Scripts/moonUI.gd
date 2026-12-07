extends Node2D
# Top-of-screen time UI: moon phase, clock and full-moon countdown.
# Updates when the game clock announces a change, not every frame.
# Hidden on the main menu (until TickManager.start() is called).
#
# The Clock and Countdown labels are made here if UI.tscn doesn't have them.
# To lay them out in the editor instead, add two Labels named "Clock" and
# "Countdown" under Node2D/Moon in UI.tscn and this script will use those.

var moon_sprites:Dictionary
var phase_coords:Dictionary
var mouse_pos:Vector2
var phase_name:String
var phase_index:int
var moon_moving:bool

###

var clock_label: Label
var countdown_label: Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	moon_sprites = {
		"waning gibbous": [preload("res://Assets/Moon/no_background/waning_gibbous.png"), 700],
		"third quarter": [preload("res://Assets/Moon/no_background/third_quarter.png"), 755],
		"waning crescent": [preload("res://Assets/Moon/no_background/waning_crescent.png"), 810],
		"new": [preload("res://Assets/Moon/no_background/new.png"), 865],
		"waxing crescent": [preload("res://Assets/Moon/no_background/waxing_crescent.png"), 920],
		"first quarter": [preload("res://Assets/Moon/no_background/first_quarter.png"), 975],
		"waxing gibbous": [preload("res://Assets/Moon/no_background/waxing_gibbous.png"), 1030],
		"full": [preload("res://Assets/Moon/no_background/full.png"), 1085]
	}

	$Calendar/WaningGibbous.position = $Calendar/WanGMarker.position
	$Calendar/ThirdQuarter.position = $Calendar/ThirdQMarker.position
	$Calendar/WaningCrescent.position = $Calendar/WanCMarker.position
	$Calendar/New.position = $Calendar/NewMarker.position
	$Calendar/WaxingCrescent.position = $Calendar/WaxCMarker.position
	$Calendar/FirstQuarter.position = $Calendar/FirstQMarker.position
	$Calendar/WaxingGibbous.position = $Calendar/WaxGMarker.position
	$Calendar/Full.position = $Calendar/FullMarker.position
	$Calendar.visible = false
	$SpoilTracker.visible = false
	$ReferenceRect.visible = false
	
	TickManager.phase_updated.connect(change_moon_ui)
  
func time_changed(time:int) -> void:
	$Time.text = TickManager.time_of_day
	$Day.text = "Day " + str(TickManager.days)
	
func change_moon_ui(phase_index:int) -> void:
	moon_moving = true
	phase_name = MoonPhaseHandler.phase[phase_index]
	print(phase_index)
	print(phase_name)
	$Moon.texture = moon_sprites[phase_name][0]
	var move_x:float = 55.0 if phase_name != "waning gibbous" else -385.0
	var target:Vector2 = Vector2($ReferenceRect.position.x + move_x, $ReferenceRect.position.y)
	
	var tween := create_tween()
	tween.tween_property($ReferenceRect, "position", target, 0.3)
	await tween.finished
	moon_moving = false

func _on_moon_clicked(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		if $Calendar.visible == false:
			$Calendar.visible = true
			$ReferenceRect.visible = true
		else:
			$Calendar.visible = false
			$ReferenceRect.visible = false
			$SpoilTracker.visible = false
			
func _process(delta: float) -> void:
	mouse_pos = get_viewport().get_mouse_position()

func _on_phase_clicked(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		print("clicked")
		match mouse_pos.x:
			var x when x >= moon_sprites["new"][1] and x < moon_sprites["waxing crescent"][1]:
				_view_meat("new")
			var x when x >= moon_sprites["waxing crescent"][1] and x < moon_sprites["first quarter"][1]:
				_view_meat("waxing crescent")
			var x when x >= moon_sprites["first quarter"][1] and x < moon_sprites["waxing gibbous"][1]:
				_view_meat("first quarter")
			var x when x >= moon_sprites["waxing gibbous"][1] and x < moon_sprites["full"][1]:
				_view_meat("waxing gibbous")
			var x when x >= moon_sprites["full"][1] and x < moon_sprites["full"][1] + 55:
				_view_meat("full")
			var x when x >= moon_sprites["waning gibbous"][1] and x < moon_sprites["third quarter"][1]:
				_view_meat("waning gibbous")
			var x when x >= moon_sprites["third quarter"][1] and x < moon_sprites["waning crescent"][1]:
				_view_meat("third quarter")
			var x when x >= moon_sprites["waning crescent"][1] and x < moon_sprites["waning crescent"][1] + 55:
				_view_meat("waning crescent")

func _view_meat(phase:String) -> void:
	$SpoilTracker.visible = true
	var meat_types:Array = ["raw", "smoked", "brined", "salted", "cooked"]
	var i:int = 0
	
	for child in $SpoilTracker.get_children():
		if child is RichTextLabel:
			var count: int
			count = PlayerInventory.count_spoiling_on(meat_types[i], phase) + StorehouseInventory.count_spoiling_on(meat_types[i], phase)
			#var count: int = 0
			#if TickManager.meat_tracker.has(phase) and TickManager.meat_tracker[phase].has(meat_types[i]):
			#	count = TickManager.meat_tracker[phase][meat_types[i]][1]
			
			#child.text = str(count)
			#i += 1


  
