extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var paddle: CharacterBody2D = $Paddle
@onready var paddle_2:CharacterBody2D=$paddle2

@onready var game_over_ui: Control = $GameOver_UI
@onready var player_1_score: Label = $player1_score
@onready var player_2_score: Label = $player2_score
@onready var hit_count: Label = $hit_count

@onready var win_sound: AudioStreamPlayer2D = $win_sound
@onready var score_sound: AudioStreamPlayer2D = $score_sound
@onready var mode_controller: Node = $mode_controller


@onready var timer: Timer = $Timer
@onready var power_up_timer: Timer = $powerup_timer

@onready var pause_menu: Control = $pause_menu

@onready var time_counter: CanvasLayer = $time_counter

@onready var countdown_label: Label = $countdown_label

@onready var set_score_1: Label = $set_score_1
@onready var set_score_2: Label = $set_score_2

@onready var timer_for_time_mode: Label = $timer_for_time_mode
@onready var anim_for_countdown: AnimationPlayer = $anim_for_countdown



@export var obstacle_scenes:Array[PackedScene] #engeller
@export var power_up_scenes:Array[PackedScene] #power uplar
@export var ball_scene:PackedScene # power up ile gelecek toplar için

var ball_list:Array[CharacterBody2D]=[] #SADECE POWER UP ILE GELEN TOPLAR İÇİN

@onready var flawless_effect: CanvasLayer = $flawless_effect



var loc_of_barriers=Vector2(0,0)

#var game_over=false bunu globalde oluşturdum

var initial_pos_ball=Vector2(400,-32)
var p2_pos=Vector2(400,-600)
var p1_pos=Vector2(400,256)
var to_player

var player1_score=0
var player2_score=0
var pending_player=0

const SPEED=500
var current_barrier=null
var is_paused=false
var general_barrier=null

var set_taken_by_p1=0
var set_taken_by_p2=0
var current_index=0

var time_left=GameConfig.time_s

var last10_s:bool=false
var last3_s:bool=false

var is_flawless:bool=false

var beep_sound:AudioStreamPlayer
var score_locked=false
var score_array:Array[int]=[]

var score_multiplier=1 #2xscore power up'ı alınca 2 olacak

var active_mode:BaseMode
var can_emit=true

var ball_list_include_all:Array[CharacterBody2D]

var is_paddle_1_shrinked=false
var is_paddle_2_shrinked=false

var paddle_1_scale
var paddle_2_scale
var p1_tween:Tween
var p2_tween:Tween


var prev_speed_1=GlobalVars.paddle_speed
var prev_speed_2=GlobalVars.paddle_speed

var paddle_pos
var paddle_2_pos

signal scored_in_classic(to_player:int)
signal scored_in_set(to_player:int)
signal scored_in_time(to_player:int)
signal scored_in_multiball(to_player:int,scored_ball:CharacterBody2D)
signal scored_in_speed_mode(to_player:int)
signal game_over
#signal scored_in_sudden_death_mode(to_player:int)

func spawn_random_barrier(): #şimdilik içine position argümanı vermiyorum, direkt (0,0) kullanacağım
	
	var prev_index=current_index
	
	if current_barrier and current_barrier.is_inside_tree():
		current_barrier.queue_free() #önceki engeli silmek için
		
	if GlobalVars.is_set_taken:
		current_barrier=null
		
		
	else:	
		var barrier_position=Vector2(0,0)
		var rng=RandomNumberGenerator.new()
		rng.randomize() #zamana göre rastgele seed üretmeyi sağlar
	
		var index=rng.randi_range(0,obstacle_scenes.size()-1)
		
		
		while index==prev_index:
			index=rng.randi_range(0,obstacle_scenes.size()-1)
		
		current_index=index	
		var barrier=obstacle_scenes[index].instantiate()
		var p=barrier.get("pos")
		
		if p!=null:
			barrier.global_position=barrier.pos
		
		else:	
			barrier.global_position=barrier_position
			#general_barrier=barrier
			
		add_child(barrier)
		current_barrier=barrier
		barrier.add_to_group("barriers")
		print("barrier name: ",barrier)
		print("barrier position: ",barrier.global_position)

