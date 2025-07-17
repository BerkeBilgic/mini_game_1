extends CharacterBody2D


const SPEED = 120
var direction=1
var left_limit=-10
var right_limit=450

func _physics_process(delta: float) -> void:
	
	if GlobalVars.game_over:
		set_physics_process(false)
	
	position.x+=SPEED*direction*delta
	if position.x<=left_limit or position.x>=right_limit:
		direction*=-1
	
