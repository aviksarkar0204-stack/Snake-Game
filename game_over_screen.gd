extends Control

func _ready():
	# When the Game Over screen loads, play the death/game over music.
	var death_music = preload("res://Sound/game-over-arcade-6435.mp3")
	var music_player = AudioStreamPlayer.new()
	music_player.stream = death_music
	add_child(music_player)
	music_player.play()

func set_score(score: int, high_score: int) -> void:
	# Update the score labels with the final score and high score.
	$ScoreLabel.text = "Score: " + str(score)
	$HighScoreLabel.text = "High Score: " + str(high_score)

func _on_restart_button_pressed() -> void:
	# When "Restart" is clicked, find the MainGame node and call its reset function.
	print("Root children:", get_tree().get_root().get_children())
	var main_game = get_tree().get_root().get_node("MainGame")
	if main_game:
		main_game.call("reset")
	else:
		print("MainGame not found!")

	# Remove the Game Over screen from the scene tree.
	queue_free()

func _on_quit_button_pressed() -> void:
	# When "Quit" is clicked, return to the main menu scene.
	get_tree().change_scene_to_file("res://main_menu.tscn")
