extends Area3D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("werewolf"):
		WerewolfHunger.eat_food(1)
		queue_free()
