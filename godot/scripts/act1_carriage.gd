extends Node3D

signal act1_exit_unlocked(player: Node3D)
signal roof_hatch_opened
signal keepsake_progress_changed(keepsake_id: StringName, inspected_count: int)

const REQUIRED_KEEPSAKES = [&"tiffin_box", &"notebook_page", &"pocket_lantern"]
const BRAKE_SEQUENCE_MISSION_KIND := 3
const ENDING_SCENE_PATH := "res://scenes/game_ending.tscn"
const KEEPSAKE_LABELS = {
	&"tiffin_box": "tiffin box",
	&"notebook_page": "notebook page",
	&"pocket_lantern": "pocket lantern"
}

@onready var exit_trigger: Area3D = $ExitTrigger
@onready var seat_marker: Marker3D = $SeatMarker
@onready var locked_chime: AudioStreamPlayer3D = $LockedChime
@onready var hatch_lid: Node3D = $RoofHatch/HatchLid
@onready var hatch_blocker: CollisionShape3D = $RoofHatch/DoorBlocker/CollisionShape3D
@onready var exit_door_blocker: CollisionShape3D = $ExitDoorBlocker/CollisionShape3D
@onready var exit_door_visual: Node3D = $ExitDoorVisual
@onready var gate_exit_trigger: Area3D = $GateExitTrigger

var _inspected_keepsakes: Dictionary = {}
var _exit_cooldown := false
var _exit_unlocked := false
var _hatch_open := false
var _brake_compartment_completed := false
var _ending_transition_started := false
var _gate_exit_player: Node3D


func _ready() -> void:
	exit_trigger.body_entered.connect(_on_exit_body_entered)
	gate_exit_trigger.body_entered.connect(_on_gate_exit_body_entered)

	var brake_coach := get_node_or_null("BrakeCoach")
	if brake_coach != null and brake_coach.has_signal("mission_completed"):
		brake_coach.connect("mission_completed", Callable(self, "_on_mission_completed"))

	for keepsake in get_tree().get_nodes_in_group("act1_keepsakes"):
		if is_ancestor_of(keepsake) and keepsake.has_signal("inspected"):
			keepsake.connect("inspected", Callable(self, "_on_keepsake_inspected"))


func _on_keepsake_inspected(keepsake_id: StringName, player: Node3D) -> void:
	if _inspected_keepsakes.has(keepsake_id):
		return

	_inspected_keepsakes[keepsake_id] = true
	keepsake_progress_changed.emit(keepsake_id, _inspected_keepsakes.size())

	match keepsake_id:
		&"tiffin_box":
			_show_message(player, "The tiffin is packed and still warm.", 2.4)
		&"notebook_page":
			_show_message(player, "The notebook page is marked: ROOF HATCH.", 2.5)
		&"pocket_lantern":
			if player.has_method("enable_lantern"):
				player.call("enable_lantern")
			_open_roof_hatch()
			_show_message(player, "Pocket lantern acquired. Left Click throws it; Right Click recalls it.", 3.4)


func _on_exit_body_entered(body: Node3D) -> void:
	if _exit_unlocked or _exit_cooldown or not body.has_method("return_to_seat"):
		return

	if _all_keepsakes_inspected():
		_exit_unlocked = true
		exit_trigger.set_deferred("monitoring", false)
		exit_door_blocker.set_deferred("disabled", true)
		_open_exit_door()
		act1_exit_unlocked.emit(body)
		_show_message(body, "All three keepsakes are checked. The carriage exit is clear.", 3.0)
		return

	_exit_cooldown = true
	locked_chime.play()
	var missing_items := _format_missing_items()
	_show_message(body, "A soft chime: inspect the " + missing_items + " before leaving.", 2.8)
	body.call("return_to_seat", seat_marker.global_position, 0.95, 0.85)

	await get_tree().create_timer(1.35).timeout
	_exit_cooldown = false


func _all_keepsakes_inspected() -> bool:
	for keepsake_id in REQUIRED_KEEPSAKES:
		if not _inspected_keepsakes.has(keepsake_id):
			return false
	return true


func _format_missing_items() -> String:
	var missing: Array[String] = []
	for keepsake_id in REQUIRED_KEEPSAKES:
		if not _inspected_keepsakes.has(keepsake_id):
			missing.append(str(KEEPSAKE_LABELS[keepsake_id]))

	var formatted := ""
	for index in range(missing.size()):
		if index > 0:
			formatted += " and " if index == missing.size() - 1 else ", "
		formatted += missing[index]
	return formatted


func _open_roof_hatch() -> void:
	if _hatch_open:
		return

	_hatch_open = true
	hatch_blocker.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(hatch_lid, "rotation_degrees:x", 100.0, 0.7)
	tween.finished.connect(_on_hatch_open_animation_finished)


func _open_exit_door() -> void:
	var tween := create_tween()
	tween.tween_property(exit_door_visual, "position:y", 3.0, 0.7)


func _show_message(player: Node3D, message: String, duration: float) -> void:
	if player.has_method("show_story_message"):
		player.call("show_story_message", message, duration)

func _on_hatch_open_animation_finished() -> void:
	roof_hatch_opened.emit()


func _on_mission_completed(mission_kind: int) -> void:
	if mission_kind == BRAKE_SEQUENCE_MISSION_KIND:
		_brake_compartment_completed = true


func _on_gate_exit_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	_gate_exit_player = body
	_try_begin_ending()


func _try_begin_ending() -> void:
	if _ending_transition_started or not _brake_compartment_completed:
		return
	if not is_instance_valid(_gate_exit_player):
		return

	_ending_transition_started = true
	call_deferred("_load_ending_scene")


func _load_ending_scene() -> void:
	var scene_tree := get_tree()
	var change_error := scene_tree.change_scene_to_file(ENDING_SCENE_PATH)
	if change_error != OK:
		_ending_transition_started = false
		push_error("Could not load the ending scene: %s" % ENDING_SCENE_PATH)
