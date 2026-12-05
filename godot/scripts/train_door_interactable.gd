extends Area3D
class_name TrainDoorInteractable

const DOOR_COLLISION_LAYER := 1
const INTERACTABLE_COLLISION_LAYER := 2

var _door_pivot: Node3D
var _closed_rotation := Vector3.ZERO
var _open_rotation := Vector3.ZERO
var _is_open := false
var _is_animating := false
var _door_body: AnimatableBody3D


func configure(
	door_pivot: Node3D,
	door_visual: MeshInstance3D,
	local_bounds: AABB,
	opening_direction: float
) -> void:
	_door_pivot = door_pivot
	_closed_rotation = door_pivot.rotation
	_open_rotation = _closed_rotation + Vector3(0.0, deg_to_rad(96.0 * opening_direction), 0.0)
	collision_layer = INTERACTABLE_COLLISION_LAYER
	add_to_group("interactable")

	var padded_size := local_bounds.size + Vector3(0.18, 0.04, 0.08)
	var area_shape := CollisionShape3D.new()
	area_shape.name = "InteractionShape"
	var area_box := BoxShape3D.new()
	area_box.size = padded_size
	area_shape.shape = area_box
	area_shape.position = local_bounds.get_center()
	add_child(area_shape)

	_door_body = AnimatableBody3D.new()
	_door_body.name = "MovingDoorCollision"
	_door_body.collision_layer = DOOR_COLLISION_LAYER
	_door_body.collision_mask = 0
	_door_body.sync_to_physics = true
	door_visual.add_child(_door_body)

	var body_shape := CollisionShape3D.new()
	body_shape.name = "DoorBlocker"
	var body_box := BoxShape3D.new()
	body_box.size = padded_size
	body_shape.shape = body_box
	body_shape.position = local_bounds.get_center()
	_door_body.add_child(body_shape)


func get_interaction_prompt() -> String:
	if _is_animating:
		return ""
	return "[E] Close door" if _is_open else "[E] Open door"


func interact(_player: Node3D) -> void:
	if _is_animating or _door_pivot == null:
		return
	_is_animating = true
	var target_rotation := _closed_rotation if _is_open else _open_rotation
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_door_pivot, "rotation", target_rotation, 0.62)
	tween.tween_callback(_finish_toggle)


func _finish_toggle() -> void:
	_is_open = not _is_open
	_is_animating = false
	if _door_body != null:
		_door_body.set_deferred("collision_layer", 0 if _is_open else DOOR_COLLISION_LAYER)
