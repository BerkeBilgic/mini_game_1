extends BaseMode

var _game:Node2D

func enter(game:Node2D):
	_game=game
	super.enter(game)
	_init_set_mode(game)
	
func exit():
	_game.set_score_1.visible=false
	_game.set_score_2.visible=false

func _init_set_mode(game:Node2D)->void:
	print("Set modu çalışıyor")
	game.set_score_1.visible=true
	game.set_score_2.visible=true
	game.timer_for_time_mode.visible=false
