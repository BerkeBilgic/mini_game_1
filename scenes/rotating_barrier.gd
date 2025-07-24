extends CharacterBody2D



func _process(delta: float) -> void:
	rotation += deg_to_rad(90) * delta  # saniyede 90 derece döner
