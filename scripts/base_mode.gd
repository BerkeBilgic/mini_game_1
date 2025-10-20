extends Node2D

class_name BaseMode
var game_scene:Node2D

func enter(game:Node2D):
	game_scene=game
	print("BaseMode enter() çağrıldı - override edilmesi gerekiyor")
	
func exit():
	print("BaseMode exit() çağrıldı override edilmeli!!")	
