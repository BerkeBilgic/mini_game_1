extends CharacterBody2D
class_name Bot

@export var react_ms: int = 120              # hedefi yeniden hesaplama aralığı (insansı gecikme)
@export var aim_error_px: float = 20.0       # hedefte hata payı (kolayda yüksek, zorda düşük)
@export var anticipation_scale: float = 1.0  # top uzaksa hedefe yaklaşma isteği

var _next_think_time= 0
var rng = RandomNumberGenerator.new()

@onready var ball: CharacterBody2D = $"../Ball"
@onready var bot_trigger_area: Area2D = $"../bot_trigger_area"

var speed = 360.0
var fixed_y
var direction=1

func ready():
	fixed_y=position.y
	rng.randomize()

	
func _physics_process(delta: float) -> void:
	velocity.y=0



func compute_target():
	var ball_pos=ball.position
	var ball_v=ball.velocity
	
	var is_coming	
