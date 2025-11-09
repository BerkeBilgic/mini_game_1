extends BaseMode

const red_color=Color(1,0.1,0.1,1)
var _game


func _process(delta: float) -> void:
	paint(_game)


func enter(game:Node2D):
	super.enter(game)
	_game=game

func exit():
	GlobalVars.hot_potato_counter=10	
	clean_paint(_game)



func paint(game):
	if GlobalVars.last_touch==0:
		clean_paint(game)
		game.paddle.modulate=red_color
		
	elif GlobalVars.last_touch==1:
		clean_paint(game)
		game.paddle_2.modulate=red_color	
	
	elif GlobalVars.last_touch==null:
		clean_paint(game)
		game.ball.modulate=red_color

func clean_paint(game):
	game.ball.modulate=Color.WHITE #white ile eski modulate etkisi sıfırlanır
	game.paddle.modulate=Color.WHITE
	game.paddle_2.modulate=Color.WHITE
	
