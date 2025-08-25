extends Control
@onready var resume: Button = $Panel/resume
@onready var restart: Button = $Panel/restart
@onready var exit: Button = $Panel/exit



func _ready() -> void:
	resume.pressed.connect(on_resume_pressed)
	restart.pressed.connect(on_restart_pressed)
	exit.pressed.connect(on_exit_pressed)


func on_resume_pressed():
	MusicManager.button_click_sound()
	
	get_tree().paused=false
	visible=false

func on_restart_pressed():
	MusicManager.button_click_sound()
	
	get_tree().paused=false
	get_tree().reload_current_scene()
	GlobalVars.global_counter=0
	
func on_exit_pressed():
	MusicManager.button_click_sound()
	
	get_tree().paused=false
	SceneRouter.goto("Main_menu")
	#get_tree().change_scene_to_file("res://scenes/menu.tscn")
	GlobalVars.global_counter=0
