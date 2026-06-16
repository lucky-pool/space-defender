extends CharacterBody2D

signal lives_changed(new_lives)
signal hp_changed(new_hp) 
signal game_over_triggered
signal player_event(message: String, color: Color) 
signal shield_changed(new_shield)

@export var max_hp: int = 100
var current_hp: int = max_hp
var is_dead: bool = false

var base_fire_cooldown: float = 0.5
var original_fire_delay: float = 0.5
var current_shield: int = 0

@export var max_lives: int = 3
var current_lives: int = max_lives

var charge_tween: Tween

var is_invulnerable: bool = false
var is_scanning: bool = false 
var is_charging: bool = false 
var is_superweapon_active: bool = false
var is_damage_buffed: bool = false 

@export var engine_power: float = 300.0  
@export var max_speed: float = 400.0     
@export var friction: float = 1.5
@export var rotation_speed: float = 5.0  

@export var bullet_scene: PackedScene = preload("res://effects/laser.tscn")
@export var explosion_scene: PackedScene = preload("res://effects/explosion_effect.tscn")
@export var player_death_sound = preload("res://audio/explosionShipEarth.wav")
var drone_scene = preload("res://effects/drone.tscn")

@export var fire_delay: float = 0.3     
var fire_timer: float = 0.0              

@onready var screen_size = get_viewport_rect().size
@onready var muzzle = $Muzzle  

@onready var railgun_charge_player = $RailgunChargePlayer 

func shoot() -> void:
	
	if is_superweapon_active:
		spawn_laser(0.0)
		spawn_laser(-0.2)
		spawn_laser(0.2)
		spawn_laser(-0.4)
		spawn_laser(0.4)
		$LaserSound.play()
		return 
	
	if SaveManager.active_weapon_format == "format_railgun":
		is_charging = true
		var charge_glow = $Muzzle/ChargeGlow
		
		if charge_glow:
			if charge_tween and charge_tween.is_running():
				charge_tween.kill()
			
			charge_glow.show()
			charge_glow.scale = Vector2.ZERO 
			charge_glow.modulate = Color("#4a1a00")
			charge_glow.modulate.a = 1.0 
			
			railgun_charge_player.play()
			
			charge_tween = create_tween()
			charge_tween.set_parallel(true) 
			charge_tween.tween_property(charge_glow, "scale", Vector2(0.15, 0.15), 0.6)
			charge_tween.tween_property(charge_glow, "modulate", Color("#ff6600") * 1.6, 0.6)
		
		await get_tree().create_timer(0.6).timeout 
		
		if not is_dead:
			spawn_laser(0.0)
			
		is_charging = false
		
		if charge_glow:
			charge_tween = create_tween()
			charge_tween.set_parallel(true)
			charge_tween.tween_property(charge_glow, "scale", Vector2.ZERO, 0.3).set_delay(0.5)
			charge_tween.tween_property(charge_glow, "modulate:a", 0.0, 0.3).set_delay(0.5)
			charge_tween.chain().tween_callback(charge_glow.hide)
			
	elif SaveManager.active_weapon_format == "format_lightning":
		spawn_laser(0.0)
		$LaserSound.play()
		
	elif SaveManager.active_weapon_format == "format_spread":
		spawn_laser(0.0)         
		spawn_laser(-0.25)       
		spawn_laser(0.25)        
		$LaserSound.play()
		
	elif SaveManager.active_weapon_format == "format_split":
		spawn_laser(0.0, Vector2(0, -15))
		spawn_laser(0.0, Vector2(0, 15))
		$LaserSound.play()
		
	else:
		spawn_laser(0.0)
		$LaserSound.play()

func spawn_laser(angle_offset: float = 0.0, pos_offset: Vector2 = Vector2.ZERO) -> void:
	var bullet = bullet_scene.instantiate()
	
	if SaveManager.active_weapon_format == "format_railgun":
		muzzle.add_child(bullet)
		
		bullet.position = Vector2(970.0, 0)
		bullet.rotation = 0
		bullet.direction = Vector2.RIGHT 
	else:
		get_parent().add_child(bullet)
		
		var ship_forward = Vector2.RIGHT.rotated(global_rotation)
		var ship_right = Vector2.DOWN.rotated(global_rotation) 
		
		bullet.global_position = muzzle.global_position + (ship_right * pos_offset.y) + (ship_forward * pos_offset.x)
		bullet.direction = ship_forward.rotated(angle_offset)
		bullet.global_rotation = global_rotation + angle_offset

	if is_damage_buffed and "damage" in bullet:
		bullet.damage *= 2 

