extends Node3D

signal mission_completed(mission_kind: int)

const TASK_SCENE: PackedScene = preload("res://scenes/coach_task_interactable.tscn")

enum MissionKind { POWER_REPAIR, ROUTE_DIALS, PARCEL_SORT, BRAKE_SEQUENCE }

@export_enum("Power repair", "Route dials", "Parcel sorting", "Brake sequence") var mission_kind: int = MissionKind.POWER_REPAIR

@onready var entry_trigger: Area3D = $EntryTrigger
@onready var exit_blocker: CollisionShape3D = $ExitBlocker/CollisionShape3D
@onready var exit_door_visual: Node3D = $ExitDoorVisual

var _task_nodes: Dictionary = {}
var _found_fuses: Dictionary = {}
var _dial_turns: Dictionary = {
	&"dial_blue": 0,
	&"dial_gold": 0,
	&"dial_red": 0
}
var _solved_dials: Dictionary = {}
var _collected_parcels: Dictionary = {}
var _sorted_parcels: Dictionary = {}
var _brake_sequence: Array[StringName] = [&"brake_blue", &"brake_gold", &"brake_red"]
var _brake_sequence_index := 0
var _mission_completed := false
var _has_entered := false
var _console_material: StandardMaterial3D


func _ready() -> void:
	entry_trigger.body_entered.connect(_on_entry_body_entered)
	_create_console_material()
	if mission_kind == MissionKind.POWER_REPAIR:
		_build_power_repair_tasks()
	elif mission_kind == MissionKind.ROUTE_DIALS:
		_build_route_dial_tasks()
	elif mission_kind == MissionKind.PARCEL_SORT:
		_build_parcel_sort_tasks()
	else:
		_build_brake_sequence_tasks()


func _create_console_material() -> void:
	_console_material = StandardMaterial3D.new()
	_console_material.albedo_color = Color(0.045, 0.105, 0.15, 1.0)
	_console_material.metallic = 0.58
	_console_material.roughness = 0.54


func _build_power_repair_tasks() -> void:
	_add_console(Vector3(0.0, 0.55, 4.2))
	_add_console(Vector3(0.0, 0.55, 0.0))
	_add_console(Vector3(0.0, 0.55, -4.2))
	_add_task(
		&"fuse_blue", "Blue fuse", "[E] Collect blue fuse", "fuse",
		Vector3(0.0, 0.9, 4.2), Color(0.18, 0.62, 1.0, 1.0), true
	)
	_add_task(
		&"fuse_amber", "Amber fuse", "[E] Collect amber fuse", "fuse",
		Vector3(0.0, 0.9, 0.0), Color(1.0, 0.55, 0.12, 1.0), true
	)
	_add_task(
		&"fuse_red", "Red fuse", "[E] Collect red fuse", "fuse",
		Vector3(0.0, 0.9, -4.2), Color(0.94, 0.17, 0.19, 1.0), true
	)
	_add_task(
		&"fuse_panel", "Power panel", "[E] Install the three fuses", "panel",
		Vector3(1.78, 1.4, -3.6), Color(0.22, 0.47, 0.57, 1.0), false,
		Vector3(0.0, deg_to_rad(-90.0), 0.0)
	)


func _build_route_dial_tasks() -> void:
	_add_console(Vector3(0.0, 0.55, 4.8))
	_add_task(
		&"route_timetable", "Dispatch timetable", "[E] Read dispatch timetable", "note",
		Vector3(0.0, 0.72, 4.8), Color(0.86, 0.79, 0.62, 1.0), false
	)
	_add_console(Vector3(0.0, 0.55, 1.65))
	_add_task(
		&"dial_blue", "Blue route dial", "[E] Turn blue dial 45 degrees", "dial",
		Vector3(0.0, 0.72, 1.65), Color(0.18, 0.62, 1.0, 1.0), false
	)
	_add_console(Vector3(0.0, 0.55, -0.8))
	_add_task(
		&"dial_gold", "Gold route dial", "[E] Turn gold dial 45 degrees", "dial",
		Vector3(0.0, 0.72, -0.8), Color(1.0, 0.65, 0.18, 1.0), false
	)
	_add_console(Vector3(0.0, 0.55, -3.4))
	_add_task(
		&"dial_red", "Red route dial", "[E] Turn red dial 45 degrees", "dial",
		Vector3(0.0, 0.72, -3.4), Color(0.94, 0.17, 0.19, 1.0), false
	)


