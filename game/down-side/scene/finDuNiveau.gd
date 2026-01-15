extends Area3D


func _on_body_entered(body):
	if body.name == "player":
		set_deferred("monitoring", false)
		gagner_niveau()

func gagner_niveau():
	await get_tree().create_timer(0.5).timeout
	
	if LevelHandler:
		LevelHandler.next_level()
