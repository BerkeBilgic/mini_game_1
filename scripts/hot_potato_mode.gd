extends BaseMode

const red_color=Color(1,0.1,0.1,0.8)
var _game
var time_left=GameConfig.time_s
var prev_time_s=GameConfig.time_s
var new_time_s=15

signal hot_potato_time_finished

func _process(delta: float) -> void:
	paint(_game)


func enter(game:Node2D):
	connect("hot_potato_time_finished",Callable(self,"_on_hot_potato_time_finished"))
	GameConfig.time_s=new_time_s
	
	super.enter(game)
	_game=game
	
	game.timer_for_time_mode.visible=true
	#var last10_s=false
	#var last3_s=false
	game.timer_for_time_mode.scale=5*Vector2.ONE
	game.timer_for_time_mode.modulate=Color.WHITE
	game.anim_for_countdown.stop(true)
	
	if not GlobalVars.game_over:
		var t=Timer.new()
		time_left=GameConfig.time_s
		t.wait_time=1.0 #her saniye sayaç güncellenmeli
		t.one_shot=false #otomatik tekrar etsin
		t.autostart=true
		add_child(t)
		t.timeout.connect(Callable(self,"_on_hot_potato_timer_timeout"))
		
		game.timer_for_time_mode.text=str(time_left)+"s"
	

func _on_hot_potato_timer_timeout():

	time_left-=1
	_game.timer_for_time_mode.text=str(time_left)+"s"
	
	
	if _game.time_left<=10 and _game.time_left>0 and not _game.last10_s:
		_game.last10_s=true
		_game.anim_for_countdown.play("new_animation") #new animation denilen son 10saniyedeki animasyon
	
	if time_left<=3 and time_left>0:
		#last3_s=true sanırım gerek yok
		var beep_sound=AudioStreamPlayer.new()
		beep_sound.stream=preload("res://assets/beep_sound.wav")
		add_child(beep_sound)
		beep_sound.play()
		_game.anim_for_countdown.play("last_3seconds")
		_game.anim_for_countdown.queue("new_animation") #üstteki bir kere çalışacak ardından bu devam
		
	if time_left==0:
		print("süre doldu")
		emit_signal("hot_potato_time_finished")
		time_left-=1 #bu kod bloğu bir daha çalışmasın diye	


func exit():
	GlobalVars.hot_potato_counter=10	
	clean_paint(_game)
	GameConfig.time_s=prev_time_s


func paint(game):
	if GlobalVars.last_touch==0:
		clean_paint(game)
		game.paddle.modulate=red_color
		
	elif GlobalVars.last_touch==1:
		clean_paint(game)
		game.paddle_2.modulate=red_color	
	
	elif GlobalVars.last_touch==null:
		clean_paint(game)
		game.ball.modulate=red_color

func clean_paint(game):
	game.ball.modulate=Color.WHITE #white ile eski modulate etkisi sıfırlanır
	game.paddle.modulate=Color.WHITE
	game.paddle_2.modulate=Color.WHITE
	

func _on_hot_potato_time_finished():
	#new_time_s=10
	time_left=17
	_game.time_left=17
	_game.last10_s=false
	_game.last3_s
	if GlobalVars.last_touch==0:
		GlobalSignals.scored_in_classic.emit(1)
	elif GlobalVars.last_touch==1:
		GlobalSignals.scored_in_classic.emit(2)
				
	
