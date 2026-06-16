extends Control

@onready var high_score_label = $HighScoreLabel

func _ready() -> void:
	MusicController.play_menu_music()
	high_score_label.text = "ДОСТУПНО ОЧОК: " + str(SaveManager.total_score)

func _on_start_button_pressed() -> void:
	MusicController.play_click()
	
	if SaveManager.is_tutorial_done:
		get_tree().change_scene_to_file("res://levels/world.tscn")
	else:
		get_tree().change_scene_to_file("res://levels/tutorial_level.tscn")

func _on_upgrade_button_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/upgrade_menu.tscn")
	MusicController.play_click()

func _on_settings_button_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/settings_menu.tscn")
	MusicController.play_click()

func _on_exit_button_pressed() -> void:
	MusicController.play_click()
	get_tree().quit()


func _on_info_button_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/codex.tscn")
	MusicController.play_click()