func _ready() -> void:
	global_position = (screen_size / 2) + Vector2(-110, -80)
	add_to_group("player")
	
	lives_changed.emit(current_lives)
	
	if SaveManager.unlocked_upgrades.has("engine_3"):
		max_speed = 400.0 * 1.3
		engine_power = 300.0 * 1.3
		friction = 4.0
	elif SaveManager.unlocked_upgrades.has("engine_2"):
		max_speed = 400.0 * 1.2
		engine_power = 300.0 * 1.2
	elif SaveManager.unlocked_upgrades.has("engine_1"):
		max_speed = 400.0 * 1.1
		engine_power = 300.0 * 1.1
	else:
		max_speed = 400.0
		engine_power = 300.0
		friction = 1.5

	if SaveManager.unlocked_upgrades.has("fire_rate_3"):
		fire_delay = 0.2
	elif SaveManager.unlocked_upgrades.has("fire_rate_2"):
		fire_delay = 0.3
	elif SaveManager.unlocked_upgrades.has("fire_rate_1"):
		fire_delay = 0.4
	else:
		fire_delay = base_fire_cooldown 
	
	if SaveManager.active_weapon_format == "format_railgun":
		fire_delay = 1.8
		
	if SaveManager.unlocked_upgrades.has("ship_shield_3") or SaveManager.unlocked_upgrades.has("ship_shield_2"):
		current_shield = 20 
	elif SaveManager.unlocked_upgrades.has("ship_shield_1"):
		current_shield = 10 
	else:
		current_shield = 0
		
	original_fire_delay = fire_delay

func _physics_process(delta: float) -> void:
	if fire_timer > 0:
		fire_timer -= delta

	var target_angle = global_position.angle_to_point(get_global_mouse_position())
	rotation = lerp_angle(rotation, target_angle, rotation_speed * delta)

	if Input.is_action_pressed("move_forward"):
		var direction = Vector2.RIGHT.rotated(rotation)
		velocity += direction * engine_power * delta
		
		$EngineTrail.emitting = true 
		
		if not $EngineSound.playing:
			$EngineSound.play()
			
	else:
		$EngineTrail.emitting = false
		velocity = velocity.lerp(Vector2.ZERO, friction * delta)
		
		if $EngineSound.playing:
			$EngineSound.stop()

	if velocity.length() > max_speed:
		velocity = velocity.normalized() * max_speed

	if Input.is_action_pressed("shoot") and fire_timer <= 0 and not is_charging:
		shoot()
		fire_timer = fire_delay

	move_and_slide()
	wrap_around_screen()
	
	var has_unscanned = false
	
	for area in $ScannerZone.get_overlapping_areas():
		if area.is_in_group("meteors"):
			if area.get("is_scannable") and not area.get("is_scanned"):
				has_unscanned = true
				break 
				
	var was_scanning = is_scanning 
	is_scanning = has_unscanned 
	
	if was_scanning and not is_scanning:
		is_invulnerable = true
		blink() 
		get_tree().create_timer(1.5).timeout.connect(func(): is_invulnerable = false)
			
	if is_scanning:
		Engine.time_scale = 0.3 
		
		if not $ScanSound.playing:
			$ScanSound.play()
			
	else:
		Engine.time_scale = 1.0
		
		if $ScanSound.playing:
			$ScanSound.stop()

func wrap_around_screen() -> void:
	if global_position.x < 0: global_position.x = screen_size.x
	elif global_position.x > screen_size.x: global_position.x = 0
	if global_position.y < 0: global_position.y = screen_size.y
	elif global_position.y > screen_size.y: global_position.y = 0
	
func blink() -> void:
	var tween = create_tween()
	tween.set_loops(3)
	
	tween.tween_property(self, "modulate:a", 0.2, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	
func take_damage(amount: int) -> void:
	if is_dead or is_invulnerable or is_scanning:
		return
		
	if current_shield > 0:
		current_shield -= amount
		shield_changed.emit(current_shield) 
		player_event.emit("Щит поглинув удар! Залишок: " + str(current_shield), Color.AQUA) 
		
		$ShieldHitSound.play()
		
		modulate = Color.AQUA 
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color.WHITE, 0.5).set_delay(0.1) 
		return
		
	current_hp -= amount
	hp_changed.emit(current_hp) 
	$HitSound.play()
	get_tree().call_group("camera", "shake", 10.0)
	
	if current_hp <= 0:
		lose_life()
	else:
		is_invulnerable = true
		blink()
		get_tree().create_timer(1.0).timeout.connect(func(): is_invulnerable = false)


func lose_life() -> void:
	if is_dead: 
		return
	is_dead = true 
	
	current_lives -= 1
	lives_changed.emit(current_lives) 
	
	if explosion_scene != null:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position
		explosion.modulate = Color.ORANGE
		explosion.texture = null 
		explosion.scale_amount_min = 10.0
		explosion.scale_amount_max = 15.0
		
		explosion.get_node("ExplosionSound").stream = player_death_sound

		
		get_parent().add_child(explosion) 
	
	hide() 
	process_mode = Node.PROCESS_MODE_DISABLED 
	
	await get_tree().create_timer(1.5).timeout
	
	if current_lives > 0:
		current_hp = max_hp 
		hp_changed.emit(current_hp)
		
		global_position = (screen_size / 2) + Vector2(-110, -80)
		velocity = Vector2.ZERO 
		
		show() 
		process_mode = Node.PROCESS_MODE_INHERIT 
		is_dead = false 
		
		is_invulnerable = true 
		blink()
		get_tree().create_timer(1.5).timeout.connect(func(): is_invulnerable = false)
	else:
		game_over_triggered.emit()
		get_tree().paused = true
	