func spawn_power_up():
	print("Power up spawnlandı")

	var rng = RandomNumberGenerator.new()
	rng.randomize() # rastgeleliği sağlamak için
	
	var is_pos_valid=false
	var random_x = rng.randi_range(100, 600)
	var random_y = rng.randi_range(-160, 160)
	var power_up_pos=Vector2(random_x,random_y)
	
	var index
	var path
	
	#time increaser için kontrol
	while true:
		index=rng.randi_range(0,GlobalVars.power_up_scenes.size()-1)
		path=GlobalVars.power_up_scenes[index]
		#eğer power up time increaser değilse veya mod time ise herhangi bir engel yok
		if path != "res://scenes/time_increaser_power_up.tscn" or GameConfig.mode == GameConfig.MODE.Time_mode:
			break

	
	if index!=-1:
		var power_up_resource:PackedScene=load(path)
		var power_up=power_up_resource.instantiate()
	
		if power_up.has_signal("speed_power_up_collected"):
			power_up.connect("speed_power_up_collected", Callable(self, "_on_speed_power_up_collected"))

		if power_up.has_signal("direction_power_up_collected"):
			power_up.connect("direction_power_up_collected", Callable(self, "_on_direction_power_up_collected"))
		
		if power_up.has_signal("shrink_power_up_collected"):
			power_up.connect("shrink_power_up_collected",Callable(self,"_on_shrink_power_up_collected"))
		
		if power_up.has_signal("reverse_dir_for_paddle_collected"):
			power_up.connect("reverse_dir_for_paddle_collected",Callable(self,"_on_reverse_dir_for_paddle_collected"))

		if power_up.has_signal("slow_power_up_collected"):
			power_up.connect("slow_power_up_collected",Callable(self,"_on_slow_power_up_collected"))				

		if power_up.has_signal("speed_paddle_power_up_collected"):
			power_up.connect("speed_paddle_power_up_collected",Callable(self,"_on_speed_paddle_power_up_collected"))
	
		if power_up.has_signal("multiball_power_up_collected"):
			power_up.connect("multiball_power_up_collected",Callable(self,"_on_multiball_power_up_collected"))
	
		if power_up.has_signal("two_x_point_collected"):
			power_up.connect("two_x_point_collected",Callable(self,"_on_two_x_point_collected"))
	
		if power_up.has_signal("giant_ball_power_up_collected"):
			power_up.connect("giant_ball_power_up_collected",Callable(ball,"_on_giant_ball_power_up_collected"))
		
		if power_up.has_signal("time_increaser_power_up_collected"):
			power_up.connect("time_increaser_power_up_collected",Callable(self,"_on_time_increaser_power_up_collected"))
		
		power_up.global_position=power_up_pos
	
		add_child(power_up)
		power_up.add_to_group("power_ups")


func clean_after_set_taken(): 
	for child in get_tree().get_nodes_in_group("barriers"):
		child.queue_free()
		

func clean_power_ups():
	for child in get_tree().get_nodes_in_group("power_ups"): 
		child.queue_free()

func clean_ball_list():
	for b in ball_list_include_all:
		if is_instance_valid(b):
			b.queue_free()
	ball_list_include_all.clear()	
			
	
			
func end_game_by_time():
	ball.set_physics_process(false)
	GlobalVars.game_over=true
	
	timer_for_time_mode.visible=false
	timer_for_time_mode.modulate=Color.WHITE
	timer_for_time_mode.scale=5*Vector2.ONE #biz bu labelı 5le scale ederek kullanıyoruz
	last10_s=false
	last3_s=false
	anim_for_countdown.stop(true)
	audio_play()
	ball.position=initial_pos_ball
	beep_sound.stop()	
	score_multiplier=1
	is_flawless=false
	
	if player1_score>player2_score:
		player_1_score.text="player1: "+str(player1_score)
		player_2_score.text="player2: "+str(player2_score)
		game_over_func("Player 1 wins")
		GlobalVars.winner="Player 1"
		
	elif player1_score<player2_score:
		player_1_score.text="player1: "+str(player1_score)
		player_2_score.text="player2: "+str(player2_score)
			
		game_over_func("Player 2 wins")
		GlobalVars.winner="Player 2"
		
	else: #zaman modunda berabere bitebilir
		player_1_score.text="player1: "+str(player1_score)
		player_2_score.text="player2: "+str(player2_score)
		
		game_over_func("Draw")
		GlobalVars.winner="draw"
		
		

"""
func build_time_anim():
	if anim_for_countdown.has_animation("PulseLoop"): #animasyon kullanılıp işi bittikten sonra sıfırlansın
		anim_for_countdown.remove_animation("PulseLoop")
		
	if anim_for_countdown.has_animation("Flash"):
		anim_for_countdown.remove_animation("Flash")
		
	#pulse loop	
	var pulse=Animation.new()
	pulse.length=0.5
	pulse.loop_mode=true
	"""
					
		
func countdown_for_next_set():
	ball.position=initial_pos_ball
	countdown_label.visible=true
	ball.set_physics_process(false)	
	var time_left:=3
	
	while time_left>0:
		countdown_label.text=str(time_left)
		countdown_label.modulate=Color(1,1,1,1) #tam opak olması için içi 1,1,1,1
		countdown_label.scale=Vector2(1,1) #bunu yapmamızın sebebi sayıyı büyüttükten sonra yeni sayıda eski haline çevirebilmek
		
		#var tween=create_tween()
		#tween.tween_property(countdown_label,"scale",Vector2(2,2),1.0) #countdown label 2,2 ile 1 sn boyunca scale edilecek
		#tween.tween_property(countdown_label,"modulate",Color(0.1,0.1,0.1,0.1),1.0) #label 1 saniye içinde saydamlaşsın
		
		await get_tree().create_timer(1.0).timeout	
		time_left-=1
		
	countdown_label.visible=false	
	
		
func reset_label():
	player_1_score.text="player1: "+str(0)
	player_2_score.text="player2: "+str(0)
	
	
func game_over_func(winner_text:String):
	GlobalSignals.game_over.emit()
	effect_flawless_win()	
	if not is_flawless:
		audio_play()
		
	GlobalVars.game_over=true
	
	ball.position=initial_pos_ball
	ball.visible=true
	ball.set_physics_process(false)
	print("ball: ",ball," pos: ",ball.position)
	#paddle.set_physics_process(false)
	#paddle_2.set_physics_process(false)
	game_over_ui.show_ui(winner_text) 

	player1_score=0
	player2_score=0
	GlobalVars.prev_score=null
	GlobalVars.streak=0
	GlobalVars.score=Vector2.ZERO
	
	score_array=[]
	is_flawless=false
	score_multiplier=1
		
	
