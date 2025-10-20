extends BaseMode

var settings_node="res://scenes/settings_screen.tscn"


func _ready() -> void:
	print("SuddenDeath _ready")

func enter(game:Node2D):
	print("sudden death enter başı")
	super.enter(game) #BaseMode'dan miras almak için kullanılır
	GameConfig.score_for_set=1
	print("sudden death enter sonu")


func exit():
	GameConfig.score_for_set=settings_node.score_for_set.value
	
func sudden_death_effect():
	pass #bu fonksiyonda oyun başında sudden death ses efekti ve labelı olacak	
