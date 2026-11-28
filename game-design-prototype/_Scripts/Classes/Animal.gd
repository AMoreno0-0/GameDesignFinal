class_name Animal
extends Item

var size:int

func _init(animal_name:String = "", animal_size:int = 0) -> void:
	name = animal_name
	size = animal_size
	super(name, 0)
