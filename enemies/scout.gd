extends Area2D

@export var explosion_scene: PackedScene = preload("res://effects/explosion_effect.tscn")
@export var booster_scene: PackedScene = preload("res://effects/booster_card.tscn")
@export var speed: float = 200.0  
var direction: Vector2 = Vector2.ZERO 

var is_scannable: bool = false 
var is_scanned: bool = false   
var is_dangerous: bool = true  

var hp: int = 1 

signal meteor_event(message: String, color: Color)
signal score_gained(amount: int)

func _ready() -> void:
	add_to_group("meteors")
	
	modulate = Color("a58af3ff") 
	
	if has_node("CPUParticles2D"):
		var particles = $CPUParticles2D
		particles.emitting = true         
		
	meteor_event.emit("Увага! Вас взяв на приціл ворожий скаут!", Color("a58af3ff"))    

func _physics_process(delta: float) -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var target = players[0]
		if not target.is_dead:
			direction = global_position.direction_to(target.global_position)
			
			rotation = direction.angle()
			
	global_position += direction * speed * delta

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
		
	elif area.is_in_group("drones"):
		destroy_meteor()
		
	elif area.is_in_group("earth"):
		if area.has_method("take_damage"):
			area.take_damage(10)
			meteor_event.emit("Розвідник протаранив Землю!", Color.RED)
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(20)
		destroy_meteor() 

func destroy_meteor() -> void:
	if explosion_scene != null:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position 
		explosion.modulate = self.modulate
		
		explosion.texture = null 
		explosion.scale_amount_min = 4.0 
		explosion.scale_amount_max = 8.0
		
		get_parent().add_child(explosion)
		
	try_drop_booster()
	score_gained.emit(2 * SaveManager.score_multiplier) 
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
	
func try_drop_booster() -> void:
	if randf() <= 0.05 and booster_scene != null: 
		var booster = booster_scene.instantiate()
		var spawn_pos = global_position
		
		var screen_size = get_viewport_rect().size
		var margin = 40.0 
		spawn_pos.x = clamp(spawn_pos.x, margin, screen_size.x - margin)
		spawn_pos.y = clamp(spawn_pos.y, margin, screen_size.y - margin)
			
		booster.global_position = spawn_pos
		get_parent().call_deferred("add_child", booster)
