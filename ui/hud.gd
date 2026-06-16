extends CanvasLayer

@onready var earth_hp_bar = $EarthHPBar
@onready var player_hp_bar = $PlayerHPBar
@onready var lives_container = $LivesContainer
@onready var event_log_label = $EventLogLabel
@onready var score_label = $ScoreLabel
@onready var ship_shield_label = $ShipShieldLabel
@onready var earth_shield_label = $EarthShieldLabel

@onready var game_over_screen = $GameOverScreen
@onready var victory_screen = $VictoryScreen
@onready var pause_menu = $PauseMenu 


func update_score(new_score: int) -> void:
	score_label.text = "РАХУНОК: " + str(new_score)

func update_earth_hp(new_hp: int) -> void:
	earth_hp_bar.value = new_hp

func update_lives(new_lives: int) -> void:
	var life_icons = lives_container.get_children()
	var lost_lives = life_icons.size() - new_lives
	
	for i in range(life_icons.size()):
		life_icons[i].visible = i >= lost_lives

func update_player_hp(new_hp: int) -> void:
	player_hp_bar.value = new_hp

func show_message(text: String, color: Color) -> void:
	event_log_label.text = text
	event_log_label.modulate = color 
	
	var tween = create_tween()
	tween.tween_property(event_log_label, "modulate:a", 1.0, 0.1)
	tween.tween_property(event_log_label, "modulate:a", 0.0, 1.0).set_delay(2.0)


func show_game_over() -> void:
	game_over_screen.visible = true

func _on_play_again_button_pressed() -> void:
	MusicController.play_click()
	get_tree().paused = false 
	get_tree().reload_current_scene()

func _on_return_menu_button_pressed() -> void:
	MusicController.play_click()
	get_tree().paused = false 
	SaveManager.save_game() 
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")


func _on_pause_button_pressed() -> void:
	if game_over_screen.visible or (victory_screen != null and victory_screen.visible):
		return
	MusicController.play_click()
	get_tree().paused = true
	pause_menu.show()

func _on_resume_button_pressed() -> void:
	MusicController.play_click()
	get_tree().paused = false
	pause_menu.hide()

func _on_menu_button_pressed() -> void:
	MusicController.play_click()
	get_tree().paused = false 
	SaveManager.save_game() 
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")

func _input(event: InputEvent) -> void:
	if game_over_screen.visible or (victory_screen != null and victory_screen.visible):
		return
		
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused:
			_on_resume_button_pressed()
		else:
			_on_pause_button_pressed()

func update_ship_shield(amount: int) -> void:
	if amount > 0:
		ship_shield_label.text = "ЩИТ КОРАБЛЯ: " + str(amount)
		ship_shield_label.visible = true
	else:
		ship_shield_label.visible = false 

func update_earth_shield(amount: int) -> void:
	if amount > 0:
		earth_shield_label.text = "ЩИТ ЗЕМЛІ: " + str(amount)
		earth_shield_label.visible = true
	else:
		earth_shield_label.visible = false
		
func hide_advanced_elements() -> void:
	$EarthShieldLabel.visible = false
	$ShipShieldLabel.visible = false
	$ScoreLabel.visible = false
	pass 

func show_victory() -> void:
	victory_screen.visible = true
