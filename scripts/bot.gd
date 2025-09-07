extends CharacterBody2D
class_name Bot

@export var react_ms: int = 120              # hedefi yeniden hesaplama aralığı (insansı gecikme)
@export var aim_error_px: float = 20.0       # hedefte hata payı (kolayda yüksek, zorda düşük)
@export var anticipation_scale: float = 1.0  # top uzaksa hedefe yaklaşma isteği

var _next_think_time= 0
var rng = RandomNumberGenerator.new()

@onready var ball: CharacterBody2D = $"../Ball"
@onready var bot_trigger_area: Area2D = $"../bot_trigger_area"
@onready var paddle: CharacterBody2D = $"../Paddle"

var speed = 360.0
var fixed_y
var direction=1

func ready():
	fixed_y=position.y
	rng.randomize()

	
func _physics_process(delta: float) -> void:
	velocity.y=0



func compute_target():
	var ball_pos=ball.position.x
	var ball_v=ball.velocity.y
	
	var is_coming= ball_v<0 #top yukarı gidiyorsa paddle'a doğru geliyordur
	
	if not is_coming:
		return lerp(position.x,ball_pos,0.2) #top bize doğru gelmiyorsa yavaş yavaş topun hizasına gelir	
	
	var t=(paddle.position.y-ball.position.y)/ball_v #zaman = mesafe/hız
	# pay her zaman pozitif(değilse zaten sayı olmuştur. top aşağı gidiyorsa sonuç pozitif
	# bota gidiyorsa negatif
	if t>0:
		return position.x
	
	
	
func reflect_from_walls(x): #bu yöntem biraz daha komplike ama hesaplama O(1)
	var leftmost=16.0 
	var rightmost=688.0
	var l=rightmost-leftmost
	
	var x_off=x-leftmost #0 en sol, l en sağ
	var m=fposmod(x_off,2*l)
	
	if m>l:
		return leftmost+(2*l-m)
	else:
		return leftmost+m	
		
