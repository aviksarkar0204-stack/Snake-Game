extends Control

func _ready():
	# When the main menu loads, play the main theme music using MusicManager.
	var player = MusicManager.get_node("AudioStreamPlayer")
	if player:
		player.stream = preload("res://Sound/Snake III - Main Theme.mp3")
		player.play()
	else:
		print("AudioStreamPlayer not found in MusicManager!")

func _on_play_button_pressed() -> void:
	# When the player clicks "Play", switch to the main game scene.
	get_tree().change_scene_to_file("res://main_game.tscn")

func _on_quit_button_pressed() -> void:
	# When the player clicks "Quit", exit the game.
	get_tree().quit()
