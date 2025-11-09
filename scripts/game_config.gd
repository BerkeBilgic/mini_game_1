extends Node

enum MODE {Classic_mode,Time_mode,Set_mode,Sudden_death_mode,
Speed_mode,Multi_balls,Giant_ball,Hot_potato} #set modu sonrasındakiler mod
#sekmesinde olacak


var mode=MODE.Classic_mode
var players=2
var score_for_set=5 #klasikte oyun skoru için de kullanılır
var sets_to_win=3
var time_s=60

	
