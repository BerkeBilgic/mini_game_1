extends CharacterBody2D

#@onready var tile_map: TileMapLayer = $"../TileMapLayer"
@onready var bouncing_sound: AudioStreamPlayer2D = $bouncing_sound
@onready var tile_map: TileMapLayer = $"../TileMapLayer"
signal collision_happened
#signal scored(to_player) # to_player=1 ise 1. oyuncu (aşağıdaki)

var SPEED = 500.0
var previous_speed = SPEED

func apply_direction_power_up():
	var random_x_direction=randf_range(-0.8,0.8)
	var random_y_direction=randf_range(-0.8,0.8)
	
	var direction=Vector2(random_x_direction,random_y_direction).normalized()	
	velocity=direction*SPEED
	

func apply_speed_boost(factor: float,duration_time:float):
	previous_speed=SPEED
	var timer=Timer.new()
	timer.wait_time=duration_time
	timer.one_shot=true
	timer.timeout.connect(Callable(self,"_on_speed_boost_timeout"))
	add_child(timer)
	timer.start()
	
	SPEED *= factor
	velocity = velocity.normalized() * SPEED
	
func _on_speed_boost_timeout():
	SPEED = previous_speed
	velocity = velocity.normalized() * SPEED
	print("Speed reset to normal:", SPEED)	

func speed_booster():
	SPEED+=5
	

func ensure_valid_angle():
	var min_angle=50
	if abs(velocity.y)<min_angle:
		velocity.y=sign(velocity.y)*min_angle
		

func _ready() -> void:
	add_to_group("Ball")
	velocity.y=250  

func _physics_process(delta: float) -> void:
	
	
	if velocity.length() < 20:
		velocity = velocity.normalized() * 300  # top sıkışınca hız sıfırlanmasın diye
		position += Vector2(randf_range(-2, 2), randf_range(-2, 2)) # hafif oynat
		velocity = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * SPEED
		
	ensure_valid_angle()
		
		
	var collision = move_and_collide(velocity * delta)
	
	
	if collision:
		speed_booster()
		emit_signal("collision_happened")
		
		velocity = velocity.normalized() * SPEED
		bouncing_sound.play()
		
		GlobalVars.global_counter+=1
		
		var collider = collision.get_collider()
		print(collider.name)
		
		
		#var relative_x=(position.x-collider.position.x)/(collider.width/2.0)
		#var direction=Vector2(relative_x*0.8,-1).normalized() #normalize ediyoruz çünkü bize sadece yön lazım
		#velocity=direction*SPEED
		
		if collider.name== "TileMapLayer":
			
			print("duvara çarptı ",SPEED)
			
			var world_pos = collision.get_position()
			var tile_pos = tile_map.local_to_map(world_pos)
			var id = tile_map.get_cell_source_id(tile_pos)
			print(world_pos,tile_pos,id)
			
				
		if collider.name == "Paddle":
			GlobalVars.last_touch=0
			print("Çarpışma oldu ",collider.name)
			velocity.y = -abs(velocity.y)  # Yukarı seker
			
			var paddle_width=128 
			
			var relative_x=(global_position.x-collider.global_position.x)/(paddle_width/2.0)
			relative_x=clamp(relative_x,-1.0,1.0)
			print("global position: ",global_position.x," collider pos: ",collider.global_position.x,
			"relative x: ",relative_x)
			var direction=Vector2(relative_x*0.8,-1).normalized() #normalize ediyoruz çünkü bize sadece yön lazım
			velocity=direction*SPEED
			
	
		elif collider.name=="paddle2":
			print("Çarpışma oldu ",collider.name)
			GlobalVars.last_touch=1
		
			velocity.y = abs(velocity.y)  # aşağı seker
			
			var paddle_width=128 
			
			var relative_x=(global_position.x-collider.global_position.x)/(paddle_width/2.0)
			relative_x=clamp(relative_x,-1.0,1.0)
			print("global position: ",global_position.x," collider pos: ",collider.global_position.x,
			"relative x: ",relative_x)
			
			var direction=Vector2(relative_x*0.8,1).normalized() #normalize ediyoruz çünkü bize sadece yön lazım
			velocity=direction*SPEED
		
			
		else:
			velocity = velocity.bounce(collision.get_normal())
		#move_and_slide()

"""		
func check_bounds():
	if global_position.y>400:
		emit_signal("scored",2)
	elif global_position.y<-830:
		emit_signal("scored",1)	
"""
