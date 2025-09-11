extends Area2D

signal two_x_point_collected(ball:CharacterBody2D)

func _ready() -> void:
	connect("body_entered",Callable(self,"_on_body_entered"))

func _on_body_entered(body):
	if body.is_in_group("Ball"):
		print("body girdi--------------------------")
		emit_signal("two_x_point_collected",body)
		queue_free()