func audio_play():
	if not win_sound.playing:
		win_sound.play()

func restart_game():
	GlobalVars.game_over=false
	SceneRouter.goto("Game_node")
	
	

func reset_ball(to_player:int):
	#for b in ball_list_include_all:
	#	if is_instance_valid(b):
	#		b.queue_free()
	#ball_list_include_all.clear() #yukarıdaki döngü ekstra ball nodelarını siler ama clear yapmazsak liste içinde null değerler kalır
	
	if not ball:
		print("reset ballda top instansiate ediliyor")
		ball=preload("res://scenes/ball.tscn").instantiate()
		add_child(ball)	
	
	ball.visible=true
	ball.position=initial_pos_ball	
	ball.set_physics_process(true)	
	score_locked=false
	
	var angle_x=randf_range(-0.65,0.65)
	var direction_y
	
	if to_player==1:
		direction_y=-1
	elif to_player==2:
		direction_y=1
		
	var direction=Vector2(angle_x,direction_y).normalized()
	#ball.SPEED=1000 if GameConfig.mode==GameConfig.MODE.Speed_mode else 500	
	
	ball.velocity=direction*ball.SPEED
	
	if GlobalVars.game_over:
		ball.set_physics_process(false)



func reset_ball_delay(player:int,wait_time:float):
	print("reset ball delaydayızzz")
	
	if GameConfig.mode!=GameConfig.MODE.Multi_balls:
		print("reset balldeki top silme çalıştı")
		for b in ball_list_include_all:
			if is_instance_valid(b):
				b.queue_free()
		ball_list_include_all.clear()
		
		ball=preload("res://scenes/ball.tscn").instantiate()
		add_child(ball)
		ball_list_include_all.append(ball)
	
	if not ball:
		print("ball yeniden yükleniyor")
		ball=preload("res://scenes/ball.tscn").instantiate()
		add_child(ball)
		ball_list_include_all.append(ball)
	
	ball.visible=true
	ball.position=initial_pos_ball
	ball.set_physics_process(false)  # bekleme sırasında durdur
	
	
	if GameConfig.mode==GameConfig.MODE.Speed_mode:
		print("reset ball if girdi(speed mod ayarlarına göre reset)")
		paddle.speed=720
		paddle_2.speed=720
		ball.SPEED=1000
	
	elif GameConfig.mode==GameConfig.MODE.Multi_balls:
		GlobalVars.paddle_speed=720
		GlobalVars.ball_speed=500
		
		
	#else:			
	#	paddle.speed=360
	#	paddle_2.speed=360
	#	ball.SPEED=500
	
		
	score_multiplier=1
	pending_player=player
	timer.start(wait_time)
	score_locked=false
	

func _on_timer_timeout() -> void:
	reset_ball(pending_player)

	

func effect_three_row():
	print("three_row girildi")
	var streak=count_streak() if !score_array.is_empty() else 0
	var text=Label.new()
	
	if streak>=3 and !GlobalVars.game_over:
		#MusicManager.play_three_in_a_row_sfx()
		if streak>=5:
			MusicManager.unstoppable_sfx()
			
		text.text=str(streak)+" in a row"	
		text.add_theme_font_size_override("font_size",40)
		text.add_theme_color_override("font_color",Color.DARK_RED)
		text.position=Vector2(270,-150)
		text.visible=true
		text.visibility_layer=100
		add_child(text)
		await get_tree().create_timer(1.5+streak/20).timeout
	text.queue_free()	
	
func effect_flawless_win():	
	var flawless_condition:bool=max(GlobalVars.score[0],GlobalVars.score[1])-min(GlobalVars.score[0],GlobalVars.score[1])==GameConfig.score_for_set	
	if flawless_condition and GameConfig.score_for_set>=5:
		is_flawless=true
		print("flawless win fonk çalıştı")
		MusicManager.flawless_victory_sound()
		flawless_effect.visible=true
		flawless_effect.play_flawless_effect()
		flawless_effect.add_confeti_15times(Vector2(360,420))	
			
