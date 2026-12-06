extends Node
# Pausing uses Godot's built-in pause (get_tree().paused). While paused, every
# node stops processing: the game clock, meat timers, the player, the werewolf.
# Only nodes set to PROCESS_MODE_ALWAYS keep running (the pause menu does).

var paused := false

func set_paused(value: bool) -> void:
	paused = value
	get_tree().paused = value
