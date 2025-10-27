extends BaseMode


func enter(game:Node2D):
	super.enter(game)
	_init_classic_mode(game)
	
func exit():
	pass	

func _init_classic_mode(game:Node2D) -> void:
	print("klasik mod çalışıyor")
	game.set_score_1.visible=false
	game.set_score_2.visible=false
	game.timer_for_time_mode.visible=false
