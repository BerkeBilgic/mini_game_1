extends CharacterBody2D

const speed=150
var platform_length=87

var left_limit=0
var right_limit=420
var direction=1
func _ready() -> void:
	pass
	
func _physics_process(delta: float) -> void:
	if GlobalVars.game_over:
		set_physics_process(false)
		
	position.x+=direction*delta*speed	
	
	if position.x<left_limit or position.x>right_limit:
		direction*=-1	
