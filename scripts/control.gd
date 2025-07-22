extends CanvasLayer

@onready var game_over_label: Label = $Game_over_label
@onready var retry_button: Button = $retry_button
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D


signal retry_pressed

# Called when the node enters the scene tree for the first time.
func _ready():
	retry_button.pressed.connect(_on_retry_pressed) 
	visible=false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_retry_pressed():
	audio_player.play()
	retry_pressed.emit() #emit ile bu sinyale sahip her şey tetiklenir
	
func show_ui(winner_text:String):
	game_over_label.text = "Game Over\n" + winner_text
	visible =true	
