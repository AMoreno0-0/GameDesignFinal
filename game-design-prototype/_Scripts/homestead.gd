extends Node

var stove_hover:bool = false
var bed_hover:bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Stove/CookUI.visible = false
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("left_click"):
		if stove_hover:
			$Stove/CookUI.visible = true
		elif bed_hover:
			pass

func _on_stove_mouse_entered() -> void:
	stove_hover = true
	
func _on_stove_mouse_exited() -> void:
	stove_hover = false

func _on_bed_mouse_entered() -> void:
	bed_hover = true

func _on_bed_mouse_exited() -> void:
	bed_hover = false
