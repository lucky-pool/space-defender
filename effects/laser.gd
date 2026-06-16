extends Area2D

@export var speed: float = 800.0
var direction: Vector2 = Vector2.RIGHT 
var damage: int = 1 

var is_railgun: bool = false
var is_lightning: bool = false

func _ready() -> void:
	add_to_group("lasers")
	
	if has_node("BasicVisual"):
		$BasicVisual.show()
	if has_node("SphereVisual"):
		$SphereVisual.hide()
		
	if has_node("BasicCollision"):
		$BasicCollision.set_deferred("disabled", false) 
	if has_node("SphereCollision"):
		$SphereCollision.set_deferred("disabled", true) 
	
	if SaveManager.unlocked_upgrades.has("damage_3"):
		damage = 4
	elif SaveManager.unlocked_upgrades.has("damage_2"):
		damage = 3
	elif SaveManager.unlocked_upgrades.has("damage_1"):
		damage = 2
		
	if SaveManager.active_weapon_format == "format_railgun":
		is_railgun = true
		damage = damage * 10
		modulate = Color("#ff6600") * 1.80 
		
		scale = Vector2(120.0, 1.7) 
		speed = 0.0 
		
		var railgun_player = AudioStreamPlayer2D.new()
		railgun_player.stream = preload("res://audio/railgun.wav")
		add_child(railgun_player)
		railgun_player.play()
		railgun_player.finished.connect(railgun_player.queue_free)
		
		var tween = create_tween()
		tween.tween_interval(0.5) 
		tween.tween_property(self, "modulate:a", 0.0, 0.3) 
		tween.tween_callback(queue_free) 
		
	elif SaveManager.active_weapon_format == "format_lightning":
		is_lightning = true
		damage = damage * 5
		modulate = Color("#00ffff") * 1.8 
		speed = 800.0 
		
		if has_node("BasicVisual"):
			$BasicVisual.hide() 
		if has_node("SphereVisual"):
			$SphereVisual.show() 
			
		if has_node("BasicCollision"):
			$BasicCollision.set_deferred("disabled", true) 
		if has_node("SphereCollision"):
			$SphereCollision.set_deferred("disabled", false) 
			
		setup_lightning_trap()
		
	else:
		modulate = Color("ff0000ff") * 1.75

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func setup_lightning_trap() -> void:
	await get_tree().create_timer(0.6).timeout
	
	speed = 0.0
	
	var pulse_player = AudioStreamPlayer2D.new()
	pulse_player.stream = preload("res://audio/energyPulse.wav")
	get_parent().add_child(pulse_player)
	pulse_player.play()
	pulse_player.finished.connect(pulse_player.queue_free)
	
	var blink_tween = create_tween().set_loops() 
	blink_tween.tween_property(self, "modulate:a", 0.2, 0.15) 
	blink_tween.tween_property(self, "modulate:a", 1.0, 0.15) 
	
	await get_tree().create_timer(2.5).timeout
	
	if is_inside_tree():
		queue_free()