func _build_parcel_sort_tasks() -> void:
	_add_console(Vector3(0.0, 0.55, 4.8))
	_add_console(Vector3(0.0, 0.55, 2.4))
	_add_console(Vector3(0.0, 0.55, -0.2))
	_add_console(Vector3(0.0, 0.55, -3.0))
	_add_task(
		&"parcel_manifest", "Luggage manifest", "[E] Read the luggage manifest", "note",
		Vector3(0.0, 0.72, 4.8), Color(0.86, 0.79, 0.62, 1.0), false
	)
	_add_task(
		&"parcel_blue", "Blue parcel", "[E] Pick up blue parcel", "parcel",
		Vector3(0.0, 0.83, 2.4), Color(0.18, 0.62, 1.0, 1.0), true
	)
	_add_task(
		&"parcel_gold", "Gold parcel", "[E] Pick up gold parcel", "parcel",
		Vector3(0.0, 0.83, -0.2), Color(1.0, 0.65, 0.18, 1.0), true
	)
	_add_task(
		&"parcel_red", "Red parcel", "[E] Pick up red parcel", "parcel",
		Vector3(0.0, 0.83, -3.0), Color(0.94, 0.17, 0.19, 1.0), true
	)
	_add_task(
		&"slot_blue", "Blue luggage rack", "[E] Stow blue parcel", "slot",
		Vector3(-1.3, 1.0, -6.0), Color(0.18, 0.62, 1.0, 1.0), false
	)
	_add_task(
		&"slot_gold", "Gold luggage rack", "[E] Stow gold parcel", "slot",
		Vector3(0.0, 1.0, -6.0), Color(1.0, 0.65, 0.18, 1.0), false
	)
	_add_task(
		&"slot_red", "Red luggage rack", "[E] Stow red parcel", "slot",
		Vector3(1.3, 1.0, -6.0), Color(0.94, 0.17, 0.19, 1.0), false
	)


func _build_brake_sequence_tasks() -> void:
	_add_console(Vector3(0.0, 0.55, 1.8))
	_add_console(Vector3(0.0, 0.55, -1.2))
	_add_console(Vector3(0.0, 0.55, -4.2))
	_add_task(
		&"brake_checklist", "Brake checklist", "[E] Read the brake checklist", "note",
		Vector3(0.0, 0.72, 4.8), Color(0.86, 0.79, 0.62, 1.0), false
	)
	_add_task(
		&"brake_blue", "Blue brake lever", "[E] Pull blue brake lever", "lever",
		Vector3(0.0, 0.9, 1.8), Color(0.18, 0.62, 1.0, 1.0), false
	)
	_add_task(
		&"brake_gold", "Gold brake lever", "[E] Pull gold brake lever", "lever",
		Vector3(0.0, 0.9, -1.2), Color(1.0, 0.65, 0.18, 1.0), false
	)
	_add_task(
		&"brake_red", "Red brake lever", "[E] Pull red brake lever", "lever",
		Vector3(0.0, 0.9, -4.2), Color(0.94, 0.17, 0.19, 1.0), false
	)


