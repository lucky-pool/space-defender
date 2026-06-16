extends Area2D

@export var explosion_scene: PackedScene = preload("res://effects/explosion_effect.tscn")
@export var booster_scene: PackedScene = preload("res://effects/booster_card.tscn")
@export var speed: float = 100.0  
var direction: Vector2 = Vector2.ZERO 

var is_scannable: bool = false 
var is_scanned: bool = false   
var is_dangerous: bool = true  

var hp: int = 2 

@onready var scan_timer = $ScanTimer

signal meteor_event(message: String, color: Color)
signal score_gained(amount: int)

func _ready() -> void:
	var screen_center = get_viewport_rect().size / 2.0
	direction = global_position.direction_to(screen_center)
	add_to_group("meteors")
	
	is_scannable = randf() <= 0.3
	
	if is_scannable:
		modulate = Color.AQUA 
		$CPUParticles2D.emitting = true
		$CPUParticles2D.color = Color.AQUA
		
		is_dangerous = randf() > 0.5 
		hp = 1 
	else:
		modulate = Color.DIM_GRAY 
		is_dangerous = true
		hp = 2 

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func start_scanning() -> void:
	if is_scannable and not is_scanned:
		scan_timer.start()
		modulate = Color.YELLOW 

func stop_scanning() -> void:
	if is_scannable and not is_scanned:
		scan_timer.stop()
		modulate = Color.AQUA

func _on_scan_timer_timeout() -> void:
	is_scanned = true
	
	if is_dangerous:
		modulate = Color.RED 
		$CPUParticles2D.color = Color.RED 
	else:
		modulate = Color.GREEN 
		$CPUParticles2D.color = Color.GREEN 

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("lasers"):
		hp -= area.damage
		
		if not area.is_railgun:
			area.queue_free()
			
		if area.is_lightning:
			trigger_chain_lightning(area.damage)
			
		if hp <= 0:
			destroy_meteor()
		else:
			blink()
			if has_node("HitSound"):
				$HitSound.play()
		
	elif area.is_in_group("meteors"):
		blink()
		
	elif area.is_in_group("drones"):
		destroy_meteor()
		
	elif area.is_in_group("earth"):
		if is_scanned and not is_dangerous:
			meteor_event.emit("Земля отримала корисні ресурси.", Color.GREEN)
			score_gained.emit(5 * SaveManager.score_multiplier) 
			
			if area.has_node("SuccessSound"):
				area.get_node("SuccessSound").play()
				
			try_drop_booster(true)
				
		elif is_scannable and not is_dangerous:
			meteor_event.emit("Ризик виправдався! Земля отримала корисні ресурси.", Color.YELLOW)
			score_gained.emit(10 * SaveManager.score_multiplier) 
			
			if area.has_node("SuccessSound"):
				area.get_node("SuccessSound").play()
				
			try_drop_booster(true)
				
		else:
			if area.has_method("take_damage"):
				area.take_damage(10)
				meteor_event.emit("Ой! Це був небезпечний метеорит.", Color.RED)
				
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		blink()
		if body.has_method("take_damage"):
			body.take_damage(20)

func destroy_meteor() -> void:
	if explosion_scene != null:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position 
		explosion.modulate = self.modulate
		get_parent().add_child(explosion)
		
	try_drop_booster()
		
	score_gained.emit(1 * SaveManager.score_multiplier)
	queue_free()

func trigger_chain_lightning(dmg: int) -> void:
	var all_meteors = get_tree().get_nodes_in_group("meteors")
	for m in all_meteors:
		if m != self and is_instance_valid(m) and m.is_dangerous:
			var dist = global_position.distance_to(m.global_position)
			if dist < 250.0:
				var zap_player = AudioStreamPlayer2D.new()
				zap_player.stream = preload("res://audio/electricZap.wav")
				zap_player.pitch_scale = randf_range(0.9, 1.1) 
				get_parent().add_child(zap_player)
				zap_player.play()
				zap_player.finished.connect(zap_player.queue_free)
				m.hp -= dmg
				if m.hp <= 0:
					m.destroy_meteor()
				else:
					m.blink()
					if m.has_node("HitSound"):
						m.get_node("HitSound").play()
					
				var line = Line2D.new()
				line.add_point(global_position)
				line.add_point(m.global_position)
				line.width = 4.0 
				line.default_color = Color.AQUA 
				get_parent().add_child(line)
				
				var tween = line.create_tween()
				tween.tween_property(line, "modulate:a", 0.0, 0.2)
				tween.tween_callback(line.queue_free)

func blink() -> void:
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(self, "modulate:a", 0.2, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	
func try_drop_booster(is_on_earth: bool = false) -> void:
	var drop_chance: float = 0.0
	
	if is_scannable and not is_dangerous:
		drop_chance = 0.20 
	elif is_scannable and is_dangerous:
		drop_chance = 0.10 
	else:
		drop_chance = 0.02 
		
	if randf() <= drop_chance and booster_scene != null:
		var booster = booster_scene.instantiate()
		
		var spawn_pos = global_position
		if is_on_earth:
			spawn_pos -= direction * 120.0 
			
		var screen_size = get_viewport_rect().size
		var margin = 40.0 
		
		spawn_pos.x = clamp(spawn_pos.x, margin, screen_size.x - margin)
		spawn_pos.y = clamp(spawn_pos.y, margin, screen_size.y - margin)
			
		booster.global_position = spawn_pos
		get_parent().call_deferred("add_child", booster)
