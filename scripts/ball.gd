extends CharacterBody2D

@onready var tile_map: TileMapLayer = $"../TileMapLayer"
@onready var edges: TileMapLayer = $"../edges"


const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _ready() -> void:
	
	velocity.y=150  

func _physics_process(delta: float) -> void:
	if velocity.length() < 10:
		velocity = velocity.normalized() * 300  # top sıkışınca hız sıfırlanmasın diye

		
	# Add the gravity.
	#if not is_on_floor():
	#	velocity += get_gravity() * delta
		
	var collision = move_and_collide(velocity * delta)
	var collision_counter=0
	
	if collision:
		collision_counter+=1
		var collider = collision.get_collider()
		
		if collider.name=="edges":
			print("engele çarptı")
			collision_counter+=1
			velocity = velocity.bounce(collision.get_normal())
			move_and_slide()
			"""
			var world_pos = collision.get_position()
			var tile_pos = tile_map.local_to_map(world_pos)
			var id = tile_map.get_cell_source_id(tile_pos)
			print(world_pos,tile_pos,id)
			"""
			
				
		
		if collider.name== "TileMapLayer":
			
			print("duvara çarptı")
			collision_counter+=1
			
			var world_pos = collision.get_position()
			var tile_pos = tile_map.local_to_map(world_pos)
			var id = tile_map.get_cell_source_id(tile_pos)
			print(world_pos,tile_pos,id)
			
			if id==1:
				velocity = velocity.bounce(collision.get_normal())
				move_and_slide()
				
		if collider.name == "Paddle":
			
			print("Çarpışma oldu")
			collision_counter+=1
			velocity.y = -abs(velocity.y)  # Yukarı seker
			
			var paddle_width=128 
			
			var relative_x=(position.x-collider.position.x)/(paddle_width/2.0)
			print(round(paddle_width),round(position.x),round(collider.position.x))
			
			var direction=Vector2(relative_x*0.8,-1).normalized() #normalize ediyoruz çünkü bize sadece yön lazım
			velocity=direction*SPEED
			
		else:
			velocity = velocity.bounce(collision.get_normal())
			move_and_slide()

	
