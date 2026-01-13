extends StaticBody3D

var open := false
var plr_near := false

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and not open and plr_near:
		open = true
		$AnimationPlayer.play('open')
		$Sprite3D.visible = false

func _on_plr_detector_area_entered(area: Area3D) -> void:
	if area.name == "hitbox_plr" and not open:
		plr_near = true
		$Sprite3D.visible = true

func _on_plr_detector_area_exited(area: Area3D) -> void:
	if area.name == "hitbox_plr":
		plr_near = false
		$Sprite3D.visible = false
