extends Area2D

signal speed_power_up_collected

func _ready() -> void:
	connect("body_entered",Callable(self,"_on_body_entered"))
	
func _on_body_entered(body):
	if body.name=="ball":
		emit_signal("speed_power_up_collected") 
		queue_free() #power up alındıktan sonra silinir
		
			
