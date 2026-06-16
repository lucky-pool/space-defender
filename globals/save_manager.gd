extends Node

const SAVE_PATH = "user://savegame.ini"

var total_score: int = 0 
var is_tutorial_done: bool = false
var unlocked_upgrades: Array = []
var active_weapon_format: String = ""

var is_shake_enabled: bool = true
var is_fullscreen: bool = false
var master_volume: float = 1.0
var music_volume: float = 1.0
var sfx_volume: float = 1.0

var score_multiplier: int = 1

func _ready() -> void:
	load_game()
	apply_settings()

func save_game() -> void:
	var config = ConfigFile.new()
	
	config.set_value("Progress", "total_score", total_score)
	config.set_value("Progress", "is_tutorial_done", is_tutorial_done)
	config.set_value("Progress", "unlocked_upgrades", unlocked_upgrades)
	config.set_value("Progress", "active_weapon_format", active_weapon_format)
	
	config.set_value("Settings", "is_shake_enabled", is_shake_enabled)
	config.set_value("Settings", "is_fullscreen", is_fullscreen)
	config.set_value("Settings", "master_volume", master_volume)
	config.set_value("Settings", "music_volume", music_volume)
	config.set_value("Settings", "sfx_volume", sfx_volume)
	
	config.save(SAVE_PATH)

func load_game() -> void:
	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	if err == OK:
		total_score = config.get_value("Progress", "total_score", 0)
		is_tutorial_done = config.get_value("Progress", "is_tutorial_done", false)
		unlocked_upgrades = config.get_value("Progress", "unlocked_upgrades", [])
		active_weapon_format = config.get_value("Progress", "active_weapon_format", "")
		
		is_shake_enabled = config.get_value("Settings", "is_shake_enabled", true)
		is_fullscreen = config.get_value("Settings", "is_fullscreen", false)
		master_volume = config.get_value("Settings", "master_volume", 1.0)
		music_volume = config.get_value("Settings", "music_volume", 1.0)
		sfx_volume = config.get_value("Settings", "sfx_volume", 1.0)

func apply_settings() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(sfx_volume))
	
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var screen_size = DisplayServer.screen_get_size()
		var window_size = DisplayServer.window_get_size()
		@warning_ignore("integer_division")
		DisplayServer.window_set_position((screen_size / 2) - (window_size / 2))
