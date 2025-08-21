extends StaticBody2D



func _physics_process(delta: float) -> void:
	if GlobalVars.game_over:
		set_physics_process(false)
	else:	
		rotation += deg_to_rad(60) * delta  # saniyede 60 derece döner
