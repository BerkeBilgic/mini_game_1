extends Control
@onready var classic_mode: Button = $VBoxContainer/classic
@onready var time_mode: Button = $VBoxContainer/time
@onready var set_mode: Button = $VBoxContainer/set
@onready var mods: Button = $VBoxContainer/mods


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_classic_pressed() -> void:
	MusicManager.button_click_sound()
	GameConfig.mode=GameConfig.MODE.Classic_mode
	GameModeManager.set_mode(GameConfig.MODE.Classic_mode)
	SceneRouter.goto("Game_node")

func _on_time_pressed() -> void:
	MusicManager.button_click_sound()
	GameConfig.mode=GameConfig.MODE.Time_mode
	GameModeManager.set_mode(GameConfig.MODE.Time_mode)
	SceneRouter.goto("Game_node")

func _on_set_pressed() -> void:
	MusicManager.button_click_sound()
	GameConfig.mode=GameConfig.MODE.Set_mode
	GameModeManager.set_mode(GameConfig.MODE.Set_mode)
	SceneRouter.goto("Game_node")
	


func _on_back_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("1_player_2_player")


func _on_mods_pressed() -> void:
	MusicManager.button_click_sound()
	SceneRouter.goto("Mods")
