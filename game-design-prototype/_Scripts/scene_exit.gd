extends Area2D

@export var destination_name: String = ""
@export_file("*.tscn") var destination_scene: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	$Enter.visible = false

func _physics_process(delta:float) -> void:
	if Input.is_action_pressed("interact") and $Enter.visible:
		LocationHandler.change_location(destination_name, destination_scene)
		
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if LocationHandler.location == "forest":
			LocationHandler.change_location(destination_name, destination_scene)
		else:
			$Enter.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		$Enter.visible = false
