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
		print("Félicitations, jeu terminé !")
		get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")

func next_level():
	load_level(current_level_index + 1)
 
func restart_level():
	get_tree().reload_current_scene()
	