func _on_scanner_zone_area_entered(area: Area2D) -> void:
	if area.is_in_group("meteors") and area.has_method("start_scanning"):
		area.start_scanning()

func _on_scanner_zone_area_exited(area: Area2D) -> void:
	if area.is_in_group("meteors") and area.has_method("stop_scanning"):
		area.stop_scanning()
		
func bounce_off(obstacle_position: Vector2) -> void:
	var push_direction = obstacle_position.direction_to(global_position)
	
	velocity = push_direction * 100.0


func heal(amount: int) -> void:
	current_hp += amount
	if current_hp > max_hp:
		current_hp = max_hp
	hp_changed.emit(current_hp)
	
	modulate = Color.GREEN
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func add_shield(amount: int) -> void:
	current_shield += amount
	if current_shield > 50:
		current_shield = 50 
	shield_changed.emit(current_shield)

func activate_speed_buff() -> void:
	var is_new = add_or_extend_buff("SpeedTimer", 7.0, 
		func(): 
			max_speed /= 1.5
			engine_power /= 1.5, 
		"Швидкість: час подовжено!", Color.RED)
		
	if is_new:
		max_speed *= 1.5
		engine_power *= 1.5
		modulate = Color.RED
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func activate_fire_rate_buff() -> void:
	var is_new = add_or_extend_buff("FireRateTimer", 7.0,
		func(): fire_delay *= 2.5, 
		"Швидкострільність: час подовжено!", Color.ORANGE_RED)
		
	if is_new:
		fire_delay /= 2.5 
		modulate = Color.ORANGE_RED
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func activate_damage_buff() -> void:
	var is_new = add_or_extend_buff("DamageTimer", 7.0,
		func(): is_damage_buffed = false, 
		"Подвійний урон: час подовжено!", Color.DARK_RED)
		
	if is_new:
		is_damage_buffed = true
		modulate = Color.DARK_RED
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func activate_superweapon() -> void:
	var is_new = add_or_extend_buff("SuperweaponTimer", 5.0,
		func(): 
			is_superweapon_active = false
			fire_delay = original_fire_delay,
		"Суперзброя: час подовжено!", Color.ORANGE)
		
	if is_new:
		is_superweapon_active = true
		fire_delay = 0.15 

func activate_drones() -> void:
	var is_new = add_or_extend_buff("DronesTimer", 10.0,
		func(): 
			var container = get_node_or_null("DroneContainer")
			if is_instance_valid(container):
				container.queue_free(),
		"Захисні Дрони: час подовжено!", Color.DARK_BLUE)
		
	if is_new:
		var container = Node2D.new()
		container.name = "DroneContainer"
		call_deferred("add_child", container)
		
		for i in range(3):
			var drone = drone_scene.instantiate()
			drone.modulate = Color.DODGER_BLUE
			var angle = (i * PI * 2.0) / 3.0
			drone.position = Vector2(cos(angle), sin(angle)) * 90.0
			drone.rotation = angle + (PI / 2.0)
			container.add_child(drone)
			
		await get_tree().process_frame
		var spin_tween = container.create_tween().set_loops()
		spin_tween.tween_property(container, "rotation", TAU, 1.5).as_relative()

func activate_score_multiplier() -> void:
	var is_new = add_or_extend_buff("MultiplierTimer", 15.0,
		func(): 
			SaveManager.score_multiplier = 1
			if has_signal("player_event"):
				player_event.emit("Множник очок завершився", Color.LIGHT_GRAY),
		"Множник х2: час подовжено!", Color.GOLD)
		
	if is_new:
		SaveManager.score_multiplier = 2
		modulate = Color.GOLD
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func add_or_extend_buff(timer_name: String, duration: float, end_action: Callable, extend_msg: String, msg_color: Color) -> bool:
	var buff_timer = get_node_or_null(timer_name)
	
	if buff_timer != null:
		buff_timer.start(buff_timer.time_left + duration)
		if has_signal("player_event"):
			player_event.emit(extend_msg, msg_color)
		return false 
	else:
		buff_timer = Timer.new()
		buff_timer.name = timer_name
		buff_timer.one_shot = true
		add_child(buff_timer)
		
		buff_timer.timeout.connect(func():
			end_action.call()
			buff_timer.queue_free()
		)
		
		buff_timer.start(duration)
		return true 
