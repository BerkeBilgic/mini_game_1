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
		
		if collider.name == "Paddle":
			print("Çarpışma oldu")
			velocity.y = -abs(velocity.y)  # Yukarı seker
			
			var paddle_width=128 
			
			var relative_x=(position.x-collider.position.x)/(paddle_width/2)
			print(round(paddle_width),round(position.x),round(collider.position.x))
			var direction=Vector2(relative_x,-2).normalized() #normalize ediyoruz çünkü bize sadece yön lazım
			
			velocity=direction*SPEED
			#velocity.x+=relative_x
		else:
			velocity = velocity.bounce(collision.get_normal())
			move_and_slide()

	
