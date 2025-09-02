extends Control

@onready var score_for_set: SpinBox = $VBoxContainer/HBoxContainer/score_for_set
@onready var set_score_for_win: SpinBox = $VBoxContainer/HBoxContainer2/set_score_for_win
@onready var time_setter: SpinBox = $VBoxContainer/HBoxContainer3/time_setter
@onready var h_slider_for_sound: HSlider = $HSlider_for_sound


@onready var saved_label: Label = $saved_label

var bus_index=AudioServer.get_bus_index("Master")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	score_for_set.value=GameConfig.score_for_set
	set_score_for_win.value=GameConfig.sets_to_win
	time_setter.value=GameConfig.time_s
	
	var current_db=AudioServer.get_bus_volume_db(bus_index)
	h_slider_for_sound.value=db_to_linear(current_db)
	h_slider_for_sound.connect("value_changed",Callable(self,"_on_slider_changed"))
	MusicManager.scene_changed(self)

func _apply_changes():
	GameConfig.score_for_set=int(score_for_set.value)
	GameConfig.sets_to_win=int(set_score_for_win.value)
	GameConfig.time_s=int(time_setter.value)
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if Input.is_action_pressed("ui_accept"):
		_apply_changes()
		print("save alındı")
		saved_label.visible=true
	
		await get_tree().create_timer(1.0).timeout
		saved_label.visible=false
			
		

func _on_save_button_pressed() -> void:
	MusicManager.button_click_sound()
	
	_apply_changes()
	print("save alındı")
	saved_label.visible=true
	
	await get_tree().create_timer(1.0).timeout
	saved_label.visible=false


func _on_back_button_pressed() -> void:
	
	MusicManager.button_click_sound()
	SceneRouter.goto("Main_menu")
	#get_tree().change_scene_to_file("res://scenes/menu.tscn")
	

func _on_slider_changed(value):
	var linear=clamp(value,0.001,10000) #lineer geri loga çevrilecek, eğer lineer 0 olursa
	#log0 döner ki bu tanımsızdır, bunu önlemek için ekleniyor
	var db=linear_to_db(linear)
	AudioServer.set_bus_volume_db(bus_index,db)
