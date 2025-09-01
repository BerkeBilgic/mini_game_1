extends CanvasLayer

#@onready var viewport_size=get_viewport().get_visible_rect().size
@onready var label: Label = $Label
var viewport_size=Vector2(360,420)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible=true
	play_flawless_effect()
	add_confeti(Vector2(360,420))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func play_flawless_effect():
	label.add_theme_color_override("font_color",Color.CORNFLOWER_BLUE) #yazının rengi
	label.add_theme_font_size_override("font_size",90)
	
	label.add_theme_color_override("font_outline_color",Color.html("#FFD700")) #yazının kenarındaki renk
	label.add_theme_constant_override("outline_size",8)
	
	label.add_theme_color_override("font_shadow_color",Color.BLACK) #gölge rengi
	label.add_theme_constant_override("shadow_outline_size",4)
	
	await get_tree().process_frame
	label.position=(viewport_size-label.size)/2 #ekranın ortasına kondu
	
	var glow=Label.new()
	glow.text=label.text
	glow.add_theme_font_size_override("font_size",100)
	glow.add_theme_constant_override("outline_size",0)
	glow.modulate = Color(1, 0.84, 0, 0.25) # altın tonunda yarı saydam
	add_child(glow)
	
	await get_tree().process_frame
	glow.position = (viewport_size - glow.size) / 2
	glow.scale = Vector2(1.15, 1.15)  # hafif daha büyük “hale” efekti
	


func add_confeti(pos:Vector2):
	var p=GPUParticles2D.new()
	add_child(p)
	
	p.position=pos
	p.amount=120
	p.lifetime=1.25
	p.one_shot=true #false yapılırsa bir seferlik çalışır, false yapmamamızın sebebi sonradan yapacak olmamız
	p.explosiveness=1 #0 olursa lifetime'a eşit yayılır(teker teker). 1 olursa hepsi aynı anda(konfeti için uygun olan)
	p.emitting=false #true olursa sahne açılır açılmaz parçacıklar yayılır
	
	#parçacık malzemesi
	var pm=ParticleProcessMaterial.new()
	#dairesel saçılım
	pm.direction=Vector3(1,0,0)
	pm.spread=180
	pm.initial_velocity_max=360
	pm.initial_velocity_min=220
	
	#pm.gravity = Vector2(0, 520)  # hafif aşağı düşsün (konfeti hissi)
	
	pm.damping_min = 50.0
	pm.damping_max = 80.0

	pm.scale_min = 0.6
	pm.scale_max = 1.2
	pm.scale_curve = _ease_out_curve()  # doğup büyüyüp sönme
	
	var ramp=Gradient.new()
	ramp.colors=PackedColorArray([Color.RED,Color.BLUE,Color.SEA_GREEN,Color.WHITE,Color.REBECCA_PURPLE])
	ramp.offsets=PackedFloat32Array([0.0,0.25,0.5,0.75,1.0])
	
	pm.color_ramp=ramp
	
	p.process_material=pm
	
	# Hafif rastgele dönüş (konfeti etkisi)
	p.local_coords = false
	p.randomness = 0.9
	
	p.emitting=true
	
	await get_tree().create_timer(p.lifetime+0.3).timeout
	p.queue_free()
	
	
func _ease_out_curve()->Curve:
	var c=Curve.new()
	c.add_point(Vector2(0,0.0))  #Curvede ilki lifetime'ı ikincisi değeri temsil ediyor 
	c.add_point(Vector2(0.3,1.0))
	c.add_point(Vector2(1.0,0.0))
	return c	
