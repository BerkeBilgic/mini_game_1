extends CanvasLayer

@onready var time_label: Label = $time_label
@onready var timer: Timer = $Timer

var elapsed_time=0

func _ready() -> void:
	time_label.text=str(elapsed_time)
	timer.start()
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	elapsed_time+=1
	time_label.text=str(elapsed_time," s")
	

func reset_time():
	elapsed_time=0
	time_label.text=str(elapsed_time," s")
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if elapsed_time>GlobalVars.longest_turn:
		GlobalVars.longest_turn=elapsed_time
	
	if GlobalVars.game_over:
		timer.stop()	
