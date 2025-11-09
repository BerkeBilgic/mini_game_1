extends Node
var game_over=false

var global_counter=0
var local_counter=0

var last_touch=null 

var is_set_taken=false

var longest_turn=0
var winner=null
var p1_score=0
var p2_score=0
var power_ups_taken=0

var prev_score=null 
var streak=0
var score=Vector2.ZERO
var last_scorer

var num_of_ball=1

var obstacle_scenes:Array
var power_up_scenes:Array

var power_up_spawn_duration=5.0

var ball_speed=500
var paddle_speed=360


var speed_power_up_active=false
var direction_power_up_active=false
var slow_power_up_active=false
var reverse_dir_power_up_active=false
var speed_paddle_power_up_active=false
var two_x_power_up_active=false
var multiball_power_up_active=false
var big_ball_power_up_active=false
var time_increaser_power_up_active=false

var is_active_power_up_list=[speed_power_up_active,direction_power_up_active,reverse_dir_power_up_active,
slow_power_up_active,speed_paddle_power_up_active,multiball_power_up_active,two_x_power_up_active,
big_ball_power_up_active,time_increaser_power_up_active]

#var is_power_up_selected= true if is_active_power_up_list.any(func(x):return x) else false
#var is_power_up_selected = is_active_power_up_list.any(func(x): return x)

var giant_ball_wait_time=5.0

var hot_potato_counter=10



func get_is_power_up_selected() -> bool:
	return is_active_power_up_list.any(func(x): return x)


#eğer sadece time_increaser seçiliyse doğru, time increaser seçili değilse ya da birden çok şey seçiliyse yanlış
#var is_only_time_power_up_selected=true if time_increaser_power_up_active and len(is_active_power_up_list.filter(func(x):return x))==1 else false

func count_active_power_ups(power_ups: Array) -> int:
	var count = 0
	for is_active in is_active_power_up_list:
		if is_active:
			count += 1
	return count

#eğer sadece time_increaser seçiliyse doğru, time increaser seçili değilse ya da birden çok şey seçiliyse yanlış
var active_count = count_active_power_ups(is_active_power_up_list)
var is_only_time_power_up_selected = time_increaser_power_up_active and active_count == 1


func _ready() -> void:
	power_up_scenes.append("res://scenes/shrink_power_up.tscn")
