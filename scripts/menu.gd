extends CanvasLayer

@onready var pixel_song: AudioStreamPlayer2D = $pixel_song
@onready var button_click: AudioStreamPlayer2D = $button_click





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pixel_song.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	var mini_timer=Timer.new()
	mini_timer.wait_time=0.6
	mini_timer.one_shot=true
	mini_timer.autostart=false
	add_child(mini_timer)
	
	mini_timer.connect("timeout", Callable(self, "_on_timer_timeout"))
	
	mini_timer.start()
	pixel_song.stop()
	button_click.play()
	
	
	
	
func _on_timer_timeout():	
	get_tree().change_scene_to_file("res://scenes/game_node.tscn")
