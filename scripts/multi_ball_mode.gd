extends BaseMode

var previous_active_power_up_list:Array
var power_up_files:Array

func enter(game:Node2D):
	super.enter(game)
	
	for i in range(len(GlobalVars.is_active_power_up_list)):
		previous_active_power_up_list.append(GlobalVars.is_active_power_up_list[i])  
		GlobalVars.is_active_power_up_list[i]=false
	
		
	GlobalVars.is_active_power_up_list[5]=true #sadece multiball power up
	
	power_up_files=GlobalVars.power_up_scenes
	GlobalVars.power_up_scenes.clear()
	GlobalVars.power_up_scenes.append("res://scenes/ball_spawner_power_up.tscn")	


func exit():
	GlobalVars.is_active_power_up_list[5]=false
	for i in range(len(GlobalVars.is_active_power_up_list)):
		GlobalVars.is_active_power_up_list[i]=previous_active_power_up_list[i]
		
	for i in range(len(GlobalVars.power_up_scenes)):
		GlobalVars.power_up_scenes.append(power_up_files[i])	
	