func _ready() -> void:
	ball_list_include_all.append(ball)
	ball.visible=true
	paddle_1_scale = paddle.scale  # Vector2(x, y)
	paddle_2_scale=paddle_2.scale	
	set_score_1.visible=false
	set_score_2.visible=false
	timer_for_time_mode.visible=false
	
	var p1_tween:Tween
	var p2_tween:Tween
	
	paddle_pos=paddle.global_position
	paddle_2_pos=paddle_2.global_position
	
	beep_sound=AudioStreamPlayer.new()
	beep_sound.stream=preload("res://assets/beep_sound.wav")
	add_child(beep_sound)
	if GameModeManager.mode_changed.is_connected(Callable(self, "_on_mode_changed")):
		GameModeManager.mode_changed.disconnect(Callable(self, "_on_mode_changed"))
	
	GameModeManager.mode_changed.connect(_on_mode_changed)

	var ok := GameModeManager.is_connected("mode_changed", Callable(self, "_on_mode_changed"))
	print("on_mmode_changed bağlandı mı? ",ok)
	
	
	GlobalSignals.scored_in_classic.connect(Callable(self,"_on_scored_in_classic"))
	#connect("scored_in_set",Callable(self,"_on_scored_in_set"))
	GlobalSignals.scored_in_set.connect(Callable(self,"_on_scored_in_set"))
	#connect("scored_in_time",Callable(self,"_on_scored_in_time"))
	GlobalSignals.scored_in_time.connect(Callable(self,"_on_scored_in_time"))
	GlobalSignals.scored_in_multiball.connect(Callable(self,"_on_scored_in_multiball"))
	connect("scored_in_speed_mode",Callable(self,"_on_scored_in_speed_mode"))
	
	
	#connect("scored_in_classic",Callable(ball,"_on_scored"))
	GlobalSignals.scored_in_classic.connect(Callable(ball,"_on_scored"))
	GlobalSignals.scored_in_set.connect(Callable(ball,"_on_scored"))
	GlobalSignals.scored_in_time.connect(Callable(ball,"_on_scored"))
	#connect("scored_in_set",Callable(ball,"_on_scored"))
	#connect("scored_in_time",Callable(ball,"_on_scored"))
	#connect("scored_in_speed_mode",Callable(ball,"_on_scored"))
	#connect("scored_in_multiball",Callable(ball,"_on_scored_in_multiball"))
	
	add_to_group("game_node")
	
	_on_mode_changed(GameModeManager.default_mode)
	
	GlobalVars.streak=0
	GlobalVars.prev_score=null
	GlobalVars.game_over=false
	player1_score=0
	player2_score=0
	
	GlobalVars.game_over=false
	GlobalVars.global_counter=0
	
	MusicManager.scene_changed(self)
	
	ball.connect("collision_happened", Callable(self, "_on_collision_happened"))
	pause_menu.visible=false
	power_up_timer.wait_time=GlobalVars.power_up_spawn_duration
	power_up_timer.start()
	#powerup_timer.timeout(connect(signal(spawn_power_up)))
	
	game_over_ui.retry_pressed.connect(restart_game)
	player_1_score.text="player1: "+str(player1_score)
	player_2_score.text="player2: "+str(player2_score)
	


func check_score_for_ball_list():
	
	if score_locked:
		return
	
	for b in ball_list_include_all:
		if b.position.y>400:
			score_array.append(2)
			if score_multiplier==2:
				score_array.append(2)
					
			GlobalSignals.scored_in_classic.emit(2)
			GlobalVars.prev_score=2
			score_locked=true
			return
				
		elif b.position.y<-650:
			score_array.append(1)
				
			if score_multiplier==2:
				score_array.append(1)
					
			GlobalSignals.scored_in_classic.emit(1)
			GlobalVars.prev_score=1
			score_locked=true
			return
	

func check_score_classic():
	check_score_for_ball_list()
	if score_locked:
		return
			
	if ball.position.y>400:
		score_array.append(2)
		if score_multiplier==2:
			score_array.append(2)	
			
		GlobalSignals.scored_in_classic.emit(2)
		GlobalVars.prev_score=2
		score_locked=true		
		return
			
	elif ball.position.y<-650:
		score_array.append(1)
		if score_multiplier==2:
			score_array.append(1)
				
		GlobalSignals.scored_in_classic.emit(1)
		GlobalVars.prev_score=1
		score_locked=true
		return
			
	
func check_score_set():
	if score_locked:
		return
	
	check_score_for_ball_list()
		
	if ball.position.y>400:
		GlobalSignals.scored_in_set.emit(2)
		GlobalVars.prev_score=2
		score_locked=true
		score_array.append(2)
		if score_multiplier==2:
			score_array.append(2)
		return
			
	elif ball.position.y<650:
		GlobalSignals.scored_in_set.emit(1)
		GlobalVars.prev_score=1
		score_locked=true
		score_array.append(1)
		if score_multiplier==2:
			score_array.append(1)
		
		return	
				
		
func check_score():
	
	if GameConfig.mode==GameConfig.MODE.Classic_mode:
		check_score_classic()
				
	elif GameConfig.mode==GameConfig.MODE.Set_mode:
		check_score_set()
	
	
	elif GameConfig.mode==GameConfig.MODE.Time_mode:
		if score_locked:
			return
			
		if ball.position.y>400:
			GlobalSignals.scored_in_time.emit(2)
			GlobalVars.prev_score=2
			score_locked=true
			score_array.append(2)
			if score_multiplier==2:
				score_array.append(2)
			
			return
			
		elif ball.position.y<-650:
			
			GlobalSignals.scored_in_time.emit(1)
			GlobalVars.prev_score=1
			score_array.append(1)
			if score_multiplier==2:
				score_array.append(1)
			score_locked=true
			
			return
					
		for b in ball_list_include_all:
			if b.position.y>400:
				
				GlobalSignals.scored_in_time.emit(2)
				GlobalVars.prev_score=2
				score_array.append(2)
				if score_multiplier==2:
					score_array.append(2)
				score_locked=true
				return
				
			elif b.position.y<-650:
				
				GlobalSignals.scored_in_time.emit(1)
				GlobalVars.prev_score=1
				score_array.append(1)
				if score_multiplier==2:
					score_array.append(1)
				
				score_locked=true
				return	
		
		
	elif GameConfig.mode==GameConfig.MODE.Speed_mode:
		check_score_classic()
		
									
	elif GameConfig.mode==GameConfig.MODE.Multi_balls:
		# bu modda sayı olunca halen top varsa oyun devam edecek, sıfırlanmayacak
		active_mode.check_score_multiball(self,ball_list_include_all)
				
	elif GameConfig.mode==GameConfig.MODE.Sudden_death_mode:
		active_mode.check_score_sudden_death(self,ball)		
	
	elif GameConfig.mode==GameConfig.MODE.Giant_ball:
		check_score_classic()
	elif GameConfig.mode==GameConfig.MODE.Hot_potato:
		check_score_classic()
	
