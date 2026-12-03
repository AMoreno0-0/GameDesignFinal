extends Node2D
const player_scene:PackedScene = preload("res://_Scenes/Player.tscn")
var player_instance

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_instance = player_scene.instantiate()
	player_instance.scale = Vector2(2.5, 2.5)
	var camera:Camera2D
	camera = Camera2D.new()
	player_instance.add_child(camera)
	add_child(player_instance)
	player_instance.global_position = Vector2(50, 470)
	Player.player = player_instance	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
