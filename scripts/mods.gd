extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.




func _on_back_button_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("Mode_select")
