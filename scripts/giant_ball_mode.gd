extends BaseMode


var previous_power_up_list:Array
var power_up_files:Array
var _game

func enter(game:Node2D):
	super.enter(game)
	_game=game
	GlobalVars.power_up_spawn_duration=2.5 
	GlobalVars.giant_ball_wait_time=10
	
	for i in range(len(GlobalVars.is_active_power_up_list)): #sadece giant ball olacak
		previous_power_up_list.append(GlobalVars.is_active_power_up_list[i])  
		GlobalVars.is_active_power_up_list[i]=false
		
		
	GlobalVars.is_active_power_up_list[7]=true
	
	power_up_files=GlobalVars.power_up_scenes.duplicate(true)
	GlobalVars.power_up_scenes.clear()
	GlobalVars.power_up_scenes.append("res://scenes/giant_ball_power_up.tscn")	
	
func exit():
	GlobalVars.is_active_power_up_list[7]=false
	for i in range(len(GlobalVars.is_active_power_up_list)):
		GlobalVars.is_active_power_up_list[i]=previous_power_up_list[i]
		
	for i in range(len(GlobalVars.power_up_scenes)):
		GlobalVars.power_up_scenes.append(power_up_files[i])	
	
	GlobalVars.giant_ball_wait_time=5.0
	GlobalVars.power_up_spawn_duration=5.0
	
	
