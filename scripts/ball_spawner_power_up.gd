extends Area2D

signal multiball_power_up_collected(source_ball:CharacterBody2D) #source balldan topun konumunu,hızını,açısnı vb alıcaz

func _ready() -> void:
	connect("body_entered",Callable(self,"_on_body_entered"))
	
func _on_body_entered(body:Node2D):
	
	if body.is_in_group("Ball"):
		#iç içe geçme gibi sorunları önlemek için frame bittikten sonra sinyal emit edilsin
		print("ball spawnera girildi----------------------------------------------------")
		get_tree().call_group_flags(SceneTree.GROUP_CALL_DEFERRED, "game_node", "_on_multiball_power_up_collected", body)
		#emit_signal("multiball_power_up_collected",body)
		call_deferred("queue_free")
	
	"""
	if body.name=="Ball":
		emit_signal("multiball_power_up_collected")
		queue_free()
	"""
		
