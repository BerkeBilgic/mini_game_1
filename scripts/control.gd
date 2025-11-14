extends Control

var control_var=1

@onready var game_over_label: Label = $Game_over_label
@onready var retry_button: Button = $retry_button
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var exit_button: Button = $exit_button
@onready var panel: Panel = $Panel
"""
@onready var winner_label=$Panel/VBoxContainer/winner_label
@onready var score_label=$Panel/VBoxContainer/score_label
@onready var hit_label=$Panel/VBoxContainer/hit_label
@onready var longest_turn_label=$Panel/VBoxContainer/longest_turn_label
@onready var power_up_label=$Panel/VBoxContainer/power_up_label
"""
@onready var labels:Dictionary={"winner_label":$Panel/VBoxContainer/winner_label,"score_label":$Panel/VBoxContainer/score_label,
"hit_label":$Panel/VBoxContainer/hit_label,"longest_turn_label":$Panel/VBoxContainer/longest_turn_label,
"power_up_label":$Panel/VBoxContainer/power_up_label}

signal retry_pressed

# Called when the node enters the scene tree for the first time.
func _ready():
	MusicManager.scene_changed(self)
	retry_button.pressed.connect(_on_retry_pressed) 
	visible=false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#if GlobalVars.game_over:
	#	panel.text=str("winner: ",GlobalVars.winner,"\n","total score: ",str(GlobalVars.p1_score),"-",
	#	str(GlobalVars.p2_score),"\n","total hit: ",str(GlobalVars.global_counter),"\n","longest turn: ",
	#	str(GlobalVars.longest_turn),"s\n","power ups taken: ",str(GlobalVars.power_ups_taken))
	if GlobalVars.game_over and control_var==1:
		labels["winner_label"].text+=str(GlobalVars.winner)
		labels["score_label"].text+=str(str(GlobalVars.p1_score),"-",str(GlobalVars.p2_score))
		labels["hit_label"].text+=str(GlobalVars.global_counter)
		labels["longest_turn_label"].text+=str(GlobalVars.longest_turn)
		labels["power_up_label"].text+=str(GlobalVars.power_ups_taken)
		control_var+=1
		
		
func _on_retry_pressed():
	
	var mini_timer=Timer.new()
	mini_timer.wait_time=0.6
	mini_timer.one_shot=true
	mini_timer.autostart=false
	add_child(mini_timer)
	control_var=1
	audio_player.play()
	
	mini_timer.connect("timeout", Callable(self, "_on_timer_timeout"))
	mini_timer.start()
	
	#retry_pressed.emit() #emit ile bu sinyale sahip her şey tetiklenir
	
func show_ui(winner_text:String):
	game_over_label.text = "Game Over\n"
	visible =true	
	
func _on_timer_timeout():
	retry_pressed.emit() #emit ile bu sinyale sahip her şey tetiklenir
		


func _on_exit_button_pressed() -> void:
	SceneRouter.goto("Main_menu")
	#get_tree().change_scene_to_file("res://scenes/menu.tscn")
	
