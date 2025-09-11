extends Area2D

signal shrink_power_up_collected



func _on_body_entered(body) -> void:
	if body.is_in_group("Ball"):
		print("shrink power up toplandı")
		emit_signal("shrink_power_up_collected")
		queue_free()
