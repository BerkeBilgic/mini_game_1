extends AudioStreamPlayer

var mode:String="" #menü veya game modunda olacak
var muted=false
var bus_index=AudioServer.get_bus_index("Master")
const game_music="res://assets/pixel-song-21-72627.mp3"
const button_click=preload("res://assets/button-124476.wav")
const flawless_victory=preload("res://assets/create_flawless_vict_small.mp3")
const three_in_a_row=preload("res://assets/say_3_in_a_row_with_-#3-1757262001993.wav")
const pop_effect=preload("res://assets/create_mini_pop_soun-1757260319931.wav")
const unstoppable=preload("res://assets/[Energetic_and_hyped_#2.wav")
const bouncing_sound=preload("res://assets/gameboy-pluck-41265.mp3")
const sudden_death_sound=preload("res://assets/Deep,_commanding_mal_#1-1761164123764.wav")
var sfx_player:AudioStreamPlayer


func _ready():
	var new_bus = "Yeni_Bus"
	var new_bus_index = AudioServer.get_bus_index(new_bus)

# 2. "SpikerSesi" adında bir bus (kanal) yoksa oluştur
	if new_bus_index == -1:
		AudioServer.add_bus()
	# Yeni eklenen bus her zaman en sondadır, indeksini alalım
		new_bus_index = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(new_bus_index,new_bus)
	
	var eq = AudioEffectEQ6.new()
	AudioServer.add_bus_effect(new_bus_index, eq, 0)
	eq.set_band_gain_db(1, 6.0)  # 1. Bant (100 Hz) sesini 6 dB yükselt (Dolgunluk)
	eq.set_band_gain_db(2, 4.0)  # 2. Bant (320 Hz) sesini 4 dB yükselt (Tokluk/Gövde)
	
	var bus_index=AudioServer.get_bus_index("Master")
	var current_db=AudioServer.get_bus_volume_db(bus_index)
	# desibel ölçeği logaritmiktir, onu yarılamak için önce lineere çevirip sonra tekrar orjinal hale çevirilmeli
	var current_linear=db_to_linear(current_db)
	var half_linear=current_linear/2.0
	var new_db=linear_to_db(half_linear)
	
	AudioServer.set_bus_volume_db(bus_index,new_db)
	#stream=preload("res://assets/pixel-song-21-72627.mp3")
	if stream==null:
		stream=preload(game_music)
		
	if not playing:
		play()
		
	connect("finished",Callable(self,"_on_music_finished"))
	apply_mode_for_scene(get_tree().current_scene)
	
	sfx_player=AudioStreamPlayer.new()
	add_child(sfx_player)
	sfx_player.bus="SFX"
	
		
func _on_music_finished():
	#stream=preload("res://assets/pixel-song-21-72627.mp3")
	play(0.0)
	
func scene_changed(new_scene):
	apply_mode_for_scene(new_scene)
	
func apply_mode_for_scene(scene):
	
	var prev_mode=mode #oyundan menüye dönerken şarkı 0dan, menüden menüye giderken şarkı kaldığı yerden çalmalı
	#bu yüzden önceki mod önemli
	
	if scene==null:
		return
	
	if scene and scene.is_in_group("game"):
		print("game grubu çalışıyor")
		mode="game"
		stop()	
		
	elif scene and scene.is_in_group("menu"):
		print("menü grubu çalışıyor")
		mode="menu"		
		if prev_mode=="game":
			play(0.0)
			
		#elif prev_mode=="menu":
		#	play()		


#mermi sesleri, patlamalar, çoklu adım sesi, yağmur damlaları için 
func sfx_one_shot(stream:AudioStream,pitch:float=1.0,vol_db:float=0.0,
fade_in:float=0.0,fade_out:float=0.0):
	var s=AudioStreamPlayer.new()
	s.bus="SFX" # bus ile sesi kategorize edersin. şuanda sound efect yaptık
	add_child(s)
	
	s.stream=stream
	s.pitch_scale=pitch #pitch kalınlık tizlik ayarlar, pitche 0.95-1.05 arası rastgele değer verirsek 
	#mekanik olmayan bir etki yaratır
	s.volume_db=vol_db
	if fade_in>0.0:
		var tw=create_tween()
		tw.tween_property(s,"volume_db",vol_db,fade_in).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	s.play()
	
	if not s.finished.is_connected(s.queue_free):
		s.finished.connect(s.queue_free)


#buton tıklaması, uyarı, tekli adım sesi gibi sesler için	
func play_sfx(stream:AudioStream,pitch:float=1.0,vol_db:float=0.0,bus="Master"):
	if sfx_player.playing:
		sfx_one_shot(stream,pitch,vol_db)
	
	sfx_player.stream=stream
	sfx_player.pitch_scale=pitch
	sfx_player.volume_db=vol_db
	
	sfx_player.play()	


func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("ui_mute")):
		muted=not muted
	
		if muted:
			
			AudioServer.set_bus_mute(bus_index,true)
		if not muted:
			AudioServer.set_bus_mute(bus_index,false)
				

func button_click_sound():
	play_sfx(button_click,randf_range(0.95,1.05)) #verilen pitch değeri sesi hafif kalınlaştırıp inceltir
	
func flawless_victory_sound():
	play_sfx(flawless_victory,0.85,-12)	
	
	
# üçlü eşleşme anında
func play_three_in_a_row_sfx():
	# Ana parlak ses (chime)
	play_sfx(three_in_a_row,randf_range(0.95, 1.05),randf_range(-3.0, -1.0))
	
func unstoppable_sfx():
	play_sfx(unstoppable,randf_range(0.98,1.02))


func bouncing_sound_thick():
	play_sfx(bouncing_sound,0.7)
	
	
func sudden_death_sfx():
	
	play_sfx(sudden_death_sound,0.7,0,"Yeni_bus")	
