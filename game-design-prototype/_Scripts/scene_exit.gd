extends Area3D

@export var destination_name: String = ""
@export_file("*.tscn") var destination_scene: String = ""
var can_trigger:bool = false
var mouse_hover:bool = false
var _wolf_used := false   # so one visit by the wolf only triggers once

func _ready() -> void:
	add_to_group("scene_exit")   # lets the werewolf find exits that lead to its meat
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	$Enter.visible = false
	await get_tree().physics_frame
	await get_tree().physics_frame
	can_trigger = true

func _physics_process(delta:float) -> void:
	if ((Input.is_action_pressed("interact") and $Enter.visible) or 
			(Input.is_action_just_pressed("left_click") and mouse_hover)):
		LocationHandler.change_location(destination_name, destination_scene)
	_check_werewolf()

func _on_body_entered(body: Node3D) -> void:
	if not can_trigger:
		return
	if body.is_in_group("player") or (body.is_in_group("werewolf") and is_in_group("werewolf_food")):
		if LocationHandler.location == "forest" or destination_name == "forest":
			LocationHandler.change_location(destination_name, destination_scene)
		else:
			$Enter.visible = true

# What happens when the werewolf stands in this exit:
#  - The exit leads to a scene with set-aside meat: the wolf goes through.
#  - The exit is in the "village" group, no set-aside meat is left anywhere,
#    and the wolf is below the raid threshold: in town (the houses) that's a
#    raid; anywhere else the wolf goes through, toward the village.
# Checked every frame (not only on "entered") in case the wolf was already
# standing here when it got hungry.
func _check_werewolf() -> void:
	if not can_trigger:
		return
	var wolf_here := false
	for body in get_overlapping_bodies():
		if body.is_in_group("werewolf"):
			wolf_here = true
			if name == "GSEntrance":
				PauseHandler.set_paused(true)
				GameOver.get_node("Game Over").visible = true
	if not wolf_here:
		_wolf_used = false
		return
	if _wolf_used:
		return

	var leads_to_meat := destination_name.to_lower() in Werewolf.scenes_with_meat()
	var raiding := is_in_group("village") and HungerManager.wolf_wants_village() \
			and not Werewolf.has_meat_anywhere()
	if leads_to_meat:
		_wolf_used = true
		LocationHandler.change_location(destination_name, destination_scene)
	elif raiding:
		if LocationHandler.location == "town":
			HungerManager.raid_village()   # refills the wolf, so it can't repeat right away
		else:
			_wolf_used = true
			LocationHandler.change_location(destination_name, destination_scene)



func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		$Enter.visible = false
		
func _on_mouse_entered() -> void:
	mouse_hover = true
	
func _on_mouse_exited() -> void:
	mouse_hover = false
	
