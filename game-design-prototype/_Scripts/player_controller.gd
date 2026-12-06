extends CharacterBody3D

@export var speed = 300.0
@export var acceleration = 100
@export var deceleration = 450
@export var player:CharacterBody3D = null

func _ready() -> void:
	pass
		
func _physics_process(delta: float) -> void:
	var current_speed: float = speed * (0.6 if HungerManager.starving else 1.0)
	var input_x := Input.get_axis("move_left", "move_right")
	if input_x != 0.0:
		velocity.x = move_toward(velocity.x, input_x * current_speed, delta * acceleration)
	else:
		velocity = velocity.move_toward(Vector3.ZERO, deceleration * delta)
	move_and_slide()
		
