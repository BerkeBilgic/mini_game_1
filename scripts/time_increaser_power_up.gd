extends Area2D


signal time_increaser_power_up_collected



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ball"):
		print("time increaser power upa top girdi------------------------------")
		emit_signal("time_increaser_power_up_collected")
		queue_free()
