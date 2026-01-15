extends Node

var levels = [
	"res://scene/level1.tscn",
	"res://scene/level2.tscn"
]

var current_level_index = 0

func load_level(index: int):
	if index >= 0 and index < levels.size():
		current_level_index = index
		get_tree().change_scene_to_file(levels[index])
	else:
		return_to_menu()

func next_level():
	load_level(current_level_index + 1)
 
func restart_level():
	get_tree().reload_current_scene()

func return_to_menu():
	current_level_index = 0
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
