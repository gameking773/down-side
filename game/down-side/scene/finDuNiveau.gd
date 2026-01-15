extends Area3D

@onready var pizza_node = $Sprite3D

func _ready():
	if pizza_node:
		pizza_node.hframes = 1
		pizza_node.frame = 0

func _on_body_entered(body):
	if body.name == "player":
		set_deferred("monitoring", false)
		gagner_niveau()

func gagner_niveau():
	await get_tree().create_timer(0.5).timeout
	
	if LevelHandler:
		LevelHandler.next_level()