func start_emit_cooldown():
	var t=get_tree().create_timer(0.2)
	await t.timeout
	can_emit=true
	
func count_streak():
	GlobalVars.streak=0
	
	if score_array.is_empty():
		return 0
		
	var last_score=score_array.back()
	GlobalVars.last_scorer=last_score
	for i in range(score_array.size() - 1, -1, -1):
		if score_array[i] == last_score:
			GlobalVars.streak += 1
		else:
			break	
	print(score_array,GlobalVars.streak)		
	return GlobalVars.streak				
	
			
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	#where_is_ball(ball)
	var max_collision_per_turn=0
	check_score()
	
	if GlobalVars.is_set_taken:
		clean_after_set_taken()
		
		
	if Input.is_action_just_pressed("ui_accept"):
		if GlobalVars.power_up_scenes.size()!=0:
			spawn_power_up()
		
		
	hit_count.text="ball collides "+str(GlobalVars.global_counter)+" times"
	
	if GlobalVars.game_over:
		return
				


func where_is_ball(ball):
	get_tree().create_timer(1).timeout
	if ball:
		print("ball: ",ball," pos: ",ball.position," visible? ",true if ball.visible else false," mod: ",GameConfig.mode)
	else:
		print("top şuan mevcut değil")
		
		
		
func _on_powerup_timer_timeout() -> void:
	if GlobalVars.game_over:
		pass
			
	elif GlobalVars.get_is_power_up_selected():	
		if GlobalVars.is_only_time_power_up_selected:
			pass
		else:	
			spawn_power_up()
	

func _on_direction_power_up_collected():
	GlobalVars.power_ups_taken+=1
	
	print("direction power up alındı")
	ball.apply_direction_power_up()
	power_up_timer.start()
	
func _on_speed_power_up_collected() -> void:
	GlobalVars.power_ups_taken+=1
	ball.apply_speed_boost(2.0,1.0)
	print("speed power up collected! speed: ",ball.SPEED)
	power_up_timer.start()




func squash_effect(target_node:Node2D):
	print("squash efekt çağrıldı")
	
	if target_node.has_meta("squash_tween"):
		var prev:Tween=target_node.get_meta("squash_tween")
		if is_instance_valid(prev):
			prev.kill()
		
	var original_scale=target_node.scale
	var squash_tween=create_tween()
	squash_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	squash_tween.tween_property(target_node,"scale",Vector2(original_scale.x*1.5,original_scale.y*0.8),0.5)
	print("ebatlar: ",original_scale.x," ve ",original_scale.y)
	
	target_node.set_meta("squash_tween", squash_tween)
	
func _on_shrink_power_up_collected():
	GlobalVars.power_ups_taken+=1
	
	var multiplier=0.5
	var tween_duration=0.5
	var shrink_timer=5.0
	var target_node: Node2D
	var target_flag_ref:bool
	var target_flag_name:String
	var target_tween: Tween
	var original_scale:Vector2
	var target_scale
	var _scale_tween:Tween
	
	if GlobalVars.last_touch==0:
		target_node=paddle_2
		target_flag_ref=is_paddle_2_shrinked
		target_flag_name="is_paddle_2_shrinked"
		target_tween=p2_tween
		original_scale=paddle_2_scale
		
	elif GlobalVars.last_touch==1:
		target_node=paddle
		target_flag_ref=is_paddle_1_shrinked
		target_flag_name="is_paddle_1_shrinked"
		target_tween=p1_tween
		original_scale=paddle_1_scale
		
	if target_flag_ref:
		#shrink_timer+=5 	
		return
	
	target_scale= original_scale * multiplier	
	if is_instance_valid(target_tween):
		target_tween.kill()	
		
	set(target_flag_name,true) #target flag ref=true ile aynı şey farklı bir kullamım olsun diye ekledim
	
	var tw=create_tween()
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)	
	tw.tween_property(target_node,"scale",target_scale,tween_duration)
	
	if target_node==paddle:
		p1_tween=tw
	else:
		p2_tween=tw	
		
	await get_tree().create_timer(shrink_timer).timeout
	
	var tw_back=create_tween()
	tw_back.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw_back.tween_property(target_node,"scale",original_scale,tween_duration)
	await tw_back.finished
	set(target_flag_name,false)		
	
			
func convert_actual_size(target_node:Node2D):
	var original_scale=paddle_1_scale
	var tw_back=create_tween()
	tw_back.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw_back.tween_property(target_node,"scale",original_scale,0.1)
		

func _on_reverse_dir_for_paddle_collected():
	GlobalVars.power_ups_taken+=1
	if GlobalVars.last_touch==0:
		paddle_2.reverse_controls=true
		
		var t = get_tree().create_timer(3.0)
		await t.timeout
		paddle_2.reverse_controls = false
		
	elif GlobalVars.last_touch==1:
		paddle.reverse_controls=true
		
		var t=get_tree().create_timer(3.0)
		await t.timeout
		paddle.reverse_controls=false


