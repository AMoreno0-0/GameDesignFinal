extends Node3D
## Fixed-camera storefront; UI nodes retain the original shop layout.
@export_enum("General Store", "Butcher") var shop_kind: int = 0
var previous_hud_visibility := true
var leaving := false

func _enter_tree() -> void:
	# Set before child shop scripts populate their original inventory buttons.
	LocationHandler.location = "generalstore" if shop_kind == 0 else "butcher"

func _ready() -> void:
	previous_hud_visibility = Ui.visible
	Ui.visible = true
	var pose: AnimationPlayer = $Shopkeeper/AnimationPlayer
	pose.play("Idle_A")
	pose.seek(0.25, true)
	pose.pause()
	#UiManager.show_ui(false)

func _exit_tree() -> void:
	if is_instance_valid(Ui):
		Ui.visible = previous_hud_visibility

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and not leaving:
		leaving = true
		LocationHandler.change_location("town", "res://_Scenes/Town.tscn")
		get_viewport().set_input_as_handled()

func _on_leave_pressed() -> void:
	#UiManager.show_ui(true)
	LocationHandler.change_location("town", "res://_Scenes/Town.tscn")
