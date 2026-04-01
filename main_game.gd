extends Node

# 🧱 Constants used to identify tile types in the TileMap
const SNAKE = 0  # Used to mark snake tiles
const APPLE = 1  # Used to mark apple tiles

# 🍏 Current position of the apple on the grid
var apple_pos

# 🐍 Snake body represented as a list of grid positions (Vector2)
# Starts with 3 blocks moving right
var snake_body = [Vector2(5, 10), Vector2(4, 10), Vector2(3, 10)]

# 🧭 Current movement direction of the snake
var snake_direction = Vector2(1, 0)  # Initially moving right

# 🟢 Flag to indicate whether the snake should grow after eating an apple
var add_apple = false

# ⏱ Time interval between snake movements (lower = faster)
var move_interval := 0.2

# ⏳ Timer to track when the snake should move next
var move_timer := 0.0

func _ready():
	# 🎮 Called when the scene loads
	# Place the first apple randomly
	apple_pos = place_apple()

	# 🎵 Play background music using the global MusicManager singleton
	var player = MusicManager.get_node("AudioStreamPlayer")
	if player:
		player.stream = preload("res://Sound/best-game-console-301284.mp3")
		player.play()
	else:
		print("AudioStreamPlayer not found in MusicManager!")

func place_apple() -> Vector2:
	# 🍏 Returns a random position on the grid for the apple
	var x = randi() % 20
	var y = randi() % 20
	return Vector2(x, y)

func draw_apple():
	# 🍎 Draws the apple on the TileMap at its current position
	var coords = Vector2i(apple_pos.x, apple_pos.y)
	$Apple.set_cell(coords, 0, Vector2i(0, 0), 0)

func draw_snake():
	# 🐍 Draws the snake on the TileMap, including head, body, and tail
	for block_index in range(snake_body.size()):
		var block = snake_body[block_index]
		var coords = Vector2i(block.x, block.y)

		if block_index == 0:
			# 🧠 Draw the head based on direction
			var head_dir = direction_to_string(snake_direction)
			var atlas_coords: Vector2i
			match head_dir:
				"right": atlas_coords = Vector2i(2, 0)
				"left": atlas_coords = Vector2i(3, 1)
				"up": atlas_coords = Vector2i(2, 1)
				"down": atlas_coords = Vector2i(3, 0)
				_: atlas_coords = Vector2i(3, 1)
			$Snake.set_cell(coords, 0, atlas_coords, 0)

		elif block_index == snake_body.size() - 1:
			# 🦶 Draw the tail based on direction from second-last block
			var tail_vector = snake_body[snake_body.size() - 2] - snake_body[snake_body.size() - 1]
			var tail_dir = direction_to_string(tail_vector)
			var atlas_coords: Vector2i
			match tail_dir:
				"right": atlas_coords = Vector2i(0, 0)
				"left": atlas_coords = Vector2i(1, 0)
				"up": atlas_coords = Vector2i(1, 1)
				"down": atlas_coords = Vector2i(0, 1)
				_: atlas_coords = Vector2i(0, 0)
			$Snake.set_cell(coords, 0, atlas_coords, 0)

		else:
			# 🧩 Draw body segments based on direction of adjacent blocks
			var previous_block = snake_body[block_index + 1] - block
			var next_block = snake_body[block_index - 1] - block

			if previous_block.x == next_block.x:
				$Snake.set_cell(coords, 0, Vector2i(4, 1), 0)  # Vertical segment
			elif previous_block.y == next_block.y:
				$Snake.set_cell(coords, 0, Vector2i(4, 0), 0)  # Horizontal segment
			else:
				# 🌀 Corner segment — determine which corner based on direction
				if previous_block.x == -1 and next_block.y == -1 or next_block.x == -1 and previous_block.y == -1:
					$Snake.set_cell(coords, 0, Vector2i(6, 1), 0)
				if previous_block.x == -1 and next_block.y == 1 or next_block.x == -1 and previous_block.y == 1:
					$Snake.set_cell(coords, 0, Vector2i(6, 0), 0)
				if previous_block.x == 1 and next_block.y == -1 or next_block.x == 1 and previous_block.y == -1:
					$Snake.set_cell(coords, 0, Vector2i(5, 1), 0)
				if previous_block.x == 1 and next_block.y == 1 or next_block.x == 1 and previous_block.y == 1:
					$Snake.set_cell(coords, 0, Vector2i(5, 0), 0)

