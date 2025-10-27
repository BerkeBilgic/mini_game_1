extends BaseMode

var time_left=GameConfig.time_s
var _game

signal time_mode_finished_by_time

func enter(game:Node2D):
	super.enter(game)
	_game=game
	_init_time_mode(game)
func exit():
	pass	



func _init_time_mode(game:Node2D) -> void:	
	print("Time modu çalışıyor")
	
	game.set_score_1.visible=false
	game.set_score_2.visible=false			
	game.timer_for_time_mode.visible=true
	var last10_s=false
	var last3_s=false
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
		t.timeout.connect(Callable(self,"_on_time_mode_timer_timeout"))
		
		game.timer_for_time_mode.text=str(time_left)+"s"	
		
		
func _on_time_mode_timer_timeout():
	print("t süresi doldu")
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
		emit_signal("time_mode_finished_by_time")
		time_left-=1 #bu kod bloğu bir daha çalışmasın diye		
		
		
		
	
