extends CharacterBody2D

@export var speed = 300.0
@export var acceleration = 100
@export var deceleration = 450
@export var player:CharacterBody2D = null

func _ready() -> void:
	pass
		
func _physics_process(delta: float) -> void:
	if LocationHandler.location == "forest":
		_grid_movement()
	else:
		_sidescrolling(delta)

func _grid_movement() -> void:
	var step:Vector2
	step = Vector2.ZERO
	if LocationHandler.start == "homestead":
		if Input.is_action_just_pressed("move_right"):
			step.x += 32
	if LocationHandler.start == "town":
		if Input.is_action_just_pressed("move_left"):
			step.x -= 32
	if Input.is_action_just_pressed("move_up"):
		step.y -= 32
	if Input.is_action_just_pressed("move_down"):
		step.y += 32
	
	if step != Vector2.ZERO:
		move_and_collide(step)
	
func _sidescrolling(delta:float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir != Vector2.ZERO:
		if Input.is_action_pressed("move_right"):
			velocity.x = move_toward(velocity.x, speed, delta*acceleration)
		if Input.is_action_pressed("move_left"):
			velocity.x = move_toward(velocity.x, -speed, delta*acceleration)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	move_and_slide()