func stop_reverse_effect():
	paddle.reverse_controls=false
	paddle_2.reverse_controls=false

func _on_slow_power_up_collected():
	print("slow power up başı: ",paddle.velocity.length()," - ",paddle_2.velocity.length())
	GlobalVars.power_ups_taken+=1
	print("slow power up çalışıyor")
	var prev_hit_count=GlobalVars.global_counter
	
	if GlobalVars.last_touch==0:
		
		paddle_2.velocity.x*=0.5
		await get_tree().create_timer(3.0).timeout
		paddle_2.velocity.x*=2
		
	
	elif GlobalVars.last_touch==1:
		prev_speed_1=paddle.velocity.length() #length=magnitude
		paddle.velocity.x*=0.5
		await get_tree().create_timer(3.0).timeout
		paddle.velocity.x*=2
	
	print("slow power up sonu: ",paddle.velocity.length()," - ",paddle_2.velocity.length())		
			
			
func _on_speed_paddle_power_up_collected():
	GlobalVars.power_ups_taken+=1
	print("speed paddle power up çalışıyor")
	var prev_hit_count=GlobalVars.global_counter
	print("speed paddle başı: ",paddle.velocity.length()," - ",paddle_2.velocity.length())
	if GlobalVars.last_touch==1:

		paddle_2.velocity.x*=1.5
		await get_tree().create_timer(3.0).timeout
		paddle_2.velocity.x*=2/3
		
	
	elif GlobalVars.last_touch==0:
		
		paddle.velocity.x*=1.5
		await get_tree().create_timer(3.0).timeout
		paddle.velocity.x*=2/3
		
						
	print("speed paddle sonu: ",paddle.velocity.length()," - ",paddle_2.velocity.length())

func reset_paddle():
	paddle.velocity.x=GlobalVars.paddle_speed
	paddle_2.velocity.x=GlobalVars.paddle_speed
	paddle.position=paddle_pos
	paddle_2.position=paddle_2_pos
	print("skor sonrası hızlar: ",paddle.velocity.length()," - ",paddle_2.velocity.length())
	
func _on_multiball_power_up_collected(source_ball:CharacterBody2D): 
	GlobalVars.power_ups_taken+=1
	print("GameNodeda multiball çalıştı---------------------------------", source_ball)
	#if GlobalVars.num_of_ball<GlobalVars.max_multiballs:
	GlobalVars.num_of_ball+=1
		
	var base_direction=source_ball.velocity.normalized() #ana topun yönü
	var new_speed=source_ball.velocity.length() #ana topun hızının büyüklüğü
	var angles=[-15.0,15.0]
	var new_direction=base_direction.rotated( deg_to_rad(angles[0] if base_direction.x>0 else angles[1]) )
	var offset = Vector2(-6 if base_direction.x>0 else 6,0)
	var new_pos=source_ball.position+offset
		
	await get_tree().process_frame
	spawn_ball(new_pos,new_direction,new_speed)		
		

func _on_two_x_point_collected(ball:CharacterBody2D):
	GlobalVars.power_ups_taken+=1
	score_multiplier=2
	print("_on_two_x_collected çalıştı-------------------")
	two_x_score_text(ball.position)


func _on_time_increaser_power_up_collected():
	time_left+=5

func spawn_ball(position:Vector2,direction:Vector2,speed:float,immune_frame=1):
	#var b=ball_scene.instantiate()
	var b=preload("res://scenes/ball.tscn").instantiate()
	add_child(b)
	b.global_position=position
	b.velocity=direction.normalized()*speed
	#ball_list.append(b)
	b.add_to_group("Ball")
	print("yeni top: ",b," ",b.get_groups())
	ball_list_include_all.append(b)



func _on_menu_button_pressed() -> void:
	MusicManager.button_click_sound()
	
	is_paused=true
	pause_menu.visible=true
	get_tree().paused=is_paused
	

func _on_collision_happened():
	print("sinyal alındı")
	paddle.speed+=2
	paddle_2.speed+=2


func _on_scored_in_classic(to_player:int):
	time_counter.reset_time()
	convert_actual_size(paddle)
	convert_actual_size(paddle_2)
	clean_ball_list()	
	clean_power_ups()
	stop_reverse_effect()
	reset_paddle()
	
	GlobalVars.last_touch=null
	
	if not ball:
		print("on scored in classicte top instantiate edildi.")
		ball=preload("res://scenes/ball.tscn").instantiate()
		add_child(ball)
		ball.visible=true
		
	if to_player==1:
		player1_score+=1*score_multiplier
		GlobalVars.p1_score+=1*score_multiplier
		GlobalVars.score[0]+=1*score_multiplier
		
		if player1_score<GameConfig.score_for_set: #oyun bitmedi
			score_sound.play()
			spawn_random_barrier()
			player_1_score.text="player1: "+str(player1_score)
			reset_ball_delay(to_player,1) # 1 saniyelik delay lazım
			print("klasik modda reset ball delay çalıştı")
			
		elif player1_score==GameConfig.score_for_set: #oyun bitti
			
			player_1_score.text="player1: "+str(player1_score)
			player_2_score.text="player2: "+str(player2_score)
			
			game_over_func("Player 1 wins")
			GlobalVars.winner="Player 1"

		
	elif to_player==2:
		player2_score+=1*score_multiplier
		GlobalVars.p2_score+=1*score_multiplier
		GlobalVars.score[1]+=1*score_multiplier
		
		if player2_score<GameConfig.score_for_set: #oyun bitmediyse
			spawn_random_barrier()
			score_sound.play()
			player_2_score.text="player2: "+str(player2_score)
			reset_ball_delay(to_player,1)
			
		
		elif player2_score==GameConfig.score_for_set: #oyun bittiyse
			
			player_1_score.text="player1: "+str(player1_score)
			player_2_score.text="player2: "+str(player2_score)
			
			game_over_func("Player 2 wins")
			GlobalVars.winner="Player 2"

	effect_three_row()
	ball.visible=true
	ball.position=initial_pos_ball
	
	

