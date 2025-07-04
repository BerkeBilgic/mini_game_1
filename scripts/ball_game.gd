extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var paddle: Node2D = $Paddle
@onready var game_over_ui: CanvasLayer = $GameOver_UI
@onready var player_1_score: Label = $Player1_score
@onready var player_2_score: Label = $Player2_score
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

var game_over=false
var initial_pos_ball=Vector2(-1,-1)
var player1_score=0
var player2_score=0

func add_point(to_player:int):
	if to_player==1:
		player1_score+=1
	elif to_player==2:
		player2_score+=1
		
	if player1_score==3:
		game_over_func("Player 1 wins")
		audio_play()
	elif player2_score==3:
		game_over_func("Player 2 wins")	
		audio_play()

func game_over_func(winner_text:String):
	ball.set_physics_process(false)
	paddle.set_physics_process(false)
	game_over_ui.show_ui(winner_text) 


func audio_play():
	if not audio_stream_player_2d.playing:
		audio_stream_player_2d.play()

func restart_game():
	#var current_scene_path = get_tree().current_scene.filename
	get_tree().change_scene_to_file("res://scenes/ball_game.tscn")
	
#func restart_game():
	#get_tree().call_deferred("reload_current_scene") #deferred ile biraz geciktirerek parantez içi çalışır


func _ready() -> void:
	game_over_ui.retry_pressed.connect(restart_game)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_over:
		return
	
	if ball.position.y>200:
		add_point(2)
		ball.position=initial_pos_ball
	elif ball.position.y<-200:
		add_point(1)
		ball.position=initial_pos_ball	
	"""if ball.position.y>200 or ball.position.y<-250:
		
		print("ball is fallen")
		game_over=true
		game_over_ui.show_ui()
		ball.set_physics_process(false)
		paddle.set_physics_process(false)
		
		audio_play()"""
			
