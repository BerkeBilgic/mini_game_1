extends Node2D

var pos=Vector2(120,0)
var SPEED = 80
var direction=1
var left_limit=60
var right_limit=550

@onready var rotating_barrier: StaticBody2D = $RotatingBarrier


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _physics_process(delta: float) -> void:
	if GlobalVars.game_over:
		set_physics_process(false)
	
	position.x+=direction*SPEED*delta
	
	if position.x<=left_limit or position.x>=right_limit:
		direction*=-1
				
