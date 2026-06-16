extends Area2D

signal hp_changed(new_hp)
signal game_over_triggered 
signal earth_event(message: String, color: Color) 
signal shield_changed(new_shield)

@export var max_hp: int = 100 
var hp: int = max_hp
var current_shield: int = 0

var time_passed: float = 0.0
var start_y: float = 0.0
var is_dead: bool = false

@export var explosion_scene: PackedScene = preload("res://effects/explosion_effect.tscn")
@export var earth_death_sound = preload("res://audio/explosionShipEarth.wav")

func _ready() -> void:
	add_to_group("earth")
	global_position = get_viewport_rect().size / 2.0
	start_y = global_position.y 
	
	if SaveManager.unlocked_upgrades.has("earth_shield_3") or SaveManager.unlocked_upgrades.has("earth_shield_2"):
		current_shield = 40 
	elif SaveManager.unlocked_upgrades.has("earth_shield_1"):
		current_shield = 20 
	else:
		current_shield = 0
	
	hp_changed.emit(hp)

func _process(delta: float) -> void:
	rotation += 0.3 * delta
	
	time_passed += delta
	
	global_position.y = start_y + (sin(time_passed * 2.0) * 10.0)

func take_damage(amount: int) -> void:
	if is_dead:
		return
		
	if current_shield > 0:
		current_shield -= amount
		shield_changed.emit(current_shield) 
		earth_event.emit("Щит Землі поглинув удар! Залишок: " + str(current_shield), Color.AQUA) 
		
		$ShieldHitSound.play()
		
		modulate = Color.AQUA 
		var shield_tween = create_tween()
		shield_tween.tween_property(self, "modulate", Color.WHITE, 0.5).set_delay(0.1) 
		return 
	
	hp -= amount
	hp_changed.emit(hp) 
	$HitSound.play()
	get_tree().call_group("camera", "shake", 10.0)
	
	var damage_tween = create_tween()
	damage_tween.tween_property(self, "modulate", Color.RED, 0.1)
	damage_tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	
	if hp <= 0:
		is_dead = true 

		set_deferred("monitoring", false)
		set_deferred("monitorable", false)
		
		if explosion_scene != null:
			var explosion = explosion_scene.instantiate()
			explosion.global_position = global_position
			explosion.scale = Vector2(3, 3) 
			explosion.modulate = Color.ORANGE 
			explosion.texture = null 
			
			explosion.scale_amount_min = 10.0
			explosion.scale_amount_max = 15.0
			
			explosion.get_node("ExplosionSound").stream = earth_death_sound
		
			get_parent().add_child(explosion) 
			
		visible = false
		
		await get_tree().create_timer(1.5).timeout
		
		game_over_triggered.emit() 
		get_tree().paused = true


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("bounce_off"):
			body.bounce_off(global_position)

func heal(amount: int) -> void:
	if is_dead: return
	
	hp += amount
	if hp > max_hp:
		hp = max_hp
		
	hp_changed.emit(hp)
	
	modulate = Color.GREEN
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func add_shield(amount: int) -> void:
	if is_dead: return
	
	current_shield += amount
	if current_shield > 50: 
		current_shield = 50 
		
	shield_changed.emit(current_shield)
	
	modulate = Color.AQUA
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.5)
