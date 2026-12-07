extends Node3D

const sprite_texture = preload("res://icon.svg")
var spawns = {}
var animals_hunted:int = 0
@onready var layers = $Layers
var layer:int
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().physics_frame

	var pos:float
	if is_instance_valid(Player.player):
		if Player.player.get_parent():
			Player.player.get_parent().remove_child(Player.player)
		add_child(Player.player)
		spawns[Player.player.global_position] = 0
		pos = Player.player.global_position.z - 2
	if is_instance_valid(Werewolf.werewolf):
		pos = Werewolf.werewolf.global_position.z - 2
	spawn_animals(pos)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	layer = layers.layer
	
func spawn_animals(z:int) -> void:
	spawns.clear()
	for i in range(randi_range(layer+2, layer+4)):
		print("spawn")
		var rng = RandomNumberGenerator.new()
		var animal_sizes = [1, 2]
		var weights = PackedFloat32Array([2, 1])
		var size = animal_sizes[rng.rand_weighted(weights)]
		var loc:Vector3 = _find_valid_spawn(size, z)
		if loc == Vector3.ZERO:
			break
		
		var animal:Area3D
		animal = Area3D.new()
		animal.input_ray_pickable = true
		
		var sprite:Sprite3D
		sprite = Sprite3D.new()
		sprite.texture = sprite_texture
		sprite.scale = Vector3(size, size, 1)
		
		animal.position = loc
		animal.add_child(sprite)
		
		var animal_collider:CollisionShape3D
		animal_collider = CollisionShape3D.new()
		
		var shape = BoxShape3D.new()
		shape.size = Vector3(4, 4, 4)
		animal_collider.shape = shape
		animal.add_child(animal_collider)
		
		animal.body_entered.connect(_on_animal_body_entered.bind(animal))
		animal.body_exited.connect(_on_animal_body_exited.bind(animal))
		animal.input_event.connect(_on_animal_input_event.bind(animal, sprite, size))
		
		animal.visible = false
		animal.add_to_group("animal")
		add_child(animal) 

func _on_animal_body_entered(body: Node3D, touched_animal: Area3D) -> void:
	if body == Player.player:
		touched_animal.visible = true
		
func _on_animal_body_exited(body:Node3D, touched_animal:Area3D) -> void:
	if body == Player.player:
		touched_animal.visible = false

func _find_valid_spawn(size:int, z:int) -> Vector3:
	var attempts:int = 25
	
	for i in range(attempts):
		var loc = Vector3(randf_range(-11, 14), 1, z)
		
		var valid:bool = true
		for spawn in spawns:
			if loc.distance_to(spawn) < 4.0:
				valid = false
				break

		if valid:
			spawns[loc] = size
			return loc
			
	return Vector3.ZERO
	
func _on_animal_input_event(_camera:Node, event:InputEvent, _event_position:Vector3, _normal:Vector3, _shape_idx:int, clicked_animal:Area3D, clicked_spite:Sprite3D, size:int) -> void:
	if not clicked_animal.visible:
		return
		
	if Input.is_action_just_pressed("left_click"):
		if randf() >= 0.25:
			print("hit!")
			PlayerInventory._add_item(Meat.new("raw", size, true))
		else:
			print("miss!")
		clicked_animal.queue_free()
			
