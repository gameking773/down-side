extends StaticBody3D

const force := 15

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.name == "hitbox_plr":
		area.get_parent().velocity.y += force
