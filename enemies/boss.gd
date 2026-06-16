extends Area2D

@export var explosion_scene: PackedScene = preload("res://effects/explosion_effect.tscn")
@export var enemy_laser_scene: PackedScene = preload("res://effects/enemy_laser.tscn")
@export var scout_scene: PackedScene = preload("res://enemies/scout.tscn") 

var hp: int = 500
var max_hp: int = 500
var speed: float = 50.0
var time_passed: float = 0.0
var is_in_position: bool = false
var current_phase: int = 1

var is_scannable: bool = false 
var is_scanned: bool = false   
var is_dangerous: bool = true  

signal meteor_event(message: String, color: Color)
signal score_gained(amount: int)
signal boss_defeated

@onready var laser_timer = Timer.new()
@onready var spawn_timer = Timer.new()

func _ready() -> void:
	add_to_group("meteors")
	
	meteor_event.emit("МАТЕРИНСЬКИЙ КОРАБЕЛЬ ПРИБУЛЬЦІВ НА ОРБІТІ!", Color.RED)
	
	laser_timer.wait_time = 2.5
	laser_timer.timeout.connect(shoot)
	add_child(laser_timer)
	
	spawn_timer.wait_time = 3.5
	spawn_timer.timeout.connect(spawn_minion)
	add_child(spawn_timer)
	
	for child in get_children():
		if child is CPUParticles2D:
			child.emitting = true
	
	if has_node("EngineSound"):
		$EngineSound.play()

func _physics_process(delta: float) -> void:
	if hp <= 0: return 
	
	var screen_size = get_viewport_rect().size
	var target_y = 150.0 
	
	if not is_in_position:
		global_position.y += speed * delta
		if global_position.y >= target_y:
			is_in_position = true
			laser_timer.start()
	else:
		time_passed += delta
		
		var move_speed = 0.8 if current_phase == 1 else 1.3 
		
		var target_x = (screen_size.x / 2.0) + sin(time_passed * move_speed) * (screen_size.x / 3.0)
		global_position.x = target_x
		global_position.y = target_y + cos(time_passed * move_speed * 1.5) * 15.0
		
		var center = screen_size / 2.0
		
		var target_rotation = global_position.angle_to_point(center) - (PI / 2.0) 
		
		rotation = lerp_angle(rotation, target_rotation, 4.0 * delta)

func shoot() -> void:
	if enemy_laser_scene == null: return
	
	var laser = enemy_laser_scene.instantiate()
	
	laser.scale = Vector2(2.5, 2.5) 
	laser.modulate = Color.RED * 3
	laser.damage = 25 

	laser.global_position = global_position + Vector2(0, 50).rotated(rotation)
	
	var forward_dir = Vector2.DOWN.rotated(rotation)
	
	var random_spread = randf_range(-0.25, 0.25) 
	
	laser.direction = forward_dir.rotated(random_spread)
	laser.rotation = laser.direction.angle()
	
	get_parent().add_child(laser)

func spawn_minion() -> void:
	if scout_scene == null: return
	
	var scout = scout_scene.instantiate()
	scout.global_position = global_position
	get_parent().add_child(scout)

func _on_area_entered(area: Area2D) -> void:
	if hp <= 0: return
	
	if area.is_in_group("lasers"):
		hp -= area.damage
		if not area.is_railgun: area.queue_free()
		if area.is_lightning: trigger_chain_lightning(area.damage)
			
		check_phase()
		if hp <= 0: destroy_meteor()
		else: 
			blink()
			if has_node("HitSound"):
				$HitSound.play()
		
	elif area.is_in_group("drones"):
		hp -= 10
		check_phase()
		if hp <= 0: destroy_meteor()
		else: 
			blink()
			if has_node("HitSound"):
				$HitSound.play()

func check_phase() -> void:
	if current_phase == 1 and hp <= max_hp / 2.0:
		current_phase = 2
		meteor_event.emit("БОС РОЗЛЮТИВСЯ! ВИКЛИК ПІДКРІПЛЕННЯ!", Color.ORANGE_RED)
		
		if has_node("Sprite2D"):
			$Sprite2D.modulate = Color.CRIMSON
			
		for child in get_children():
			if child is CPUParticles2D:
				child.color = Color.CRIMSON
			
		laser_timer.wait_time = 1.8
		spawn_timer.start()

func destroy_meteor() -> void:
	hp = -999 
	laser_timer.stop()
	spawn_timer.stop()
	
	if has_node("EngineSound"):
		$EngineSound.stop()
	
	boss_defeated.emit()
	score_gained.emit(100 * SaveManager.score_multiplier) 
	
	var tween = create_tween()
	for i in range(6):
		tween.tween_callback(spawn_explosion).set_delay(0.2)
	tween.tween_callback(queue_free).set_delay(0.5)

func spawn_explosion() -> void:
	if explosion_scene != null:
		var explosion = explosion_scene.instantiate()
		var offset = Vector2(randf_range(-60, 60), randf_range(-40, 40))
		explosion.global_position = global_position + offset
		
		explosion.modulate = Color.CYAN * 1.5 
		
		explosion.texture = null
		explosion.scale_amount_min = 6.0 
		explosion.scale_amount_max = 12.0
		get_parent().add_child(explosion)

func blink() -> void:
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(self, "modulate:a", 0.3, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)

func trigger_chain_lightning(dmg: int) -> void:
	var all_meteors = get_tree().get_nodes_in_group("meteors")
	for m in all_meteors:
		if m != self and is_instance_valid(m) and m.is_dangerous:
			var dist = global_position.distance_to(m.global_position)
			if dist < 300.0:
				var zap_player = AudioStreamPlayer2D.new()
				zap_player.stream = preload("res://audio/electricZap.wav")
				zap_player.pitch_scale = randf_range(0.9, 1.1) 
				get_parent().add_child(zap_player)
				zap_player.play()
				zap_player.finished.connect(zap_player.queue_free)
				m.hp -= dmg
				if m.hp <= 0:
					if m.has_method("destroy_meteor"): m.destroy_meteor()
				else:
					if m.has_method("blink"): m.blink()
					if m.has_node("HitSound"): m.get_node("HitSound").play()
					
				var line = Line2D.new()
				line.add_point(global_position)
				line.add_point(m.global_position)
				line.width = 4.0 
				line.default_color = Color.AQUA 
				get_parent().add_child(line)
				
				var tween = line.create_tween()
				tween.tween_property(line, "modulate:a", 0.0, 0.2)
				tween.tween_callback(line.queue_free)
