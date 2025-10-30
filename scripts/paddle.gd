extends CharacterBody2D


var fixed_y
var reverse_controls=false
var speed=GlobalVars.paddle_speed
@onready var speed_mode: Node2D = $speed_mode
@onready var multi_ball_mode: Node2D = $multi_ball_mode

func _ready() -> void:
	fixed_y=position.y
	speed=GlobalVars.paddle_speed
	
	speed_mode.speed_params_changed.connect(_on_speed_params_changed)
	multi_ball_mode.speed_params_changed.connect(_on_speed_params_changed)
	
func _physics_process(delta: float) -> void:
	
	
	var left_key="ui_left"
	var right_key="ui_right"
	
	if reverse_controls:
		left_key="ui_right"
		right_key="ui_left"
		
	
	velocity.y=0
	var direction := Input.get_axis(left_key, right_key)
	if direction:
		velocity.x = direction *speed #GlobalVars.paddle_speed
	else:
		velocity.x = move_toward(velocity.x, 0,speed)

	move_and_slide()
	position.y=fixed_y



func _on_speed_params_changed():
	speed=GlobalVars.paddle_speed
