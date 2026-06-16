extends Area2D

@export var explosion_scene: PackedScene = preload("res://effects/explosion_effect.tscn")
@export var booster_scene: PackedScene = preload("res://effects/booster_card.tscn")
@export var enemy_laser_scene: PackedScene = preload("res://effects/enemy_laser.tscn")

var speed: float = 120.0 
var direction: Vector2 = Vector2.ZERO 
var hp: int = 3 
var stop_distance: float = 350.0 
var is_in_orbit: bool = false

var is_scannable: bool = false 
var is_scanned: bool = false   
var is_dangerous: bool = true  

signal meteor_event(message: String, color: Color)
signal score_gained(amount: int)

func _ready() -> void:
	add_to_group("meteors")
	if has_node("Sprite2D"):
		$Sprite2D.modulate = Color.ORANGE
	
	meteor_event.emit("Увага! Ворожий Стрілець наближається!", Color.ORANGE)
	
	var timer = Timer.new()
	timer.name = "ShootTimer"
	timer.wait_time = 2.0 
	timer.autostart = false
	timer.timeout.connect(shoot)
	add_child(timer)

func _physics_process(delta: float) -> void:
	var center = get_viewport_rect().size / 2.0
	var dist_to_center = global_position.distance_to(center)
	
	var dir_to_center = global_position.direction_to(center)
	rotation = dir_to_center.angle()
	
	if dist_to_center > stop_distance:
		global_position += dir_to_center * speed * delta
		
		if has_node("CPUParticles2D"):
			$CPUParticles2D.emitting = true
			
	else:
		if has_node("CPUParticles2D"):
			$CPUParticles2D.emitting = false
			
		if not is_in_orbit:
			is_in_orbit = true
			$ShootTimer.start()

func shoot() -> void:
	if enemy_laser_scene == null: return
	
	var laser = enemy_laser_scene.instantiate()
	laser.global_position = global_position
	
	var center = get_viewport_rect().size / 2.0
	laser.direction = global_position.direction_to(center)
	laser.rotation = laser.direction.angle()
	
	get_parent().add_child(laser)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("lasers"):
		hp -= area.damage
		if not area.is_railgun: area.queue_free()
		if area.is_lightning: trigger_chain_lightning(area.damage)
			
		if hp <= 0: destroy_meteor()
		else: blink()
		
	elif area.is_in_group("drones"):
		destroy_meteor()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"): body.take_damage(20)
		destroy_meteor()

func destroy_meteor() -> void:
	if explosion_scene != null:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position 
		if has_node("Sprite2D"):
			explosion.modulate = $Sprite2D.modulate
		else:
			explosion.modulate = Color.ORANGE
		explosion.texture = null
		explosion.scale_amount_min = 4.0 
		explosion.scale_amount_max = 8.0
		get_parent().add_child(explosion)
		
	try_drop_booster()
	score_gained.emit(3 * SaveManager.score_multiplier) 
	queue_free()

func blink() -> void:
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(self, "modulate:a", 0.2, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	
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

func try_drop_booster() -> void:
	if randf() <= 0.15 and booster_scene != null:
		var booster = booster_scene.instantiate()
		var spawn_pos = global_position
		booster.global_position = spawn_pos
		get_parent().call_deferred("add_child", booster)
