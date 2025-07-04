extends Node2D

@onready var ball: Node2D = $Ball
@onready var paddle: Node2D = $Paddle
@onready var game_over_ui: CanvasLayer = $GameOver_UI



var game_over=false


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
		
	if ball.position.y>200 or ball.position.y<-250:
		print("ball is fallen")
		game_over=true
		game_over_ui.show_ui()
		ball.set_physics_process(false)
		paddle.set_physics_process(false)
		
		
			
