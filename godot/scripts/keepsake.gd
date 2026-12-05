extends Area3D

signal inspected(keepsake_id: StringName, player: Node3D)

@export var keepsake_id: StringName = &""
@export var display_name: String = "Keepsake"
@export var is_pickup: bool = false

var _has_been_inspected := false


func get_interaction_prompt() -> String:
	if _has_been_inspected:
		return ""
	if is_pickup:
		return "[E] Pick up " + display_name
	return "[E] Inspect " + display_name


func interact(player: Node3D) -> void:
	if _has_been_inspected:
		return

	_has_been_inspected = true
	remove_from_group("interactable")
	inspected.emit(keepsake_id, player)

	if is_pickup:
		visible = false
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)
		$CollisionShape3D.set_deferred("disabled", true)
