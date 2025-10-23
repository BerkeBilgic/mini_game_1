extends Node

var default_mode=GameConfig.MODE.Classic_mode
signal mode_changed(mode:GameConfig.MODE)

func set_mode(mode_name:GameConfig.MODE):
	print("set mode'a girildi")
	GameConfig.mode=mode_name
	
	if default_mode==mode_name:
		return
	else:	
		default_mode=mode_name
		emit_signal("mode_changed",mode_name)


func show_current_mode():
	return default_mode
