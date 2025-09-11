extends Area2D

signal reverse_dir_for_paddle_collected


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ball"):
		print("reverse power up alındı")
		emit_signal("reverse_dir_for_paddle_collected")
		queue_free()
		
		
