extends Area3D

@export var destination_name: String = ""
@export_file("*.tscn") var destination_scene: String = ""
var can_trigger:bool = false
var mouse_hover:bool = false

func _ready() -> void:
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
		
func _on_body_entered(body: Node3D) -> void:
	if not can_trigger:
		return
	if body.is_in_group("player") or (body.is_in_group("werewolf") and is_in_group("werewolf_food")):
		if LocationHandler.location == "forest" or destination_name == "forest":
			LocationHandler.change_location(destination_name, destination_scene)
		else:
			$Enter.visible = true

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		$Enter.visible = false
		
func _on_mouse_entered() -> void:
	mouse_hover = true
	
func _on_mouse_exited() -> void:
	mouse_hover = false
	
