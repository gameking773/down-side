extends Control

func _on_button_play_button_down() -> void:
	while modulate.a > 0:
		modulate.a -= 0.1
		await get_tree().create_timer(0.01).timeout
	queue_free()
