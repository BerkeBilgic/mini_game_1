extends CanvasLayer


@onready var button_click: AudioStreamPlayer2D = $button_click
@onready var confirmation_dialog: ConfirmationDialog = $ConfirmationDialog


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MusicManager.scene_changed(self)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("1_player_2_player")
	#get_tree().change_scene_to_file("res://scenes/1_player_2_player_sceen.tscn")

func _on_exit_pressed() -> void:
	MusicManager.button_click_sound()
	confirmation_dialog.popup_centered()
	


func _on_confirmation_dialog_confirmed() -> void:
	get_tree().quit()


func _on_settings_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("Settings")
	#get_tree().change_scene_to_file("res://scenes/settings_screen.tscn")
	
