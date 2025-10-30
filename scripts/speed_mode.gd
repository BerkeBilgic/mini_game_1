extends BaseMode


var _game:Node2D

signal speed_params_changed

func _ready() -> void:
	pass
	
	
	
func enter(game:Node2D):
	_game=game
	
	
	for i in range(len(GlobalVars.is_active_power_up_list)):
		GlobalVars.is_active_power_up_list[i]=false
		
	GlobalVars.is_active_power_up_list[0]=true #sadece speed power up olmalı
	GlobalVars.power_up_scenes.clear()
	GlobalVars.power_up_scenes.append("res://scenes/speed_power_up.tscn")	
	print("speed enter başı")
	super.enter(game) #BaseMode'dan miras almak için kullanılır
	"""
	game.ball.SPEED*=2
	game.paddle.speed*=2
	game.paddle_2.speed*=2
	"""
	GlobalVars.ball_speed=1000
	GlobalVars.paddle_speed=720
	
	emit_signal("speed_params_changed")
	print("speed enter sonu")
	
	
	
func exit():
	GlobalVars.ball_speed=500
	GlobalVars.paddle_speed=360
	
	for i in range(GlobalVars.is_active_power_up_list):
		GlobalVars.is_active_power_up_list[i]=false
	
	emit_signal("speed_params_changed")
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