func set_finished(to_player:int):
	GlobalVars.score[0]=0
	GlobalVars.score[1]=0
	GlobalVars.streak=0
	score_multiplier=1
	ball.set_physics_process(false)
	GlobalVars.is_set_taken=true
	player1_score=0
	player2_score=0
	score_array.clear()
	
	player_1_score.text="player1: "+str(player1_score)
	player_2_score.text="player2: "+str(player2_score)
	
	if to_player==1:
		set_taken_by_p1+=1
		set_score_1.text="Set score:" +str(set_taken_by_p1)
		if set_taken_by_p1<GameConfig.sets_to_win: #1.oyuncu henüz oyunu kazanmadıysa
			await countdown_for_next_set()
			reset_ball(2) #reset_ball_delay kullanmıyorum çünkü set sonrası zaten 3 saniye bekleme var
				
		elif set_taken_by_p1==GameConfig.sets_to_win: #1.oyuncu oyunu kazandıysa
			game_over_func("Player 1 wins")
			GlobalVars.winner="Player 1"
			audio_play()
		
		ball.visible=true		
		ball.position=initial_pos_ball
	
	elif to_player==2:
		set_taken_by_p2+=1
		set_score_2.text="Set score:" +str(set_taken_by_p2)
		if set_taken_by_p2<GameConfig.sets_to_win: #oyun bitmediyse
			await countdown_for_next_set()
			reset_ball(1)
		
		elif set_taken_by_p2==GameConfig.sets_to_win: #oyun bittiyse
			game_over_func("Player 2 wins")
			GlobalVars.winner="Player 2"
			audio_play()
		
		ball.visible=true		
		ball.position=initial_pos_ball
		
		
	
func _on_scored_in_set(to_player:int):
	GlobalVars.last_touch=null
	
	time_counter.reset_time()
	convert_actual_size(paddle)
	convert_actual_size(paddle_2)
	clean_ball_list()	
	clean_power_ups()
	stop_reverse_effect()
	reset_paddle()
	
	if not ball:
		print("on scored in classicte top instantiate edildi.")
		ball=preload("res://scenes/ball.tscn").instantiate()
		add_child(ball)
		ball.visible=true
		
	print("on_scored_set çalışıyor")
	
		
	if to_player==1:
		player1_score+=1*score_multiplier
		GlobalVars.p1_score+=1*score_multiplier
		GlobalVars.score[0]+=1*score_multiplier
		
		if player1_score<GameConfig.score_for_set: #set alınmadı
			GlobalVars.is_set_taken=false
			score_sound.play()
			spawn_random_barrier()
			player_1_score.text="player1: "+str(player1_score)
			reset_ball_delay(to_player,1) # set alınmadığında 1 saniyelik delay lazım
			
		
		elif player1_score==GameConfig.score_for_set:#GlobalVars.score_for_set: #set alındıysa
			set_finished(1)
		
		
	elif to_player==2:
		player2_score+=1*score_multiplier
		GlobalVars.p2_score+=1*score_multiplier
		GlobalVars.score[1]+=1*score_multiplier
		
		if player2_score<GameConfig.score_for_set: #set bitmediyse
			GlobalVars.is_set_taken=false
			spawn_random_barrier()
			score_sound.play()
			player_2_score.text="player2: "+str(player2_score)
			reset_ball_delay(to_player,1)
			
		elif player2_score==GameConfig.score_for_set: #set alındıysa
			set_finished(2)
	effect_three_row()
	
	ball.visible=true
	ball.position=initial_pos_ball
	
	
func _on_scored_in_time(to_player:int):
	time_counter.reset_time()
	convert_actual_size(paddle)
	convert_actual_size(paddle_2)
	clean_ball_list()	
	clean_power_ups()
	stop_reverse_effect()
	reset_paddle()
	
	
	GlobalVars.last_touch=null
	if not ball:
		print("on scored in classicte top instantiate edildi.")
		ball=preload("res://scenes/ball.tscn").instantiate()
		add_child(ball)
		ball.visible=true
		
	print("add point time çağrıldı")
	
	var t=Timer.new()
	var time_counter=GameConfig.time_s
	
	for b in ball_list_include_all:
		if is_instance_valid(b):
			b.queue_free()
	ball_list_include_all.clear()
	
	for child in get_tree().get_nodes_in_group("power_ups"): 
		child.queue_free()	 #sayı alındıktan sonra power upları siler
		
	if to_player==1:
		player1_score+=1*score_multiplier
		GlobalVars.p1_score+=1*score_multiplier
		GlobalVars.score[0]+=1*score_multiplier
		score_sound.play()
		spawn_random_barrier()
		player_1_score.text="player1: "+str(player1_score)
		reset_ball_delay(to_player,1) # 1 saniyelik delay lazım
			
		
		
	elif to_player==2:
		player2_score+=1*score_multiplier
		GlobalVars.p2_score+=1*score_multiplier
		GlobalVars.score[1]+=1*score_multiplier
		score_sound.play()
		spawn_random_barrier()
		player_2_score.text="player2: "+str(player2_score)
		reset_ball_delay(to_player,1) # 1 saniyelik delay lazım
					
	ball.position=initial_pos_ball
	effect_three_row()	
	

