extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var paddle: CharacterBody2D = $Paddle
@onready var paddle_2:CharacterBody2D=$paddle2
@onready var game_over_ui: CanvasLayer = $GameOver_UI
@onready var player_1_score: Label = $player1_score
@onready var player_2_score: Label = $player2_score
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var timer: Timer = $Timer

var game_over=false
var initial_pos_ball=Vector2(-1,-1)
var player1_score=0
var player2_score=0
var pending_player=0
const SPEED=300

func add_point(to_player:int):
	
	if to_player==1:
		player1_score+=1
		player_1_score.text="player1: "+str(player1_score)
		ball.position=initial_pos_ball
		reset_ball_delay(to_player,1)
		
		
		
	elif to_player==2:
		player2_score+=1
		player_2_score.text="player2: "+str(player2_score)
		ball.position=initial_pos_ball
		reset_ball_delay(to_player,1)
		
		
		
	if player1_score==3:
		ball.set_physics_process(false)
		game_over_func("Player 1 wins")
		audio_play()
	elif player2_score==3:
		ball.set_physics_process(false)
		game_over_func("Player 2 wins")	
		audio_play()
	
		

func game_over_func(winner_text:String):
	game_over=true
	ball.set_physics_process(false)
	paddle.set_physics_process(false)
	paddle_2.set_physics_process(false)
	game_over_ui.show_ui(winner_text) 


func audio_play():
	if not audio_stream_player_2d.playing:
		audio_stream_player_2d.play()

func restart_game():
	#var current_scene_path = get_tree().current_scene.filename
	get_tree().change_scene_to_file("res://scenes/ball_game.tscn")
	
#func restart_game():
	#get_tree().call_deferred("reload_current_scene") #deferred ile biraz geciktirerek parantez içi çalışır


func reset_ball(to_player:int):
	
	ball.position=initial_pos_ball
	ball.set_physics_process(true)

	var angle_x=randf_range(-0.8,0.8)
	var direction_y
	
	if to_player==1:
		direction_y=-1
	elif to_player==2:
		direction_y=1
		
	var direction=Vector2(angle_x,direction_y).normalized()	
	ball.velocity=direction*SPEED
	if game_over:
		ball.set_physics_process(false)

func reset_ball_delay(player:int,wait_time:float):
	ball.position=initial_pos_ball
	pending_player=player
	timer.start(wait_time)
	ball.set_physics_process(false)  # bekleme sırasında durdur

	

func _on_timer_timeout() -> void:
	reset_ball(pending_player)


func _ready() -> void:
	game_over_ui.retry_pressed.connect(restart_game)
	player_1_score.text="player1: "+str(player1_score)
	player_2_score.text="player2: "+str(player2_score)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_over:
		return
	
	if ball.position.y>200:
		add_point(2)
		
		
	elif ball.position.y<-200:
		add_point(1)
		
		
	"""if ball.position.y>200 or ball.position.y<-250:
		
		print("ball is fallen")
		game_over=true
		game_over_ui.show_ui()
		ball.set_physics_process(false)
		paddle.set_physics_process(false)
		
		audio_play()"""
			
