extends Node2D

const sprite_texture = preload("res://icon.svg")
var player_instance
var spawns = {}
var animals_hunted:int = 0
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().physics_frame
	player_instance = Player.player
	
	if player_instance.get_parent():
		player_instance.get_parent().remove_child(player_instance)
	
	add_child(player_instance)

	if LocationHandler.start == "homestead":
		player_instance.global_position = Vector2(96, 470)
	else:
		player_instance.global_position = Vector2(1000, 470)
	spawns[player_instance.global_position] = 0
	spawn_animals()

func spawn_animals() -> void:
	spawns.clear()
	for i in range(randi_range(2, 5)):
		var rng = RandomNumberGenerator.new()
		var animal_sizes = [60, 120]
		var weights = PackedFloat32Array([2, 1])
		var size = animal_sizes[rng.rand_weighted(weights)]
		var loc:Vector2 = _find_valid_spawn(size)
		if loc == Vector2.ZERO:
			break
		
		var animal:Area2D
		animal = Area2D.new()
		animal.input_pickable = true
		
		var sprite:Sprite2D
		sprite = Sprite2D.new()
		sprite.texture = sprite_texture
		var texture_size = sprite_texture.get_size()
		sprite.scale = Vector2(size/texture_size.x, size/texture_size.y)
		
		animal.position = loc
		animal.add_child(sprite)
		
		var animal_collider:CollisionShape2D
		animal_collider = CollisionShape2D.new()
		
		var shape = CircleShape2D.new()
		shape.radius = size*4
		animal_collider.shape = shape
		animal.add_child(animal_collider)
		
		animal.body_entered.connect(_on_animal_body_entered.bind(animal))
		animal.body_exited.connect(_on_animal_body_exited.bind(animal))
		animal.input_event.connect(_on_animal_input_event.bind(animal, sprite, size))
		
		animal.visible = false
		animal.add_to_group("animal")
		add_child(animal) 

func _on_animal_body_entered(body: Node2D, touched_animal: Area2D) -> void:
	if body == player_instance:
		touched_animal.visible = true
		
func _on_animal_body_exited(body:Node2D, touched_animal:Area2D) -> void:
	if body == player_instance:
		touched_animal.visible = false

func _find_valid_spawn(size:int) -> Vector2:
	var attempts:int = 25
	
	for i in range(attempts):
		var loc = Vector2(randf_range(96, 1000), 470)
		
		if not spawns.has(loc):
			spawns[loc] = size
			return loc
			
	return Vector2.ZERO
	
func _on_animal_input_event(_viewport: Node, event: InputEvent, _shape_idx: int, clicked_animal: Area2D, clicked_sprite: Sprite2D, size:int) -> void:
	if not clicked_animal.visible:
		return
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if clicked_sprite.is_pixel_opaque(clicked_sprite.get_local_mouse_position()):
			if randf() >= 0.25:
				print("hit!")
				PlayerInventory._add_item(Meat.new("raw", size, true))
			else:
				print("miss!")
			clicked_animal.queue_free()
			
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
