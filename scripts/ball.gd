extends CharacterBody2D

#@onready var tile_map: TileMapLayer = $"../TileMapLayer"
@onready var bouncing_sound: AudioStreamPlayer2D = $bouncing_sound
@onready var tile_map: TileMapLayer = $"../TileMapLayer"
@onready var sprite_2d: Sprite2D = $ball2
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var ball: CharacterBody2D = $"."

#var Giant_power_up=preload("res://scenes/giant_ball_power_up.tscn").instantiate()

signal collision_happened
#signal scored(to_player) # to_player=1 ise 1. oyuncu (aşağıdaki)

var SPEED = GlobalVars.ball_speed
var previous_speed = SPEED
var base_radius
var base_scale
var is_giant_active=false
var is_small_active=false
var multiplier=1.5
var new_scale
var new_radius
var giant_ball_stack=0 #eğer birden çok alındıysa giant_ball_stack sayısı kadar büyütülecek
var last_score_local

var active_timers:Array[Timer]=[] #her bir giant ball için ayrı timer depolanacak
var _scale_tween: Tween

var is_currently_giant=false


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
	
	#add_child(Giant_power_up)
	add_to_group("Ball")
	velocity.y=250  
	base_radius=(collision_shape_2d.shape as CircleShape2D).radius
	base_scale=sprite_2d.scale
	
	#Giant_power_up.connect("giant_ball_power_up_collected",Callable(self,"_on_giant_ball_power_up_collected"))
	
func _physics_process(delta: float) -> void:
	GlobalVars.last_scorer=last_score_local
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
		
		if is_currently_giant:
			MusicManager.bouncing_sound_thick()
			
		else:	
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


func _on_giant_ball_power_up_collected(): #5 saniye sürsün 1.5 katına çıksın
	GlobalVars.power_ups_taken+=1
	is_currently_giant=true
	if giant_ball_stack<5:
		giant_ball_stack+=1
		
	print("giant_power_up_collected çalıştı------ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ----")
	
	
	var t=Timer.new()
	t.one_shot=true
	t.wait_time=GlobalVars.giant_ball_wait_time
	add_child(t)
	active_timers.append(t)
	t.timeout.connect(_on_stack_expired.bind(t))
	t.start()
	apply_scale_for_giant_ball(giant_ball_stack)
	"""
	for i in range(giant_ball_stack):
		new_radius*=multiplier
		new_scale*=multiplier
		#ÖNEMLİ
		var tw=create_tween() # Tween.new()'dan farkı ağaca otomatik eklenir, işi bitince otomatik silinir
		tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT) #ease_out hızlı başlar yavaş biter
		tw.tween_property(ball,"scale",new_scale,0.25)
	
		if not has_node("Giant_ball_timer"):
			var t=Timer.new()
			t.name="Giant_ball_timer"
			t.one_shot=true
			add_child(t)
			t.timeout.connect(Callable(self,"giant_ball_shrinker"))
			#t.timeout.connect(_on_giant_timer_timeout)
		$Giant_ball_timer.start(5.0)
		
			
		#tw parallel bir önceki tw ile senkronize çalışır
	#tw.parallel().tween_method(func(r):(collision_shape_2d.shape as CircleShape2D).radius=r,
	#base_radius,new_radius,0.25)
"""


func _on_stack_expired(expired_timer:Timer): #işi biten timerı arrayden çıkarmalıyız
	if expired_timer in active_timers:
		active_timers.erase(expired_timer)
	expired_timer.queue_free()
	
	giant_ball_stack-=1
	if giant_ball_stack==0:
		is_currently_giant=false
	apply_scale_for_giant_ball(giant_ball_stack)


func apply_scale_for_giant_ball(stack_num:int):
	var target_scale= base_scale * pow(multiplier,stack_num)
	
	if is_instance_valid(_scale_tween):
		_scale_tween.kill()
		
	_scale_tween=create_tween()
	_scale_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)	
	_scale_tween.tween_property(ball,"scale",target_scale,0.25)
	


func _on_small_ball_power_up_collected(): #5 saniye sürsün yarılansın
	print("small power up çalışıyor -----------WWWWWWWWW")
	var multiplier=0.5
	is_small_active=true
	var new_scale=base_scale*multiplier
	var new_radius=base_radius*multiplier


func _on_scored(last_score_local):
	print("denemeeeee")
	giant_ball_stack=0
	is_currently_giant=false
	
	for t in active_timers:
		if is_instance_valid(t):
			t.stop()
			t.queue_free()
	active_timers.clear()
	
	apply_scale_for_giant_ball(giant_ball_stack)
	

func _on_scored_in_multiball(last_score_local,scored_ball):
	#push_error("on scored multiball signal is not built in ball scene GO TO BALL SCENE")
	pass
