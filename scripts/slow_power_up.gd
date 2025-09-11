extends Area2D


signal slow_power_up_collected

func _ready() -> void:
	if not is_connected("body_entered", Callable(self, "_on_body_entered")):
		connect("body_entered", Callable(self, "_on_body_entered"))


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Ball"):
		emit_signal("slow_power_up_collected")
		queue_free()
