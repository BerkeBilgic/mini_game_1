extends Area2D

signal direction_power_up_collected


func _ready() -> void:
	if not is_connected("body_entered", Callable(self, "_on_body_entered")):
		connect("body_entered", Callable(self, "_on_body_entered"))
	
	
func _on_body_entered(body):
	print("body girdi", body.name)
	
	if body.is_in_group("Ball"):
		print("direction power up collected!")
		emit_signal("direction_power_up_collected") 
		
		queue_free() #power up alındıktan sonra silinir
		
			
