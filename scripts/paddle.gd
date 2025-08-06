extends CharacterBody2D


var fixed_y;
func _ready() -> void:
	fixed_y=position.y

func _physics_process(delta: float) -> void:
	
	velocity.y=0
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * GlobalVars.paddle_speed
	else:
		velocity.x = move_toward(velocity.x, 0, GlobalVars.paddle_speed)

	move_and_slide()
	position.y=fixed_y
