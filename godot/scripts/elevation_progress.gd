extends Area3D

signal progress_changed(progress: float)

@export var world_environment_path: NodePath = NodePath("../WorldEnvironment")
@export var directional_light_path: NodePath = NodePath("../DirectionalLight3D")
@export var start_elevation: float = 0.0
@export var summit_elevation: float = 9.0
@export var blend_speed: float = 2.8

@export var midnight_fog_color := Color(0.12, 0.18, 0.42, 1.0)
@export var morning_fog_color := Color(1.0, 0.72, 0.4, 1.0)
@export var midnight_fog_density: float = 0.045
@export var morning_fog_density: float = 0.012
@export var midnight_light_color := Color(0.34, 0.46, 0.92, 1.0)
@export var morning_light_color := Color(1.0, 0.72, 0.38, 1.0)
@export var midnight_light_energy: float = 0.28
@export var morning_light_energy: float = 1.45

@onready var world_environment: WorldEnvironment = get_node_or_null(world_environment_path) as WorldEnvironment
@onready var directional_light: DirectionalLight3D = get_node_or_null(directional_light_path) as DirectionalLight3D

var _player: Node3D
var _environment: Environment
var _last_emitted_progress := -1.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if world_environment != null:
		_environment = world_environment.environment
		_environment.fog_enabled = true
		_environment.fog_light_color = midnight_fog_color
		_environment.fog_density = midnight_fog_density

	if directional_light != null:
		directional_light.light_color = midnight_light_color
		directional_light.light_energy = midnight_light_energy


func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		return

	var elevation_span := maxf(summit_elevation - start_elevation, 0.001)
	var progress := clampf((_player.global_position.y - start_elevation) / elevation_span, 0.0, 1.0)
	var eased_progress := progress * progress * (3.0 - 2.0 * progress)
	var blend := 1.0 - exp(-blend_speed * delta)

	if _environment != null:
		var target_fog_color := midnight_fog_color.lerp(morning_fog_color, eased_progress)
		var target_fog_density := lerpf(midnight_fog_density, morning_fog_density, eased_progress)
		_environment.fog_light_color = _environment.fog_light_color.lerp(target_fog_color, blend)
		_environment.fog_density = lerpf(_environment.fog_density, target_fog_density, blend)

	if directional_light != null:
		var target_light_color := midnight_light_color.lerp(morning_light_color, eased_progress)
		var target_light_energy := lerpf(midnight_light_energy, morning_light_energy, eased_progress)
		directional_light.light_color = directional_light.light_color.lerp(target_light_color, blend)
		directional_light.light_energy = lerpf(directional_light.light_energy, target_light_energy, blend)

	if absf(progress - _last_emitted_progress) >= 0.01:
		_last_emitted_progress = progress
		progress_changed.emit(progress)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player = body


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
