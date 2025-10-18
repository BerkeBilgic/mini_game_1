extends Node

const ROUTES={"1_player_2_player":"res://scenes/1_player_2_player_sceen.tscn",
"Main_menu":"res://scenes/menu.tscn",
"Settings":"res://scenes/settings_screen.tscn",
"Mode_select":"res://scenes/game_mode_select.tscn",
"Game_node":"res://scenes/game_node.tscn",
"Mods":"res://scenes/mods.tscn"}

func goto(name:String):
	if not ROUTES.has(name):
		push_error("unknown route: ",name)
		
	get_tree().change_scene_to_file(ROUTES[name])	
