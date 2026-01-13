extends StaticBody3D

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.name == "hitbox_plr":
		area.get_parent().set_spawn($Area3D/CollisionShape3D.global_position)
