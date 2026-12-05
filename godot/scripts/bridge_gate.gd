extends Node3D

signal progress_updated(rung_count: int, required_count: int)
signal bridge_gate_opened

@export_range(1, 3, 1) var required_bells: int = 3
@export var open_height: float = 3.2
@export var open_duration: float = 1.1

@onready var gate_panel: Node3D = $GatePanel
@onready var gate_blocker: CollisionShape3D = $GateBlocker/CollisionShape3D

var _rung_indices: Dictionary = {}
var _is_open := false


func _ready() -> void:
	call_deferred("_connect_bells")


func _connect_bells() -> void:
	for bell in get_tree().get_nodes_in_group("signal_bells"):
		if bell.has_signal("rung"):
			bell.connect("rung", Callable(self, "_on_bell_rung"))


func _on_bell_rung(memory_index: int) -> void:
	if _is_open or _rung_indices.has(memory_index):
		return

	_rung_indices[memory_index] = true
	progress_updated.emit(_rung_indices.size(), required_bells)
	_show_player_message("Memory bells: " + str(_rung_indices.size()) + "/" + str(required_bells), 1.5)

	if _rung_indices.size() >= required_bells:
		_open_gate()


func _open_gate() -> void:
	_is_open = true
	gate_blocker.set_deferred("disabled", true)

	var tween := create_tween()
	var panel_tweener := tween.tween_property(
		gate_panel,
		"position:y",
		gate_panel.position.y + open_height,
		open_duration
	)
	panel_tweener.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.finished.connect(_on_gate_open_animation_finished)


func _on_gate_open_animation_finished() -> void:
	bridge_gate_opened.emit()
	_show_player_message("The bridge gate opens.", 2.0)


func _show_player_message(message: String, duration: float) -> void:
	for player in get_tree().get_nodes_in_group("player"):
		if player.has_method("show_story_message"):
			player.call("show_story_message", message, duration)
			return
