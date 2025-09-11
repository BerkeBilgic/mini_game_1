extends Area2D

signal speed_power_up_collected


func _ready() -> void:
	connect("body_entered",Callable(self,"_on_body_entered"))
	
func _on_body_entered(body):
	print("body girdi", body.name)
	
	if body.is_in_group("Ball"):
		print("power up collected!")
		emit_signal("speed_power_up_collected") 
		
		queue_free() #power up alındıktan sonra silinir
		
			
