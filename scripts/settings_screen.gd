extends Control


const COLOR_ACTIVE=Color("#DCDCDC")
const COLOR_PASSIVE=Color("#293133")
const STYLEBOX_TYPE="normal"



@onready var score_for_set: SpinBox = $VBoxContainer/HBoxContainer/score_for_set
@onready var set_score_for_win: SpinBox = $VBoxContainer/HBoxContainer2/set_score_for_win
@onready var time_setter: SpinBox = $VBoxContainer/HBoxContainer3/time_setter
@onready var h_slider_for_sound: HSlider = $HSlider_for_sound

@onready var button: Button = $Panel/Button
@onready var button_2: Button = $Panel/Button2
@onready var button_3: Button = $Panel/Button3
@onready var button_4: Button = $Panel/Button4
@onready var button_5: Button = $Panel/Button5
@onready var button_6: Button = $Panel/Button6
@onready var button_7: Button = $Panel/Button7
@onready var button_8: Button = $Panel/Button8
@onready var button_9: Button = $Panel/Button9
@onready var button_10: Button = $Panel/Button10
@onready var random_button: Button = $Panel/random_button


@onready var panel: Panel = $Panel




@onready var saved_label: Label = $saved_label



#@onready var button_arrays=Array[button,button_2,button_3,button_4,button_5,button_6,button_7,button_8,button_9]
var describer_panel
var bus_index=AudioServer.get_bus_index("Master")
var is_random_pressed=false
# Called when the node enters the scene tree for the first time.

func update_button_style(target_button:Button, color: Color):
	if not target_button is Button:
		print("UPDATE BUTTON FONKSİYONUNA BUTON OLMAYAN INPUT GİRİLDİ")
		return
		
	var style_box=StyleBoxFlat
	var current_style = target_button.get_theme_stylebox(STYLEBOX_TYPE)
	if get_theme_stylebox(STYLEBOX_TYPE) is StyleBoxFlat:
		style_box = target_button.get_theme_stylebox(STYLEBOX_TYPE).duplicate() as StyleBoxFlat
		
	else:
		style_box=StyleBoxFlat.new()
		
	style_box.bg_color=color
	target_button.add_theme_stylebox_override(STYLEBOX_TYPE, style_box)
	



func power_up_describer(button_node:Button,description:String):
	describer_panel=Panel.new()
	
	#panel.size=Vector2(50,100)
	var describer=Label.new()
	describer.text=description
	#describer.visible=false #oyuncu mouse'unu getirdiğinde gözükecek
	
	describer_panel.add_child(describer)
	
	var label_size=describer.get_minimum_size()
	var padding=Vector2(20,20)
	describer_panel.size=label_size+padding
	
	# aşağıdaki kod ile panel, butonun üstünde olur, panel y'si buton boyu kadar yukarıda
	describer_panel.global_position = button_node.global_position - Vector2(0, describer_panel.size.y)
	describer.position=Vector2(10,10)
	add_child(describer_panel)


func _ready() -> void:
	random_button.custom_minimum_size=Vector2(30,15)
	random_button.text="random"
	
	var button_arrays:Array[Node]=panel.get_children().filter(func(child): return child is Button)
	
	var active_arrays:Array[bool]=[GlobalVars.speed_power_up_active,GlobalVars.direction_power_up_active,
	GlobalVars.reverse_dir_power_up_active,GlobalVars.slow_power_up_active,GlobalVars.speed_paddle_power_up_active,
	GlobalVars.big_ball_power_up_active,GlobalVars.two_x_power_up_active,
	GlobalVars.multiball_power_up_active,GlobalVars.shrink_power_up_active,false,false] #sondaki false boyut tutsun diye var
	
	for i in range(len(button_arrays)):
		var color=COLOR_ACTIVE if active_arrays[i] else COLOR_PASSIVE
		update_button_style(button_arrays[i],color)
	
	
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



func _on_random_button_pressed() -> void:
	var any_activated=false
	var button_array:Array=[button,button_2,button_3,button_4,button_5,
button_6,button_7,button_8,button_9,button_10]
	
	for btn in button_array:
		if is_random_pressed: #daha önce random seçildiyse ilk hepsini temizle sonra tekrar seç
			update_button_style(btn,COLOR_PASSIVE)
			GlobalVars.power_up_scenes.clear()
			GlobalVars.is_active_power_up_list.fill(false)
		var random=randi_range(0,1)
		if random==1:
			any_activated=true
			btn.emit_signal("pressed")
	
	if not any_activated: #hiçbirinin seçilmediği durum	için bir tane seçelim	
		var random_idx=randi_range(0,len(button_array)-1)
		var new_random_selected_btn=button_array[random_idx]
		new_random_selected_btn.emit_signal("pressed")

