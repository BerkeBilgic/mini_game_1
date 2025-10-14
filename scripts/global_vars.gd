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

var max_multiballs=3
var num_of_ball=1

var obstacle_scenes:Array
var power_up_scenes:Array


var speed_power_up_active=false
var direction_power_up_active=false
var slow_power_up_active=false
var reverse_dir_power_up_active=false
var speed_paddle_power_up_active=false
var two_x_power_up_active=false
var multiball_power_up_active=false
var big_ball_power_up_active=false
var time_increaser_power_up_active=false
