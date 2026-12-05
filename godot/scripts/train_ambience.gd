extends Node

const TRAIN_AMBIENCE_PATH: String = "res://assets/audio/train_running_ambience.mp3"
const TRAIN_AMBIENCE_VOLUME_DB: float = 0.0

var _player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var ambience := load(TRAIN_AMBIENCE_PATH) as AudioStreamMP3
	if ambience == null:
		push_error("Could not load train ambience: %s" % TRAIN_AMBIENCE_PATH)
		return

	ambience.loop = true
	_player = AudioStreamPlayer.new()
	_player.name = "TrainRunningAmbiencePlayer"
	_player.stream = ambience
	_player.volume_db = TRAIN_AMBIENCE_VOLUME_DB
	_player.bus = "Master"
	add_child(_player)
	_player.play()


func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
