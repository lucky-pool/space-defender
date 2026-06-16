extends Node2D

@export var enemy_scenes: Array[PackedScene]
@export var boss_scene: PackedScene

var spawn_radius: float = 1200.0
var score: int = 0

var current_wave: int = 0
var enemies_spawned_in_wave: int = 0
var enemies_defeated_in_wave: int = 0
var total_enemies_in_wave: int = 0
var is_spawning: bool = false
var is_match_ended: bool = false

var waves: Array[Dictionary] = [
	{"count": 25, "spawn_time": 1.5, "pool": [0]},                   
	{"count": 35, "spawn_time": 1.3, "pool": [0, 0, 0, 1]},          
	{"count": 45, "spawn_time": 1.2, "pool": [0, 0, 1]},             
	{"count": 50, "spawn_time": 1.1, "pool": [0, 0, 1, 1, 2]},       
	{"count": 60, "spawn_time": 1.0, "pool": [0, 1, 2]},             
	{"count": 60, "spawn_time": 0.9, "pool": [0, 0, 1, 2, 2, 3]},    
	{"count": 75, "spawn_time": 0.8, "pool": [0, 1, 2, 3]},          
	{"count": 90, "spawn_time": 0.7, "pool": [1, 2, 2, 3, 3]},       
	{"count": 1,  "spawn_time": 1.0, "pool": [-1], "is_boss": true}  
]

@onready var hud = $HUD
@onready var earth = $Earth
@onready var player = $Player

func _ready() -> void:
	MusicController.play_battle_music()
	earth.hp_changed.connect(hud.update_earth_hp)
	player.lives_changed.connect(hud.update_lives)
	player.hp_changed.connect(hud.update_player_hp)
	player.game_over_triggered.connect(_on_game_over)
	earth.game_over_triggered.connect(_on_game_over) 
	
	earth.earth_event.connect(hud.show_message)
	player.player_event.connect(hud.show_message) 
	
	player.shield_changed.connect(hud.update_ship_shield)
	earth.shield_changed.connect(hud.update_earth_shield)
	
	hud.update_earth_hp(earth.hp)
	hud.update_lives(player.current_lives)
	hud.update_player_hp(player.current_hp)
	hud.update_score(SaveManager.total_score)
	hud.update_ship_shield(player.current_shield)
	hud.update_earth_shield(earth.current_shield)
	
	await get_tree().create_timer(2.0).timeout
	start_next_wave()

func start_next_wave() -> void:
	current_wave += 1
	
	if current_wave > waves.size():
		hud.show_message("ГРУ ПРОЙДЕНО! ВИ ЗАХИСТИЛИ ЗЕМЛЮ!", Color.GOLD)
		return
		
	var wave_data = waves[current_wave - 1]
	
	if wave_data.get("is_boss", false):
		start_boss_fight()
		return
		
	total_enemies_in_wave = wave_data["count"]
	enemies_spawned_in_wave = 0
	enemies_defeated_in_wave = 0
	$SpawnTimer.wait_time = wave_data["spawn_time"]
	
	hud.show_message("ХВИЛЯ " + str(current_wave) + " ПОЧИНАЄТЬСЯ!", Color.YELLOW)
	
	await get_tree().create_timer(3.0).timeout
	is_spawning = true
	$SpawnTimer.start()

func start_boss_fight() -> void:
	hud.show_message("УВАГА! НАБЛИЖАЄТЬСЯ КРИТИЧНА ЗАГРОЗА!", Color.RED)
	
	if boss_scene != null:
		var boss = boss_scene.instantiate()
		
		var screen_center_x = get_viewport_rect().size.x / 2.0
		boss.global_position = Vector2(screen_center_x, -150)
		
		boss.meteor_event.connect(hud.show_message)
		boss.score_gained.connect(add_score)
		boss.boss_defeated.connect(_on_boss_defeated)
		
		add_child(boss)

func _on_boss_defeated() -> void:
	if is_match_ended: return 
	is_match_ended = true
	
	hud.show_message("ПЕРЕМОГА! ВИ ВРЯТУВАЛИ ЗЕМЛЮ!", Color.GOLD)
	SaveManager.total_score += 500 
	save_progress()
	
	await get_tree().create_timer(4.0).timeout
	
	get_tree().paused = true
	hud.show_victory()

func _on_enemy_defeated() -> void:
	if not is_inside_tree():
		return
		
	enemies_defeated_in_wave += 1
	
	if not is_spawning and enemies_defeated_in_wave >= total_enemies_in_wave:
		hud.show_message("ХВИЛЮ " + str(current_wave) + " ВІДБИТО!", Color.GREEN)
		
		await get_tree().create_timer(5.0).timeout
		start_next_wave()

func _on_spawn_timer_timeout() -> void:
	if not is_spawning or enemy_scenes.is_empty():
		return
		
	var wave_data = waves[current_wave - 1]
	var pool: Array = wave_data["pool"]
	
	var scene_index = pool.pick_random()
	
	if scene_index >= enemy_scenes.size():
		scene_index = 0
		
	var enemy = enemy_scenes[scene_index].instantiate()
	
	var center = get_viewport_rect().size / 2.0
	var random_angle = randf() * TAU 
	var spawn_pos = center + Vector2(cos(random_angle), sin(random_angle)) * spawn_radius
	enemy.global_position = spawn_pos
	
	if enemy.has_signal("meteor_event"):
		enemy.meteor_event.connect(hud.show_message)
	if enemy.has_signal("score_gained"):
		enemy.score_gained.connect(add_score)
		
	enemy.tree_exited.connect(_on_enemy_defeated)
	
	add_child(enemy)
	
	enemies_spawned_in_wave += 1
	
	if enemies_spawned_in_wave >= total_enemies_in_wave:
		is_spawning = false
		$SpawnTimer.stop()

func add_score(amount: int) -> void:
	SaveManager.total_score += amount 
	hud.update_score(SaveManager.total_score)
	
func save_progress() -> void:
	SaveManager.save_game()
	
func _on_game_over() -> void:
	if is_match_ended: return 
	is_match_ended = true
	
	save_progress()
	hud.show_game_over()
