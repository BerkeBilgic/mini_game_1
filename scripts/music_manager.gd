extends AudioStreamPlayer

func _ready():
	
	stream=preload("res://assets/pixel-song-21-72627.mp3")
	autoplay=true
	connect("finished",Callable(self,"_on_music_finished"))
	
func _on_music_finished():
	stream=preload("res://assets/pixel-song-21-72627.mp3")
	autoplay=true
	
