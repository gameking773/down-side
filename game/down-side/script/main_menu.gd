extends Control

func _on_button_play_pressed() -> void:
	LevelHandler.load_level(0)

func _on_button_leave_pressed() -> void:
	get_tree().quit()
