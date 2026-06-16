extends Area2D

var speed: float = 400.0
var direction: Vector2 = Vector2.ZERO
var damage: int = 10

func _ready() -> void:
	add_to_group("enemy_lasers")
	modulate = Color.ORANGE_RED 
	
	if has_node("VisibleOnScreenNotifier2D"):
		$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("earth"):
		if area.has_method("take_damage"):
			area.take_damage(damage)
		queue_free()
	elif area.is_in_group("drones"):
		queue_free() 
