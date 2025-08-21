extends Node2D

func _ready() -> void:
	
	var menu_scene=preload("res://scenes/menu.tscn")
	var menu_instance=menu_scene.instantiate()
	add_child(menu_instance)
