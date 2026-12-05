extends Area3D

signal pad_activated(body: Node3D)

@export var upward_velocity_boost: float = 16.0
@export var launch_cooldown: float = 0.2

@onready var visual_root: Node3D = $VisualRoot

var _last_launch_msec: int = -1000000
var _feedback_tween: Tween


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func get_interaction_prompt() -> String:
	return "[E] Activate bounce pad"


func interact(player: Node3D) -> void:
	_activate(player)


func _on_body_entered(body: Node3D) -> void:
	_activate(body)


func _activate(body: Node3D) -> void:
	if not body.has_method("launch_from_bounce_pad"):
		return

	var now := Time.get_ticks_msec()
	if now - _last_launch_msec < int(launch_cooldown * 1000.0):
		return

	_last_launch_msec = now
	body.call("launch_from_bounce_pad", upward_velocity_boost)
	pad_activated.emit(body)
	_play_feedback()


func _play_feedback() -> void:
	if _feedback_tween != null and _feedback_tween.is_running():
		_feedback_tween.kill()

	visual_root.scale = Vector3.ONE
	_feedback_tween = create_tween()
	_feedback_tween.tween_property(visual_root, "scale", Vector3(1.18, 0.68, 1.18), 0.08)
	_feedback_tween.tween_property(visual_root, "scale", Vector3(0.92, 1.18, 0.92), 0.12)
	_feedback_tween.tween_property(visual_root, "scale", Vector3.ONE, 0.14)
