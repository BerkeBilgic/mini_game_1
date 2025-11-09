extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.




func _on_back_button_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("Mode_select")


func _on_sudden_death_pressed() -> void:
	print("on_sudden_death_pressed çalıştı")
	GameModeManager.set_mode(GameConfig.MODE.Sudden_death_mode)
	SceneRouter.goto("Game_node")
	


func _on_speed_mode_pressed() -> void:
	print("_on_speed_mode_pressed_çalıştıı")
	GameModeManager.set_mode(GameConfig.MODE.Speed_mode)
	SceneRouter.goto("Game_node")


func _on_multiball_mode_pressed() -> void:
	print("_on_multiball_pressed çalıştı")
	GameModeManager.set_mode(GameConfig.MODE.Multi_balls)
	SceneRouter.goto("Game_node")


func _on_giant_ball_mode_pressed() -> void:
	print("giant ball pressed çalıştı")
	GameModeManager.set_mode(GameConfig.MODE.Giant_ball)
	SceneRouter.goto("Game_node")


func _on_hot_potato_mode_pressed() -> void:
	print("hot potato pressed çalıştı")
	GameModeManager.set_mode(GameConfig.MODE.Hot_potato)
	SceneRouter.goto("Game_node")
