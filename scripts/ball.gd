extends CharacterBody2D

#@onready var tile_map: TileMapLayer = $"../TileMapLayer"
@onready var bouncing_sound: AudioStreamPlayer2D = $bouncing_sound
@onready var tile_map: TileMapLayer = $"../TileMapLayer"


var SPEED = 300.0
var previous_speed = SPEED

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
	
	velocity.y=150  

func _physics_process(delta: float) -> void:
	
	
	if velocity.length() < 20:
		velocity = velocity.normalized() * 300  # top sıkışınca hız sıfırlanmasın diye
		position += Vector2(randf_range(-2, 2), randf_range(-2, 2)) # hafif oynat
		velocity = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * SPEED
		
	ensure_valid_angle()
		
		
	var collision = move_and_collide(velocity * delta)
	
	
	if collision:
		speed_booster()
		velocity = velocity.normalized() * SPEED
		bouncing_sound.play()
		GlobalVars.counter+=1
		
		var collider = collision.get_collider()
		print(collider.name)
		
		if collider.name== "TileMapLayer":
			
			print("duvara çarptı ",SPEED)
			GlobalVars.counter+=1
			
			
			var world_pos = collision.get_position()
			var tile_pos = tile_map.local_to_map(world_pos)
			var id = tile_map.get_cell_source_id(tile_pos)
			print(world_pos,tile_pos,id)
			
				
		if collider.name == "Paddle":
			
			print("Çarpışma oldu ")
			GlobalVars.counter+=1
			velocity.y = -abs(velocity.y)  # Yukarı seker
			
			var paddle_width=128 
			
			var relative_x=(position.x-collider.position.x)/(paddle_width/2.0)
			print(round(paddle_width),round(position.x),round(collider.position.x))
			print(SPEED)
			var direction=Vector2(relative_x*0.8,-1).normalized() #normalize ediyoruz çünkü bize sadece yön lazım
			velocity=direction*SPEED
			
		else:
			velocity = velocity.bounce(collision.get_normal())
		#move_and_slide()
		
