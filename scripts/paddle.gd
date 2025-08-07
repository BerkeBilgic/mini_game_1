extends CharacterBody2D


var fixed_y;
var reverse_controls=false
func _ready() -> void:
	fixed_y=position.y

func _physics_process(delta: float) -> void:
	
	
	
	var left_key="ui_left"
	var right_key="ui_right"
	
	if reverse_controls:
		left_key="ui_right"
		right_key="ui_left"
		
	
	velocity.y=0
	var direction := Input.get_axis(left_key, right_key)
	if direction:
		velocity.x = direction * GlobalVars.paddle_speed
	else:
		velocity.x = move_toward(velocity.x, 0, GlobalVars.paddle_speed)

	move_and_slide()
	position.y=fixed_y