func _add_task(
	task_id: StringName,
	display_label: String,
	prompt_text: String,
	visual_kind: String,
	task_position: Vector3,
	visual_color: Color,
	one_shot: bool,
	task_rotation: Vector3 = Vector3.ZERO
) -> void:
	var task := TASK_SCENE.instantiate() as CoachTaskInteractable
	if task == null:
		return
	task.name = str(task_id)
	task.task_id = task_id
	task.display_label = display_label
	task.prompt_text = prompt_text
	task.visual_kind = visual_kind
	task.visual_color = visual_color
	task.one_shot = one_shot
	task.position = task_position
	task.rotation = task_rotation
	var collision := task.get_node("CollisionShape3D") as CollisionShape3D
	match visual_kind:
		"fuse":
			collision.scale = Vector3(0.55, 0.65, 0.55)
		"panel":
			collision.scale = Vector3(0.82, 1.0, 0.5)
		"note":
			collision.scale = Vector3(0.85, 0.35, 0.7)
		"dial":
			collision.scale = Vector3(0.82, 0.38, 0.82)
		"parcel":
			collision.scale = Vector3(0.68, 0.6, 0.68)
		"slot":
			collision.scale = Vector3(0.72, 0.75, 0.42)
		"lever":
			collision.scale = Vector3(0.68, 0.9, 0.68)
	task.activated.connect(_on_task_activated)
	_task_nodes[task_id] = task
	add_child(task)


func _add_console(console_position: Vector3) -> void:
	var console := MeshInstance3D.new()
	console.name = "RouteConsole"
	var console_mesh := BoxMesh.new()
	console_mesh.size = Vector3(0.78, 0.16, 0.68)
	console.mesh = console_mesh
	console.position = console_position
	console.material_override = _console_material
	add_child(console)


func _on_entry_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") or _has_entered:
		return
	_has_entered = true
	if mission_kind == MissionKind.POWER_REPAIR:
		_show_message(body, "Power coach: find the three spare fuses, then fit them at the front panel.", 4.0)
	elif mission_kind == MissionKind.ROUTE_DIALS:
		_show_message(body, "Signal coach: read the dispatch timetable and set its three route dials.", 4.0)
	elif mission_kind == MissionKind.PARCEL_SORT:
		_show_message(body, "Luggage coach: check the manifest, collect three parcels, then stow each on its matching rack.", 4.0)
	else:
		_show_message(body, "Brake coach: read the checklist and pull the three colored levers in the correct order.", 4.0)


func _on_task_activated(task_id: StringName, player: Node3D) -> void:
	if _mission_completed:
		return

	match mission_kind:
		MissionKind.POWER_REPAIR:
			_handle_power_task(task_id, player)
		MissionKind.ROUTE_DIALS:
			_handle_route_task(task_id, player)
		MissionKind.PARCEL_SORT:
			_handle_parcel_sort_task(task_id, player)
		MissionKind.BRAKE_SEQUENCE:
			_handle_brake_sequence_task(task_id, player)


func _handle_power_task(task_id: StringName, player: Node3D) -> void:
	if task_id in [&"fuse_blue", &"fuse_amber", &"fuse_red"]:
		_found_fuses[task_id] = true
		_show_message(player, "Spare fuse found: %d/3." % _found_fuses.size(), 1.7)
		return

	if task_id == &"fuse_panel":
		if _found_fuses.size() < 3:
			_show_message(player, "The panel needs all three spare fuses. %d/3 collected." % _found_fuses.size(), 2.2)
			return
		_complete_mission(player, "The lights return. The next coach door unlocks.")


func _handle_route_task(task_id: StringName, player: Node3D) -> void:
	if task_id == &"route_timetable":
		_show_message(player, "Zero points north. Set BLUE 90°, GOLD 180°, RED 45°. Each press turns a dial 45°.", 4.0)
		return

	var targets := {
		&"dial_blue": 2,
		&"dial_gold": 4,
		&"dial_red": 1
	}
	if not targets.has(task_id) or _solved_dials.has(task_id):
		return

	_dial_turns[task_id] = (_dial_turns[task_id] + 1) % 8
	if _dial_turns[task_id] == targets[task_id]:
		_solved_dials[task_id] = true
		var solved_task := _task_nodes[task_id] as Node
		if solved_task != null and solved_task.has_method("complete"):
			solved_task.call("complete")
		_show_message(player, "%s route dial set. %d/3 aligned." % [_dial_color_name(task_id), _solved_dials.size()], 1.8)
		if _solved_dials.size() == 3:
			_complete_mission(player, "The route signal turns green. The coach exit unlocks.")
		return

	var current_degrees: int = _dial_turns[task_id] * 45
	_show_message(player, "%s dial: %d°. Keep following the timetable." % [_dial_color_name(task_id), current_degrees], 1.2)


