extends Node2D

@export var meteor_scene: PackedScene = preload("res://enemies/meteor.tscn") 

@onready var hud = $HUD
@onready var earth = $Earth
@onready var player = $Player

@onready var tutorial_text: Label = $TutorialUI/PanelContainer/TutorialText

var current_phase: int = -1
var active_meteor: Node2D = null

func _ready() -> void:
	earth.hp_changed.connect(hud.update_earth_hp)
	player.lives_changed.connect(hud.update_lives)
	player.hp_changed.connect(hud.update_player_hp)
	
	earth.earth_event.connect(hud.show_message)
	player.player_event.connect(hud.show_message) 
	
	hud.update_earth_hp(earth.hp)
	hud.update_lives(player.current_lives)
	hud.update_player_hp(player.current_hp)
	
	if hud.has_method("hide_advanced_elements"):
		hud.hide_advanced_elements()
	
	start_phase_0()

func _process(_delta: float) -> void:
	if current_phase == 1:
		if not is_instance_valid(active_meteor):
			current_phase = -1 
			start_phase_2()
			
	elif current_phase == 3:
		if not is_instance_valid(active_meteor):
			current_phase = -1
			start_phase_4()
			
	elif current_phase == 5:
		if not is_instance_valid(active_meteor):
			current_phase = -1
			start_phase_6()

func start_phase_0() -> void:
	tutorial_text.text = "Вітаємо, пілоте!\nЗахищайте Землю від метеоритів.\n(Рух вперед: W, Стрільба: ЛКМ, Поворот корабля: Мишкою)"
	
	await get_tree().create_timer(7.0).timeout
	
	spawn_tutorial_meteor(false, true)
	current_phase = 1

func start_phase_2() -> void:
	tutorial_text.text = "Лазурні метеорити можна просканувати (підлети до нього).\nЗелені - корисні. Червоні - небезпечні, їх треба знищити!"
	
	await get_tree().create_timer(7.0).timeout
	
	spawn_tutorial_meteor(true, false)
	current_phase = 3

func start_phase_4() -> void:
	tutorial_text.text = "Відмінно! Зелений метеорит приносить ресурси Землі.\nБудьте напоготові, небезпека наближається..."
	
	await get_tree().create_timer(7.0).timeout
	
	spawn_tutorial_meteor(true, true)
	current_phase = 5

func start_phase_6() -> void:
	tutorial_text.text = "Чудова робота!\nВи готові до справжнього бою! Будьте готові до зустрічі з більш небезпечними противниками!"
	
	SaveManager.is_tutorial_done = true
	SaveManager.save_game()
	
	await get_tree().create_timer(10.0).timeout
	
	tutorial_text.text = "Більше інформації можна дізнатися в Довідці."
	
	await get_tree().create_timer(6.0).timeout
	
	get_tree().change_scene_to_file("res://levels/world.tscn")

func spawn_tutorial_meteor(is_scannable: bool, is_dangerous: bool) -> void:
	active_meteor = meteor_scene.instantiate()
	
	var screen_size = get_viewport_rect().size
	active_meteor.global_position = Vector2(screen_size.x / 2, -100)
	
	add_child(active_meteor)
	
	active_meteor.is_scannable = is_scannable
	active_meteor.is_dangerous = is_dangerous 
	
	if is_scannable:
		active_meteor.modulate = Color.AQUA
		active_meteor.get_node("CPUParticles2D").emitting = true
		active_meteor.get_node("CPUParticles2D").color = Color.AQUA
	else:
		active_meteor.modulate = Color.DIM_GRAY
		active_meteor.is_scannable = false
		active_meteor.get_node("CPUParticles2D").emitting = false
