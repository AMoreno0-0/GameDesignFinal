extends Node3D
## Keeps visual animation independent of the player's movement and camera.

@onready var body: CharacterBody3D = get_parent() as CharacterBody3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("Idle_A")

func _process(_delta: float) -> void:
	var movement := body.get_real_velocity().x
	var moving := absf(movement) > 0.05
	if moving:
		rotation.y = PI / 2.0 if movement > 0.0 else -PI / 2.0
	var next_animation := "Running_A" if moving else "Idle_A"
	if animation_player.current_animation != next_animation:
		animation_player.play(next_animation, 0.15)
