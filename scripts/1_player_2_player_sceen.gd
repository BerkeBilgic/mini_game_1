extends Control


@onready var _1_player: Button = $"VBoxContainer/1 player"
@onready var _2_player: Button = $"VBoxContainer/2 player"
@onready var back: Button = $VBoxContainer/back


func _ready() -> void:
	MusicManager.scene_changed(self)

func _process(delta: float) -> void:
	pass


func _on_2_player_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("Mode_select")
	#get_tree().change_scene_to_file("res://scenes/game_node.tscn")
	


func _on_back_pressed() -> void:
	MusicManager.button_click_sound()
	get_tree().change_scene_to_file("res://scenes/ball_game.tscn")
	
