extends Control
@onready var classic_mode: Button = $VBoxContainer/classic
@onready var time_mode: Button = $VBoxContainer/time
@onready var set_mode: Button = $VBoxContainer/set


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_classic_pressed() -> void:
	MusicManager.button_click_sound()


func _on_time_pressed() -> void:
	MusicManager.button_click_sound()


func _on_set_pressed() -> void:
	MusicManager.button_click_sound()
	
	
	


func _on_back_pressed() -> void:
	MusicManager.button_click_sound()