func _on_button_pressed() -> void:
 	# speed power up
	GlobalVars.speed_power_up_active=!GlobalVars.speed_power_up_active #true ise false, false ise true
	
	if GlobalVars.speed_power_up_active:
		update_button_style(button,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/speed_power_up.tscn")
		GlobalVars.is_active_power_up_list[0]=true
		var tik_gorseli: TextureRect = get_node("Panel/Button/TextureRect")
		tik_gorseli.visible=true
		await get_tree().create_timer(1.5).timeout
		tik_gorseli.visible=false
	else:
		update_button_style(button,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/speed_power_up.tscn")
		GlobalVars.is_active_power_up_list[0]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)	


func _on_button_2_pressed() -> void:
	#direction power up
	
	GlobalVars.direction_power_up_active=!GlobalVars.direction_power_up_active
	if GlobalVars.direction_power_up_active:
		update_button_style(button_2,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/direction_power_up.tscn")
		GlobalVars.is_active_power_up_list[1]=true
		var tick_img:TextureRect=get_node("Panel/Button2/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_2,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/direction_power_up.tscn")	
		GlobalVars.is_active_power_up_list[1]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)

func _on_button_3_pressed() -> void:
	#reverse dir
	GlobalVars.reverse_dir_power_up_active=!GlobalVars.reverse_dir_power_up_active
	if GlobalVars.reverse_dir_power_up_active:
		update_button_style(button_3,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/reverse_dir_for_paddle.tscn")
		GlobalVars.is_active_power_up_list[2]=true
		var tick_img:TextureRect=get_node("Panel/Button3/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
		
	else:
		update_button_style(button_3,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/reverse_dir_for_paddle.tscn")	
		GlobalVars.is_active_power_up_list[2]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)

func _on_button_4_pressed() -> void:
	 # slow power up
	GlobalVars.slow_power_up_active=!GlobalVars.slow_power_up_active
	
	if GlobalVars.slow_power_up_active:
		update_button_style(button_4,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/slow_power_up.tscn")
		GlobalVars.is_active_power_up_list[3]=true
		var tick_img:TextureRect=get_node("Panel/Button4/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:		
		update_button_style(button_4,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/slow_power_up.tscn")
		GlobalVars.is_active_power_up_list[3]=false	
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)

func _on_button_5_pressed() -> void:
	# speed paddle power up
	GlobalVars.speed_paddle_power_up_active=!GlobalVars.speed_paddle_power_up_active
	
	if GlobalVars.speed_paddle_power_up_active:
		update_button_style(button_5,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/speed_paddle_power_up.tscn")
		GlobalVars.is_active_power_up_list[4]=true
		var tick_img:TextureRect=get_node("Panel/Button5/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_5,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/speed_paddle_power_up.tscn")
		GlobalVars.is_active_power_up_list[4]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)
		


func _on_button_6_pressed() -> void:
	# multiball power up
	GlobalVars.multiball_power_up_active=!GlobalVars.multiball_power_up_active
	
	if GlobalVars.multiball_power_up_active:
		update_button_style(button_6,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/ball_spawner_power_up.tscn")
		GlobalVars.is_active_power_up_list[5]=true
		var tick_img:TextureRect=get_node("Panel/Button6/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_6,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/ball_spawner_power_up.tscn")
		GlobalVars.is_active_power_up_list[5]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)



func _on_button_7_pressed()->void:
	#2x puan
	GlobalVars.two_x_power_up_active=!GlobalVars.two_x_power_up_active
	
	if GlobalVars.two_x_power_up_active:
		update_button_style(button_7,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/2x_point_power_up.tscn")
		GlobalVars.is_active_power_up_list[6]=true
		var tick_img:TextureRect=get_node("Panel/Button7/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_7,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/2x_point_power_up.tscn")
		GlobalVars.power_up_scenes.remove_at(idx_num)
		GlobalVars.is_active_power_up_list[6]=false
		print(GlobalVars.power_up_scenes)





func _on_button_8_pressed() -> void:
	#big ball power up
	GlobalVars.big_ball_power_up_active=!GlobalVars.big_ball_power_up_active
	
	if GlobalVars.big_ball_power_up_active:
		update_button_style(button_8,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/giant_ball_power_up.tscn")
		GlobalVars.is_active_power_up_list[7]=true
		var tick_img:TextureRect=get_node("Panel/Button8/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_8,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/giant_ball_power_up.tscn")
		GlobalVars.power_up_scenes.remove_at(idx_num)
		GlobalVars.is_active_power_up_list[7]=false
		print(GlobalVars.power_up_scenes)
	


func _on_button_9_pressed() -> void:
	#time increaser için
	GlobalVars.time_increaser_power_up_active=!GlobalVars.time_increaser_power_up_active
	
	if GlobalVars.time_increaser_power_up_active:
		update_button_style(button_9,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/time_increaser_power_up.tscn")
		GlobalVars.is_active_power_up_list[8]=true
		var tick_img:TextureRect=get_node("Panel/Button9/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_9,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/time_increaser_power_up.tscn")
		GlobalVars.is_active_power_up_list[8]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)	



func _on_button_10_pressed() -> void:
	GlobalVars.shrink_power_up_active=!GlobalVars.shrink_power_up_active
	
	if GlobalVars.time_increaser_power_up_active:
		update_button_style(button_10,COLOR_ACTIVE)
		GlobalVars.power_up_scenes.append("res://scenes/shrink_power_up.tscn")
		GlobalVars.is_active_power_up_list[9]=true
		var tick_img:TextureRect=get_node("Panel/Button10/TextureRect")
		tick_img.visible=true
		await get_tree().create_timer(1.5).timeout
		tick_img.visible=false
		print(GlobalVars.power_up_scenes)
		
	else:
		update_button_style(button_10,COLOR_PASSIVE)
		var idx_num=GlobalVars.power_up_scenes.find("res://scenes/shrink_power_up.tscn")
		GlobalVars.is_active_power_up_list[9]=false
		GlobalVars.power_up_scenes.remove_at(idx_num)
		print(GlobalVars.power_up_scenes)
	
	
	

func _on_button_mouse_entered() -> void:
	 # speed power up için
	power_up_describer(button,"Ball gets faster for a short time")


func _on_button_mouse_exited() -> void:
	describer_panel.visible=false


func _on_button_2_mouse_entered() -> void:
	# direction power up için
	power_up_describer(button_2,"Direction of ball suddenly changes!")


func _on_button_2_mouse_exited() -> void:
	describer_panel.visible=false


func _on_button_3_mouse_entered() -> void:
	 #reverse direction power up için
	power_up_describer(button_3,"Something is wrong, I can feel it!")


func _on_button_3_mouse_exited() -> void:
	describer_panel.visible=false


func _on_button_4_mouse_entered() -> void:
	#slow power up
	power_up_describer(button_4,"Opponent's paddle will be slow down!")
	


func _on_button_4_mouse_exited() -> void:
	describer_panel.visible=false


func _on_button_5_mouse_entered() -> void:
	 # speed paddle power up
	power_up_describer(button_5,"Your paddle is now way too fast!")


func _on_button_5_mouse_exited() -> void:
	describer_panel.visible=false
	
func _on_button_6_mouse_entered() -> void:
	power_up_describer(button_6,"Double the chaos, triple the fun\nunleash more balls!")	
	
func _on_button_6_mouse_exited() -> void:
	describer_panel.visible=false	
	
func _on_button_7_mouse_entered()->void:	
	power_up_describer(button_7,"Every point you score is now worth two. Make it count!")
	
	
func _on_button_7_mouse_exited()->void:	
	describer_panel.visible=false
	
	
func _on_button_8_mouse_entered()->void:
	power_up_describer(button_8,"You can make the ball HUGEE!")	
	

func _on_button_8_mouse_exited() -> void:
	describer_panel.visible=false


func _on_button_9_mouse_entered() -> void:
	power_up_describer(button_9,"It gives you 5 more seconds to beat\nyour opponent.Only usable in time mode")


func _on_button_9_mouse_exited() -> void:
	describer_panel.visible=false
	
	

func _on_button_10_mouse_entered() -> void:
	power_up_describer(button_10,"Oops, opponent has a huge(?) problem")


func _on_button_10_mouse_exited() -> void:
	describer_panel.visible=false
