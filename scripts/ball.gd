extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	
	
	#if position.y>300:
	#	set_physics_process(false)
		
		
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	var collision = move_and_collide(velocity * delta)
	
	if collision:
		var collider = collision.get_collider()
		if collider.name == "paddle":
			velocity.y = -abs(velocity.y)  # Yukarı seker
		else:
			velocity = velocity.bounce(collision.get_normal())

	
