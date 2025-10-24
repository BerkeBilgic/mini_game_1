extends BaseMode

var settings_node="res://scenes/settings_screen.tscn"
signal scored_in_sudden_death_mode(to_player:int)

func _ready() -> void:
	print("SuddenDeath _ready")
	sudden_death_effect()

func enter(game:Node2D):
	check_score_sudden_death(game,game.ball)
	print("sudden death enter başı")
	super.enter(game) #BaseMode'dan miras almak için kullanılır
	sudden_death_effect()
	GameConfig.score_for_set=1
	print("sudden death enter sonu")


func exit():
	GameConfig.score_for_set=settings_node.score_for_set.value
	
func sudden_death_effect():
	MusicManager.sudden_death_sfx()
	print("sudden death efekt çağrıldı")
	var sudden_death_label=Label.new()
	var hud = get_tree().get_first_node_in_group("ui_root")
	
	sudden_death_label.text="SUDDEN DEATH"
	sudden_death_label.add_theme_color_override("font_color",Color.DARK_RED) #yazının rengi
	sudden_death_label.add_theme_font_size_override("font_size",30)
	
	sudden_death_label.add_theme_color_override("font_outline_color",Color.html("#FFD700")) #yazının kenarındaki renk
	sudden_death_label.add_theme_constant_override("outline_size",8)
	
	sudden_death_label.add_theme_color_override("font_shadow_color",Color.BLACK) #gölge rengi
	sudden_death_label.add_theme_constant_override("shadow_outline_size",4)
	
	sudden_death_label.set_as_top_level(true)
	hud.add_child(sudden_death_label)
	
	sudden_death_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL # genişle/ortala
	#sudden_death_label.position=Vector2(get_viewport_rect().size.x/2,30)
	
	sudden_death_label.visible=true
	
	sudden_death_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sudden_death_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	sudden_death_label.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	sudden_death_label.offset_left=0
	sudden_death_label.offset_right=0
	sudden_death_label.offset_top=20
	
	"""
	sudden_death_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	await get_tree().process_frame        # size hesaplansın
	sudden_death_label.pivot_offset = sudden_death_label.size * 0.5     # gerçek ortadan hizala
	sudden_death_label.position = Vector2(get_viewport_rect().size.x * 0.5, 24)
	"""
	
	sudden_death_label.modulate.a=0
	var tw=create_tween()
	tw.tween_property(sudden_death_label,"modulate:a",1.0,0.5)
	await get_tree().create_timer(2.0).timeout
	tw=create_tween()
	tw.tween_property(sudden_death_label,"modulate:a",0,0.5)
	await tw.finished
	
	sudden_death_label.queue_free()
	#sudden_death_label.queue_free()
	
func check_score_sudden_death(game_node,ball):
	if game_node.score_locked:
		return
	
	if ball.position.y>400:
		print("check score sudden death if else girildi")
		game_node.score_array.append(2)
		emit_signal("scored_in_sudden_death_mode",2) # on_scored_in_sudden_deathte game over func olmalı
		GlobalVars.prev_score=2
		game_node.score_locked=true
		return
			
	elif ball.position.y<-830:
		print("check score sudden death if else girildi")
		game_node.score_array.append(1)		
		emit_signal("scored_in_sudden_death_mode",1)	
		GlobalVars.prev_score=1
		game_node.score_locked=true
		return		
