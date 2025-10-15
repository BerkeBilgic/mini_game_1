extends Area2D

signal small_ball_power_up_collected

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ball"):
		print("small ball power upa top girdi")
		emit_signal("small_ball_power_up_collected")
		queue_free()
