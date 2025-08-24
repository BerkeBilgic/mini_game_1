extends Control
@onready var score_for_set: SpinBox = $HBoxContainer/score_for_set
@onready var set_score_for_win: SpinBox = $HBoxContainer2/set_score_for_win
@onready var saved_label: Label = $saved_label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	score_for_set.value=GlobalVars.score_for_set
	set_score_for_win.value=GlobalVars.score_for_win
	
	MusicManager.scene_changed(self)

func _apply_changes():
	GlobalVars.score_for_set=int(score_for_set.value)
	GlobalVars.score_for_win=int(set_score_for_win.value)
	
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_save_button_pressed() -> void:
	MusicManager.button_click_sound()
	
	_apply_changes()
	print("save alındı")
	saved_label.visible=true
	
	await get_tree().create_timer(1.0).timeout
	saved_label.visible=false


func _on_back_button_pressed() -> void:
	
	MusicManager.button_click_sound()
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
	