func _handle_parcel_sort_task(task_id: StringName, player: Node3D) -> void:
	if task_id == &"parcel_manifest":
		_show_message(player, "Manifest: blue parcel → left rack, gold parcel → center rack, red parcel → right rack. Collect and sort all three.", 4.5)
		return

	if task_id in [&"parcel_blue", &"parcel_gold", &"parcel_red"]:
		_collected_parcels[task_id] = true
		_show_message(player, "%s parcel collected. Find its matching rack." % _parcel_color_name(task_id), 1.8)
		return

	var matching_parcel: StringName = _parcel_for_slot(task_id)
	if matching_parcel == &"" or _sorted_parcels.has(matching_parcel):
		return
	if not _collected_parcels.has(matching_parcel):
		_show_message(player, "You need to collect the %s parcel first." % _parcel_color_name(matching_parcel).to_lower(), 2.0)
		return

	_sorted_parcels[matching_parcel] = true
	var sorted_task := _task_nodes[task_id] as Node
	if sorted_task != null and sorted_task.has_method("complete"):
		sorted_task.call("complete")
	_show_message(player, "%s parcel stowed. %d/3 sorted." % [_parcel_color_name(matching_parcel), _sorted_parcels.size()], 1.8)
	if _sorted_parcels.size() == 3:
		_complete_mission(player, "The luggage is back in order. The next coach door unlocks.")


func _handle_brake_sequence_task(task_id: StringName, player: Node3D) -> void:
	if task_id == &"brake_checklist":
		_show_message(player, "Brake checklist: pull BLUE, then GOLD, then RED. A wrong pull resets the sequence.", 3.8)
		return

	if not _brake_sequence.has(task_id):
		return
	if task_id != _brake_sequence[_brake_sequence_index]:
		_brake_sequence_index = 0
		_show_message(player, "Wrong order. The brake system resets; start again with BLUE.", 2.2)
		return

	_brake_sequence_index += 1
	if _brake_sequence_index == _brake_sequence.size():
		_complete_mission(player, "The brake pressure is stable. The next coach door unlocks.")
		return
	_show_message(player, "Brake sequence %d/3. Continue with %s." % [_brake_sequence_index, _brake_color_name(_brake_sequence[_brake_sequence_index])], 2.0)


func _parcel_for_slot(slot_id: StringName) -> StringName:
	match slot_id:
		&"slot_blue":
			return &"parcel_blue"
		&"slot_gold":
			return &"parcel_gold"
		&"slot_red":
			return &"parcel_red"
		_:
			return &""


func _parcel_color_name(parcel_id: StringName) -> String:
	match parcel_id:
		&"parcel_blue":
			return "Blue"
		&"parcel_gold":
			return "Gold"
		_:
			return "Red"


func _brake_color_name(lever_id: StringName) -> String:
	match lever_id:
		&"brake_blue":
			return "BLUE"
		&"brake_gold":
			return "GOLD"
		_:
			return "RED"


func _dial_color_name(task_id: StringName) -> String:
	match task_id:
		&"dial_blue":
			return "Blue"
		&"dial_gold":
			return "Gold"
		_:
			return "Red"


func _complete_mission(player: Node3D, message: String) -> void:
	if _mission_completed:
		return
	_mission_completed = true
	for task in _task_nodes.values():
		if task != null and task.has_method("complete"):
			task.call("complete")
	exit_blocker.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(exit_door_visual, "position:y", 3.8, 0.75)
	mission_completed.emit(mission_kind)
	_show_message(player, message, 3.0)


func _show_message(player: Node3D, message: String, duration: float) -> void:
	if player.has_method("show_story_message"):
		player.call("show_story_message", message, duration)
