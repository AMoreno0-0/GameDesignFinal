extends Node3D
const player_scene:PackedScene = preload("res://_Scenes/Player.tscn")
var player_instance

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_instance = player_scene.instantiate()
	player_instance.scale = Vector3(2.5, 2.5, 2.5)
	add_child(player_instance)
	player_instance.global_position = Vector3(-10, 1, 3)
	Player.player = player_instance	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
