extends Area3D

signal rung(memory_index: int)

@export_range(1, 3, 1) var memory_index: int = 1
@export var warm_light_energy: float = 2.2

@onready var bell_light: OmniLight3D = $VisualRoot/OmniLight3D
@onready var bell_sound: AudioStreamPlayer3D = $BellSound
@onready var visual_root: Node3D = $VisualRoot

var _has_rung := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _has_rung or not body.is_in_group("lantern_orbs"):
		return

	_has_rung = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	bell_sound.play()
	rung.emit(memory_index)
	_play_warm_flash()


func _play_warm_flash() -> void:
	var tween := create_tween()
	tween.tween_property(bell_light, "light_energy", warm_light_energy, 0.12)
	tween.tween_property(bell_light, "light_energy", 0.55, 0.9)
	tween.parallel().tween_property(visual_root, "scale", Vector3(1.14, 0.86, 1.14), 0.12)
	tween.tween_property(visual_root, "scale", Vector3.ONE, 0.22)
