extends CharacterBody3D

@export var speed = 300.0
@export var acceleration = 100
@export var deceleration = 450
@export var player:CharacterBody2D = null

func _ready() -> void:
	pass
		
func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir != Vector2.ZERO:
		if Input.is_action_pressed("move_right"):
			velocity.x = move_toward(velocity.x, speed, delta*acceleration)
		if Input.is_action_pressed("move_left"):
			velocity.x = move_toward(velocity.x, -speed, delta*acceleration)
	else:
		velocity = velocity.move_toward(Vector3.ZERO, deceleration * delta)
	move_and_slide()
		