func _on_scored_in_sudden_death_mode(to_player:int):
	print("add point klasik çağrıldı, dikkat burada top silme var")
	time_counter.reset_time()
	clean_power_ups()
	
	if to_player==1:
		player1_score+=1
		GlobalVars.p1_score+=1
		GlobalVars.score[0]+=1
		player_1_score.text="player1: "+str(player1_score)
		game_over_func("Player 1 wins")
		GlobalVars.winner="Player 1"
		
	elif to_player==2:
		player2_score+=1
		GlobalVars.p2_score+=1
		GlobalVars.score[1]+=1
		player_2_score.text="player2: "+str(player2_score)
		game_over_func("Player 2 wins")
		GlobalVars.winner="Player 2"
		
	
	
"""	
func _on_scored_in_multiball(to_player:int,scored_ball:CharacterBody2D):
	stop_reverse_effect()
	print(" on scored in multiball çağrıldı")
	
	ball_list.erase(scored_ball)
	ball_list_include_all.erase(scored_ball)
	
	scored_ball.queue_free()
	
	if to_player==1:
		player1_score+=1*score_multiplier
		GlobalVars.p1_score+=1*score_multiplier
		GlobalVars.score[0]+=1*score_multiplier
		score_sound.play()
		player_1_score.text="player1: "+str(player1_score)
		
		if ball_list_include_all.size()==0:
			for child in get_tree().get_nodes_in_group("power_ups"): 
				child.queue_free()	 #sayı alındıktan sonra power upları siler
				
			spawn_random_barrier()
			reset_ball_delay(to_player,1) # 1 saniyelik delay lazım
			ball.position=initial_pos_ball
			effect_three_row()	
		
		
	elif to_player==2:
		player2_score+=1*score_multiplier
		GlobalVars.p2_score+=1*score_multiplier
		GlobalVars.score[1]+=1*score_multiplier
		score_sound.play()
		player_2_score.text="player2: "+str(player2_score)
		
		if ball_list_include_all.size()==0: #hiç top kalmadıysa
			for child in get_tree().get_nodes_in_group("power_ups"): 
				child.queue_free()	 #sayı alındıktan sonra power upları siler
			
			spawn_random_barrier()
			reset_ball_delay(to_player,1) # 1 saniyelik delay lazım
			ball.position=initial_pos_ball
			effect_three_row()
			"""		
		
		
func two_x_score_text(pos:Vector2):
	print("two x label fonk çalıştı----------------")
	var l=Label.new()
	l.global_position=pos
	l.add_theme_color_override("font_color",Color.GOLD) #yazının rengi
	l.add_theme_font_size_override("font_size",20)
	l.add_theme_color_override("font_outline_color",Color.BLACK) #yazının kenarındaki renk
	l.add_theme_constant_override("outline_size",8)
	l.text="2x points!"
	add_child(l)
	l.visible=true
	await get_tree().create_timer(1.0).timeout
	l.queue_free()


func _on_mode_changed(mode:GameConfig.MODE):
	print("yeni oyun modu: ",mode)
	if active_mode:
		active_mode.exit()
		active_mode.queue_free()
		active_mode=null
		
	match mode:
		
		GameConfig.MODE.Speed_mode:
			active_mode=preload("res://scenes/speed_mode.tscn").instantiate()
			
		
		GameConfig.MODE.Sudden_death_mode:
			active_mode=preload("res://scenes/sudden_death_mode.tscn").instantiate()
			active_mode.connect("scored_in_sudden_death_mode",Callable(self,"_on_scored_in_sudden_death_mode"))	
			
		GameConfig.MODE.Classic_mode:
			active_mode=preload("res://scenes/classic_mode.tscn").instantiate()
			
		GameConfig.MODE.Set_mode:	
			active_mode=preload("res://scenes/set_mode.tscn").instantiate()
		
		GameConfig.MODE.Time_mode:

			active_mode=preload("res://scenes/time_mode.tscn").instantiate()
			active_mode.connect("time_mode_finished_by_time",Callable(self,"end_game_by_time"))
			var is_signal_connected=active_mode.is_connected("time_mode_finished_by_time",Callable(self,"end_game_by_time"))
			print("end game fonksiyonu bağlandı mı---> ",is_signal_connected)
			
			
		GameConfig.MODE.Multi_balls:
			active_mode=preload("res://scenes/multi_ball_mode.tscn").instantiate()	
	
		GameConfig.MODE.Giant_ball:
			active_mode=preload("res://scenes/giant_ball_mode.tscn").instantiate()
			
		GameConfig.MODE.Hot_potato:
			active_mode=preload("res://scenes/hot_potato_mode.tscn").instantiate()
		
		
	mode_controller.add_child(active_mode)
	print(">> calling enter()")		
	active_mode.enter(self)
