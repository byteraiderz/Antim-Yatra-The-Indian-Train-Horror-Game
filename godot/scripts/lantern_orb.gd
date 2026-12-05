extends CharacterBody3D

signal recalled
signal bounced(surface_normal: Vector3)

@export_range(0.0, 1.0, 0.01) var bounce_restitution: float = 0.72
@export var recall_speed: float = 18.0

@onready var lantern_light: OmniLight3D = $OmniLight3D

var _gravity: float = 18.0
var _recall_target: Node3D


func _ready() -> void:
	add_to_group("lantern_orbs")
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))


func launch(initial_velocity: Vector3) -> void:
	velocity = initial_velocity


func recall_to(target: Node3D) -> void:
	_recall_target = target


func activate_recall_light() -> void:
	lantern_light.visible = true
	lantern_light.light_energy = 4.8
	lantern_light.omni_range = 10.0


func _physics_process(delta: float) -> void:
	if is_instance_valid(_recall_target):
		global_position = global_position.move_toward(_recall_target.global_position, recall_speed * delta)
		if global_position.distance_to(_recall_target.global_position) <= 0.45:
			recalled.emit()
			queue_free()
		return

	_recall_target = null
	velocity.y -= _gravity * delta

	var collision := move_and_collide(velocity * delta)
	if collision != null:
		var normal := collision.get_normal()
		velocity = velocity.bounce(normal) * bounce_restitution
		bounced.emit(normal)
