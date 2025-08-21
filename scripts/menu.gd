extends CanvasLayer


@onready var button_click: AudioStreamPlayer2D = $button_click
@onready var confirmation_dialog: ConfirmationDialog = $ConfirmationDialog


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MusicManager.play()
	MusicManager.connect("finished",Callable(self,"_on_music_finished"))
	pass 

func _on_music_finished():
	MusicManager.play()	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	var mini_timer=Timer.new()
	mini_timer.wait_time=0.3
	mini_timer.one_shot=true
	mini_timer.autostart=false
	add_child(mini_timer)
	
	mini_timer.connect("timeout", Callable(self, "_on_timer_timeout"))
	
	mini_timer.start()
	button_click.play()
	
	
	
	
func _on_timer_timeout():	
	get_tree().change_scene_to_file("res://scenes/1_player_2_player_sceen.tscn")


func _on_exit_pressed() -> void:
	confirmation_dialog.popup_centered()
	


func _on_confirmation_dialog_confirmed() -> void:
	get_tree().quit()


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_screen.tscn")
