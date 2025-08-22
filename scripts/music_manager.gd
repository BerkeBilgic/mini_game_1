extends AudioStreamPlayer

func _ready():
	
	stream=preload("res://assets/pixel-song-21-72627.mp3")
	
	if not playing:
		play()
	connect("finished",Callable(self,"_on_music_finished"))
	
func _on_music_finished():
	#stream=preload("res://assets/pixel-song-21-72627.mp3")
	play()
	
