extends Area2D

enum BoosterType { 
	HEAL_SHIP, HEAL_EARTH, 
	SHIELD_SHIP, SHIELD_EARTH, 
	BUFF_SPEED, BUFF_FIRE_RATE, BUFF_DAMAGE, 
	WEAPON, CROWD_CONTROL, DRONES, ECONOMY 
} 
var current_type: BoosterType

@export var lifetime: float = 8.0 
@export var blink_time: float = 2.0 
@export var spin_speed: float = 5.0 
var time_passed: float = 0.0

@onready var icon_sprite = $Icon 

func _ready() -> void:
	add_to_group("boosters")
	
	current_type = randi() % BoosterType.size() as BoosterType
	
	match current_type:
		BoosterType.HEAL_SHIP:
			modulate = Color.GREEN 
			icon_sprite.texture = preload("res://sprites/heal_ship.png")
		BoosterType.HEAL_EARTH:
			modulate = Color.GREEN 
			icon_sprite.texture = preload("res://sprites/heal_earth.png")
			
		BoosterType.SHIELD_SHIP:
			modulate = Color.AQUA
			icon_sprite.texture = preload("res://sprites/shield_ship.png")
		BoosterType.SHIELD_EARTH:
			modulate = Color.AQUA
			icon_sprite.texture = preload("res://sprites/shield_earth.png")
			
		BoosterType.BUFF_SPEED:
			modulate = Color.RED
			icon_sprite.texture = preload("res://sprites/buff_speed.png")
		BoosterType.BUFF_FIRE_RATE:
			modulate = Color.RED
			icon_sprite.texture = preload("res://sprites/buff_fire_rate.png")
		BoosterType.BUFF_DAMAGE:
			modulate = Color.RED
			icon_sprite.texture = preload("res://sprites/buff_damage.png")
			
		BoosterType.WEAPON:
			modulate = Color.ORANGE
			icon_sprite.texture = preload("res://sprites/superweapon.png")
		BoosterType.CROWD_CONTROL:
			modulate = Color.PURPLE
			icon_sprite.texture = preload("res://sprites/freeze.png")
		BoosterType.DRONES:
			modulate = Color.DARK_BLUE
			icon_sprite.texture = preload("res://sprites/drones.png")
		BoosterType.ECONOMY:
			modulate = Color.DARK_GOLDENROD
			icon_sprite.texture = preload("res://sprites/economy.png")
	
	start_lifetime()

func _process(delta: float) -> void:
	time_passed += delta
	scale.x = cos(time_passed * spin_speed)

func start_lifetime() -> void:
	await get_tree().create_timer(lifetime).timeout
	var blink_tween = create_tween().set_loops()
	blink_tween.tween_property(self, "modulate:a", 0.2, 0.15)
	blink_tween.tween_property(self, "modulate:a", 1.0, 0.15)
	await get_tree().create_timer(blink_time).timeout
	if is_inside_tree():
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var log_message = ""
		var log_color = Color.WHITE
		
		match current_type:
			BoosterType.HEAL_SHIP:
				log_message = "Корабель: + Здоров'я!"
				log_color = Color.GREEN
				if body.has_method("heal"): body.heal(20) 
			BoosterType.HEAL_EARTH:
				log_message = "Земля: + Здоров'я!"
				log_color = Color.GREEN
				get_tree().call_group("earth", "heal", 20) 
				
			BoosterType.SHIELD_SHIP:
				log_message = "Корабель: + Щит!"
				log_color = Color.AQUA
				if body.has_method("add_shield"): body.add_shield(10) 
			BoosterType.SHIELD_EARTH:
				log_message = "Земля: + Щит!"
				log_color = Color.AQUA
				get_tree().call_group("earth", "add_shield", 10) 
				
			BoosterType.BUFF_SPEED:
				log_message = "Баф: Макс. Швидкість!"
				log_color = Color.RED
				if body.has_method("activate_speed_buff"): body.activate_speed_buff()
			BoosterType.BUFF_FIRE_RATE:
				log_message = "Баф: Швидкострільність!"
				log_color = Color.RED
				if body.has_method("activate_fire_rate_buff"): body.activate_fire_rate_buff()
			BoosterType.BUFF_DAMAGE:
				log_message = "Баф: Подвійний Урон!"
				log_color = Color.RED
				if body.has_method("activate_damage_buff"): body.activate_damage_buff()
				
			BoosterType.WEAPON:
				log_message = "Суперзброя Активована!"
				log_color = Color.ORANGE
				if body.has_method("activate_superweapon"): body.activate_superweapon()
			BoosterType.CROWD_CONTROL:
				log_message = "Знищення Дрібних Цілей!"
				log_color = Color.PURPLE
				if body.has_method("activate_crowd_control"): body.activate_crowd_control()
			BoosterType.DRONES:
				log_message = "Активовано Захисні Дрони!"
				log_color = Color.DARK_BLUE
				if body.has_method("activate_drones"): body.activate_drones()
			BoosterType.ECONOMY:
				log_message = "Множник Очок х2!"
				log_color = Color.DARK_GOLDENROD
				if body.has_method("activate_score_multiplier"): body.activate_score_multiplier()
					
		if body.has_signal("player_event"):
			body.player_event.emit(log_message, log_color)
		if has_node("PickupSound"): $PickupSound.play()
		
		queue_free()
