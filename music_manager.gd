extends Node

# This variable holds the AudioStreamPlayer instance that plays background music globally.
var music_player: AudioStreamPlayer

func _ready():
	# Create a new AudioStreamPlayer node when MusicManager is initialized.
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"  # Optional: name it for clarity in the scene tree.
	add_child(music_player)  # Add it as a child so it can play audio.

func play_music(path: String):
	# Stop any currently playing music before starting new one.
	stop_music()
	# Load the new music file from the given path.
	music_player.stream = load(path)
	# Start playing the new music.
	music_player.play()

func stop_music():
	# If music is currently playing, stop it.
	if music_player.playing:
		music_player.stop()
		# Clear the stream to prevent lingering playback or accidental reuse.
		music_player.stream = null
