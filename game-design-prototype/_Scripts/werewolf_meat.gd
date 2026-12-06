extends Area3D
# A piece of meat the player set aside. The werewolf goes for these first.

var spot_id := ""        # which TreeTarget it belongs to (set by tree_target.gd)
var satiation := 1.0     # how much it fills the wolf
var _eaten := false

func _ready() -> void:
	add_to_group("wolf_meat")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _eaten or not body.is_in_group("werewolf"):
		return
	_eaten = true
	HungerManager.feed_wolf(satiation)
	Werewolf.take(spot_id, satiation)
	queue_free()

#func _ready() -> void:
	#if not body_entered.is_connected(_on_body_entered):
		#body_entered.connect(_on_body_entered)

#func _on_body_entered(body: Node3D) -> void:
	#if body.is_in_group("werewolf"):
		#WerewolfHunger.eat_food(1)
		#queue_free()
