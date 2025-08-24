extends AudioStreamPlayer

var mode:String="" #menü veya game modunda olacak
const game_music="res://assets/pixel-song-21-72627.mp3"

func _ready():
	
	#stream=preload("res://assets/pixel-song-21-72627.mp3")
	if stream==null:
		stream=preload(game_music)
		
	if not playing:
		play()
		
	connect("finished",Callable(self,"_on_music_finished"))
	
	apply_mode_for_scene(get_tree().current_scene)
		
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
	else:
		print("bir sorun var")	
