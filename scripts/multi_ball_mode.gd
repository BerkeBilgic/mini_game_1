extends BaseMode

var previous_active_power_up_list:Array
var power_up_files:Array
var local_ball_list:Array
var local_ball:CharacterBody2D
var spawn_check=true
var BallScene=preload("res://scenes/ball.tscn").instantiate()
var new_ball:CharacterBody2D
signal speed_params_changed

func enter(game:Node2D):
	previous_active_power_up_list.clear()
	GlobalVars.power_up_spawn_duration=2.5 
	GlobalVars.paddle_speed=720
	super.enter(game)
	emit_signal("speed_params_changed")
	
	for i in range(len(GlobalVars.is_active_power_up_list)):
		previous_active_power_up_list.append(GlobalVars.is_active_power_up_list[i])  
		GlobalVars.is_active_power_up_list[i]=false
	
		
	GlobalVars.is_active_power_up_list[5]=true #sadece multiball power up
	
	power_up_files=GlobalVars.power_up_scenes.duplicate(true)
	GlobalVars.power_up_scenes.clear()
	GlobalVars.power_up_scenes.append("res://scenes/ball_spawner_power_up.tscn")	
	#check_score_multiball(game,game.ball_list)


func exit():
	GlobalVars.paddle_speed=360
	GlobalVars.power_up_spawn_duration=5.0
	GlobalVars.is_active_power_up_list[5]=false
	for i in range(len(GlobalVars.is_active_power_up_list)):
		GlobalVars.is_active_power_up_list[i]=previous_active_power_up_list[i]
		
	for i in range(len(GlobalVars.power_up_scenes)):
		GlobalVars.power_up_scenes.append(power_up_files[i])	
	
	local_ball_list.clear()
	emit_signal("speed_params_changed")

func check_score_multiball(game_node:Node2D,ball_list:Array[CharacterBody2D]):
	
	for balls in ball_list.duplicate():
		if balls:
			
			if balls.position.y>400:
				game_node.score_sound.play()
				game_node.score_array.append(2)
				GlobalVars.prev_score=2
				GlobalVars.score[1]+=1
				game_node.player_2_score.text="player2: "+str(int(GlobalVars.score[1]))
				local_ball=balls
				stash_ball(balls,ball_list)
				GlobalVars.last_scorer=2
				#emit_signal("scored_in_multiball",2)
				#local_ball_list.append(balls)
				#ball_list.erase(balls)
				#balls.get_parent().remove_child(balls) #queue_free yaparsak kendi topumuzda silinir yeniden 
				#instansiate etmemiz gerekir
			
			elif balls.position.y<-830:
				game_node.score_sound.play()
				game_node.score_array.append(1)		
				GlobalVars.prev_score=1
				GlobalVars.score[0]+=1
				game_node.player_1_score.text="player1: "+str(int(GlobalVars.score[0]))
				stash_ball(balls,ball_list)
				GlobalVars.last_scorer=1
				#emit_signal("scored_in_multiball",2)
				#local_ball_list.append(balls)
				#ball_list.erase(balls)
				#balls.get_parent().remove_child(balls)
		
		if GlobalVars.score[0]==GameConfig.score_for_set:
			print("multiballdayız, game_over_func bağlanacak")
			
			if not game_node.game_over.is_connected(_on_game_over.bind(ball_list)):
				game_node.game_over.connect(_on_game_over.bind(ball_list))
				
			game_node.game_over_func("Player 1 wins")
			GlobalVars.winner="Player 1"
			
		elif GlobalVars.score[1]==GameConfig.score_for_set:
			print("multiballdayız, game_over_func bağlanacak")
			
			if not game_node.game_over.is_connected(_on_game_over.bind(ball_list)):
				game_node.game_over.connect(_on_game_over.bind(ball_list))
				
			game_node.game_over_func("Player 2 wins")
			GlobalVars.winner="Player 2"
					
	if ball_list.size()==0:
		spawn_check=true
		game_node.spawn_random_barrier()
		
		spawn_new_ball(game_node)		
			



func spawn_new_ball(game_node):
	
	if local_ball_list.is_empty():
		new_ball=BallScene
		add_child(new_ball)
	else:	
		new_ball=local_ball_list.pop_front()
	
	
	new_ball.position=Vector2(400,-32)		
	new_ball.visible=true
	
	new_ball.velocity = Vector2.ZERO
	
	var shape := new_ball.get_node_or_null("CollisionShape2D")
	if shape:
		shape.set_deferred("disabled", false)	
		
	new_ball.set_physics_process(true)
	
	game_node.add_child(new_ball)
	game_node.ball=new_ball
	game_node.ball_list_include_all.append(new_ball)
	#game_node.reset_ball_delay(GlobalVars.prev_score,1)
	game_node.reset_ball_delay(GlobalVars.last_scorer,1)
	spawn_check=false
	
func _on_game_over(ball_list):
	print("multiballdaki on_game_over çalıştı-----")
	for b in ball_list:
		b.queue_free()
	
	
	new_ball=BallScene
	add_child(new_ball)
	
	
	new_ball.position=Vector2(400,-32)
	new_ball.set_physics_process(false)
						


func stash_ball(b:CharacterBody2D,ball_list:Array[CharacterBody2D]):
	if ball_list.has(b):
		ball_list.erase(b)
	
	var p=b.get_parent()
	if p:
		p.remove_child(b)
	
	b.set_physics_process(false)	
	b.visible=false	
	b.velocity=Vector2.ZERO
	b.position=Vector2.ZERO
	
	var shape := b.get_node_or_null("CollisionShape2D")
	if shape:
		shape.set_deferred("disabled", true)	
		
	local_ball_list.append(b)	
