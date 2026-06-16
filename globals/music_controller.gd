extends Node

var menu_music = preload("res://audio/mainMenuMusic.wav") 
var battle_music = preload("res://audio/battleMusic.wav") 

@onready var player = $MusicSounds
@onready var click_player = $ClickSound
@onready var powerup_player = $PowerUpSound
	
func play_powerup() -> void:
	powerup_player.play()

func play_click() -> void:
	click_player.play()

func play_menu_music() -> void:
	if player.stream == menu_music and player.playing:
		return 
		
	player.stream = menu_music
	player.play()

func play_battle_music() -> void:
	if player.stream == battle_music and player.playing:
		return
		
	player.stream = battle_music
	player.play()
	
func stop_music() -> void:
	player.stop()
