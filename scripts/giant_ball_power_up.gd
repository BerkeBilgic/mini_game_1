extends Area2D

signal giant_ball_power_up_collected



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ball"):
		print("giant ball power upa top girdi------------------------------")
		emit_signal("giant_ball_power_up_collected")
		queue_free()
