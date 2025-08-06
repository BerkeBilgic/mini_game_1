extends CharacterBody2D


const SPEED = 350.0
var fixed_y;

func _ready() -> void:
	fixed_y=position.y

func _physics_process(delta: float) -> void:
	
	velocity.y=0
	var direction := Input.get_axis("ui_a", "ui_d")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	position.y=fixed_y