func direction_to_string(dir: Vector2) -> String:
	# 🔁 Converts a direction vector into a string label
	if dir == Vector2(1, 0): return "right"
	elif dir == Vector2(-1, 0): return "left"
	elif dir == Vector2(0, -1): return "up"
	elif dir == Vector2(0, 1): return "down"
	return "right"

func move_snake():
	# 🐍 Moves the snake forward by one block
	delete_tiles(SNAKE)  # Clear old snake tiles
	var body_copy = snake_body.duplicate()
	var new_head = body_copy[0] + snake_direction
	body_copy.insert(0, new_head)  # Add new head

	if not add_apple:
		body_copy.pop_back()  # Remove tail unless apple was eaten
	else:
		add_apple = false  # Reset flag

	snake_body = body_copy  # Update snake body

func delete_tiles(id: int):
	# 🧹 Removes all tiles of a given type from the TileMap
	var cells = $Snake.get_used_cells_by_id(id)
	for cell in cells:
		$Snake.set_cell(Vector2i(cell.x, cell.y), -1, Vector2i(0, 0), 0)

func _input(event) -> void:
	# 🎮 Handles player input to change snake direction
	if Input.is_action_just_pressed("move_up") and snake_direction != Vector2(0, 1):
		snake_direction = Vector2(0, -1)
	if Input.is_action_just_pressed("move_right") and snake_direction != Vector2(-1, 0):
		snake_direction = Vector2(1, 0)
	if Input.is_action_just_pressed("move_left") and snake_direction != Vector2(1, 0):
		snake_direction = Vector2(-1, 0)
	if Input.is_action_just_pressed("move_down") and snake_direction != Vector2(0, -1):
		snake_direction = Vector2(0, 1)

func check_apple_eaten():
	# 🍽 Checks if the snake's head is on the apple
	if apple_pos == snake_body[0]:
		$Apple.set_cell(Vector2i(apple_pos.x, apple_pos.y), -1, Vector2i(0, 0), 0)
		apple_pos = place_apple()
		add_apple = true
		get_tree().call_group("ScoreGroup", "update_score", snake_body.size())
		$crunchSound.play()
		move_interval = max(0.05, 0.2 - (snake_body.size() - 3) * 0.005)  # Speed up as snake grows

func check_game_over():
	# 💀 Checks for collision with walls or self
	var head = snake_body[0]
	if head.x > 20 or head.x < 0 or head.y < 0 or head.y > 20:
		show_game_over()
	for block in snake_body.slice(1, snake_body.size()):
		if block == head:
			show_game_over()

# 🪦 Reference to Game Over screen instance (prevents duplicates)
var game_over_screen

func show_game_over():
	# 🛑 Displays the Game Over screen and stops gameplay
	if game_over_screen:
		return  # Already showing

	MusicManager.stop_music()  # Stop background music

	var score_node = get_node("Score")
	var final_score = score_node.get_current_score()
	var high_score = score_node.get_high_score()

	game_over_screen = preload("res://game_over_screen.tscn").instantiate()
	game_over_screen.set_score(final_score, high_score)
	get_tree().root.add_child(game_over_screen)
	# 🛑 Hide gameplay elements when game over screen is shown
	$Snake.hide()        # Hide the snake TileMap
	$Apple.hide()        # Hide the apple TileMap
	score_node.hide()    # Hide the score display node
	
func reset():
	# 🍏 Clear the old apple tile from the grid
	$Apple.set_cell(Vector2i(apple_pos.x, apple_pos.y), -1, Vector2i(0, 0), 0)

	# 🐍 Reset snake body and movement direction
	snake_body = [Vector2(5, 10), Vector2(4, 10), Vector2(3, 10)]
	snake_direction = Vector2(1, 0)

	# ⏱ Reset movement timing
	move_timer = 0.0
	move_interval = 0.2

	# 🍎 Place a new apple
	apple_pos = place_apple()

	# 🧮 Reset score to zero
	get_tree().call_group("ScoreGroup", "update_score", 0)

	# 👁️ Show gameplay elements again
	$Snake.show()
	$Apple.show()
	get_node("Score").show()

	# 🖼️ Redraw snake and apple immediately
	draw_snake()
	draw_apple()
	
func _process(delta: float) -> void:
	move_timer += delta  # Accumulate time

	if move_timer >= move_interval:
		move_timer = 0.0  # Reset timer
		move_snake()      # Move snake forward
		draw_apple()      # Redraw apple
		draw_snake()      # Redraw snake
		check_apple_eaten()  # Check if apple was eaten
		check_game_over()    # Check for collisions

	# 🧠 Prevent apple from spawning inside the snake
	if apple_pos in snake_body:
		apple_pos = place_apple()
