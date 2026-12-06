extends Node2D

#signal move_marker
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ColorRect/WaningGibbous.position = $ColorRect/WanGMarker.position
	$ColorRect/ThirdQuarter.position = $ColorRect/ThirdQMarker.position
	$ColorRect/WaningCrescent.position = $ColorRect/WanCMarker.position
	$ColorRect/New.position = $ColorRect/NewMarker.position
	$ColorRect/WaxingCrescent.position = $ColorRect/WaxCMarker.position
	$ColorRect/FirstQuarter.position = $ColorRect/FirstQMarker.position
	$ColorRect/WaxingGibbous.position = $ColorRect/WaxGMarker.position
	$ColorRect/Full.position = $ColorRect/FullMarker.position
	set_physics_process(false)

func move_marker(phase:String) -> void:
	var move_x:float = 55.0 if phase != "waning gibbous" else -385.0
	var target:Vector2 = Vector2($ReferenceRect.position.x + move_x, $ReferenceRect.position.y)
	
	var tween := create_tween()
	tween.tween_property($ReferenceRect, "position", target, 0.3)
