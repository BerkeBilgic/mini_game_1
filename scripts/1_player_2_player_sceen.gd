extends Control
@onready var _1_player: Button = $"1 player"
@onready var _2_player: Button = $"2 player"



func _ready() -> void:
	pass 

func _process(delta: float) -> void:
	pass


func _on_2_player_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_node.tscn")
	MusicManager.stop()
