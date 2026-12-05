extends Area3D

signal rotated(new_y_degrees: float)

@export var rotation_step_degrees: float = 45.0
@export var rotation_duration: float = 0.28

@onready var mirror_visual: Node3D = $VisualRoot

var _is_rotating := false


func get_interaction_prompt() -> String:
	return "[E] Rotate mirror 45 degrees"


func interact(_player: Node3D) -> void:
	if _is_rotating:
		return

	_is_rotating = true
	var target_y := mirror_visual.rotation_degrees.y + rotation_step_degrees
	var tween := create_tween()
	var rotation_tweener := tween.tween_property(
		mirror_visual,
		"rotation_degrees:y",
		target_y,
		rotation_duration
	)
	rotation_tweener.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_on_rotation_finished.bind(target_y))


func _on_rotation_finished(target_y: float) -> void:
	_is_rotating = false
	rotated.emit(target_y)
