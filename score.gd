extends Node2D

# Stores the current score during gameplay.
var current_score := 0

# Stores the highest score achieved across sessions.
var high_score := 0

# File path where the high score is saved.
const SAVE_PATH := "user://high_score.txt"

func _ready():
	# Load the saved high score when the game starts.
	load_high_score()
	print("Save path:", OS.get_user_data_dir())  # Debug: show where the file is stored.

func update_score(snake_length):
	# Update the current score based on snake length.
	current_score = snake_length - 2  # Subtract 2 because initial snake has 3 blocks.
	$ScoreText.text = str(current_score)

	# If the current score beats the high score, update and save it.
	if current_score > high_score:
		high_score = current_score
		$HighScoreText.text = str(high_score)
		save_high_score()

func save_high_score():
	# Save the high score to disk.
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_line(str(high_score))
	print("Saved high score:", high_score)

func load_high_score():
	# Load the high score from disk if the file exists.
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		high_score = int(file.get_line())
		$HighScoreText.text = str(high_score)
	else:
		high_score = 0
		$HighScoreText.text = "0"

func get_current_score() -> int:
	# Return the current score.
	return current_score

func get_high_score() -> int:
	# Return the high score.
	return high_score
