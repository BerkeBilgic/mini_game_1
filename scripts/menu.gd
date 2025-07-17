extends CanvasLayer

@onready var pixel_song: AudioStreamPlayer2D = $AudioStreamPlayer2D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pixel_song.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	pixel_song.stop()
	get_tree().change_scene_to_file("res://scenes/game_node.tscn")
