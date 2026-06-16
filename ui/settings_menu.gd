extends Control

var master_bus = AudioServer.get_bus_index("Master")
var music_bus = AudioServer.get_bus_index("Music")
var sfx_bus = AudioServer.get_bus_index("SFX")

func _ready() -> void:
	$VBoxContainer/MasterSlider.value = SaveManager.master_volume
	$VBoxContainer/MusicSlider.value = SaveManager.music_volume
	$VBoxContainer/SFXSlider.value = SaveManager.sfx_volume
	
	$VBoxContainer/FullscreenCheck.button_pressed = SaveManager.is_fullscreen
	$VBoxContainer/ShakeCheck.button_pressed = SaveManager.is_shake_enabled


func _on_master_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(value))
	SaveManager.master_volume = value

func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(value))
	SaveManager.music_volume = value

func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(value))
	SaveManager.sfx_volume = value
	
	if not MusicController.click_player.playing:
		MusicController.play_click()


func _on_fullscreen_check_toggled(toggled_on: bool) -> void:
	MusicController.play_click()
	SaveManager.is_fullscreen = toggled_on 
	
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var screen_size = DisplayServer.screen_get_size()
		var window_size = DisplayServer.window_get_size()
		@warning_ignore("integer_division")
		DisplayServer.window_set_position((screen_size / 2) - (window_size / 2))


func _on_shake_check_toggled(toggled_on: bool) -> void:
	MusicController.play_click()
	SaveManager.is_shake_enabled = toggled_on 


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")
	MusicController.play_click()
	SaveManager.save_game() 
	queue_free()
