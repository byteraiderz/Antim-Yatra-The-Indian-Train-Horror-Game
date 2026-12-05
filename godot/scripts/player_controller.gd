extends CharacterBody3D

signal interaction_prompt_changed(prompt: String)
signal lantern_enabled

@export var move_speed: float = 7.0
@export var acceleration: float = 28.0
@export var deceleration: float = 36.0
@export var jump_velocity: float = 6.5
@export var mouse_sensitivity: float = 0.002
@export var throw_speed: float = 17.0
@export var lantern_orb_scene: PackedScene = preload("res://scenes/lantern_orb.tscn")

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractRayCast3D
@onready var interaction_blocker_ray: RayCast3D = $Head/Camera3D/InteractionBlockerRayCast3D
@onready var handheld_lantern_light: OmniLight3D = $Head/Camera3D/LanternLight
@onready var prompt_label: Label = $HUD/InteractionPrompt
@onready var story_label: Label = $HUD/StoryMessage

var _gravity: float = 18.0
var _jump_requested := false
var _last_prompt := ""
var _active_orb: CharacterBody3D
var _lantern_unlocked := false
var _held_lantern_light_enabled := false
var _forced_return_active := false
var _return_start := Vector3.ZERO
var _return_target := Vector3.ZERO
var _return_elapsed := 0.0
var _return_duration := 0.9
var _return_bounce_height := 0.8
var _message_tween: Tween


func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	interaction_ray.add_exception(self)
	interaction_blocker_ray.add_exception(self)
	_set_held_lantern_light(false)
	_update_interaction_prompt()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))
		return

	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			_throw_lantern()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_recall_or_toggle_lantern_light()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = (
				Input.MOUSE_MODE_VISIBLE
				if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
				else Input.MOUSE_MODE_CAPTURED
			)
		elif event.physical_keycode == KEY_SPACE:
			_jump_requested = true
		elif event.physical_keycode == KEY_E:
			_interact()


func _physics_process(delta: float) -> void:
	if _forced_return_active:
		_advance_forced_return(delta)
		_jump_requested = false
		_update_interaction_prompt()
		return

	var move_input := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	)
	move_input = move_input.limit_length()

	var local_direction := Vector3(move_input.x, 0.0, move_input.y)
	var desired_horizontal := (global_transform.basis * local_direction).normalized() * move_speed
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	var rate := acceleration if move_input.length_squared() > 0.0 else deceleration
	horizontal = horizontal.move_toward(desired_horizontal, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	if is_on_floor():
		if velocity.y < 0.0:
			velocity.y = 0.0
		if _jump_requested:
			velocity.y = jump_velocity
	else:
		velocity.y -= _gravity * delta

	_jump_requested = false
	move_and_slide()
	_update_interaction_prompt()


func launch_from_bounce_pad(upward_velocity_boost: float) -> void:
	velocity.y = maxf(velocity.y, upward_velocity_boost)
	_jump_requested = false


func enable_lantern() -> void:
	if _lantern_unlocked:
		return
	_lantern_unlocked = true
	lantern_enabled.emit()


func return_to_seat(target_position: Vector3, duration: float = 0.9, bounce_height: float = 0.8) -> void:
	_forced_return_active = true
	_return_start = global_position
	_return_target = target_position
	_return_elapsed = 0.0
	_return_duration = maxf(duration, 0.1)
	_return_bounce_height = maxf(bounce_height, 0.0)
	velocity = Vector3.ZERO


func _advance_forced_return(delta: float) -> void:
	_return_elapsed += delta
	var progress := clampf(_return_elapsed / _return_duration, 0.0, 1.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	global_position = _return_start.lerp(_return_target, eased)
	global_position.y += sin(progress * PI) * _return_bounce_height

	if progress >= 1.0:
		global_position = _return_target
		velocity = Vector3.ZERO
		_forced_return_active = false


func show_story_message(message: String, duration: float = 2.6) -> void:
	if _message_tween != null and _message_tween.is_running():
		_message_tween.kill()

	story_label.text = message
	story_label.visible = true
	story_label.modulate = Color(1.0, 1.0, 1.0, 1.0)

	_message_tween = create_tween()
	_message_tween.tween_interval(duration)
	_message_tween.tween_property(story_label, "modulate:a", 0.0, 0.3)
	_message_tween.tween_callback(_hide_story_message)


func _hide_story_message() -> void:
	story_label.visible = false
	story_label.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _interact() -> void:
	if _forced_return_active:
		return

	interaction_ray.force_raycast_update()
	interaction_blocker_ray.force_raycast_update()
	var target := _get_interactable()
	if target != null:
		target.call("interact", self)


func _get_interactable() -> Node:
	if not interaction_ray.is_colliding():
		return null

	var target := interaction_ray.get_collider() as Node
	if target == null or not target.is_in_group("interactable"):
		return null
	if not target.has_method("interact"):
		return null
	if _interaction_is_blocked():
		return null
	return target


func _interaction_is_blocked() -> bool:
	if not interaction_blocker_ray.is_colliding():
		return false

	var target_distance := camera.global_position.distance_to(interaction_ray.get_collision_point())
	var blocker_distance := camera.global_position.distance_to(interaction_blocker_ray.get_collision_point())
	return blocker_distance + 0.05 < target_distance


func _update_interaction_prompt() -> void:
	var prompt := ""
	var target := _get_interactable()
	if target != null:
		if target.has_method("get_interaction_prompt"):
			prompt = str(target.call("get_interaction_prompt"))
		else:
			prompt = "[E] Interact"

	if prompt == _last_prompt:
		return

	_last_prompt = prompt
	prompt_label.text = prompt
	prompt_label.visible = not prompt.is_empty()
	interaction_prompt_changed.emit(prompt)


func _throw_lantern() -> void:
	if not _lantern_unlocked:
		show_story_message("Find the pocket lantern first.", 1.6)
		return
	if _forced_return_active or is_instance_valid(_active_orb):
		return

	var orb := lantern_orb_scene.instantiate() as CharacterBody3D
	if orb == null:
		return

	get_tree().current_scene.add_child(orb)
	orb.global_position = camera.global_position - camera.global_basis.z * 0.8
	orb.add_collision_exception_with(self)
	orb.connect("recalled", Callable(self, "_on_lantern_recalled"))
	orb.call("launch", -camera.global_basis.z * throw_speed)
	_active_orb = orb
	_set_held_lantern_light(false)


func _recall_or_toggle_lantern_light() -> void:
	if not _lantern_unlocked:
		show_story_message("Find the pocket lantern first.", 1.6)
		return

	if is_instance_valid(_active_orb):
		_active_orb.call("activate_recall_light")
		_active_orb.call("recall_to", camera)
		_set_held_lantern_light(false)
		return

	_set_held_lantern_light(not _held_lantern_light_enabled)


func _set_held_lantern_light(enabled: bool) -> void:
	_held_lantern_light_enabled = enabled
	handheld_lantern_light.visible = enabled
	if enabled:
		handheld_lantern_light.light_energy = 3.2
		handheld_lantern_light.omni_range = 8.0


func _on_lantern_recalled() -> void:
	_active_orb = null
	_set_held_lantern_light(true)
