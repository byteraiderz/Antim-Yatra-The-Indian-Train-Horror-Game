extends Area3D
class_name CoachTaskInteractable

signal activated(task_id: StringName, player: Node3D)

const INDUSTRIAL_LEVER_SCENE: PackedScene = preload("res://scenes/industrial_lever_visual.tscn")
const INDUSTRIAL_LEVER_ANIMATION_SPEED: float = 3.0

@export var task_id: StringName = &""
@export var prompt_text: String = "[E] Interact"
@export var display_label: String = ""
@export_enum("fuse", "panel", "note", "dial", "parcel", "slot", "lever") var visual_kind: String = "fuse"
@export var visual_color: Color = Color(0.45, 0.78, 1.0, 1.0)
@export var one_shot: bool = false

@onready var visual_root: Node3D = $VisualRoot

var _is_complete := false
var _turn_count := 0
var _lever_animation_player: AnimationPlayer


func _ready() -> void:
	add_to_group("interactable")
	_build_visual()


func get_interaction_prompt() -> String:
	if _is_complete:
		return ""
	return prompt_text


func interact(player: Node3D) -> void:
	if _is_complete:
		return

	if visual_kind == "dial":
		_turn_count += 1
		var needle := visual_root.get_node_or_null("DialNeedle") as Node3D
		if needle != null:
			var tween := create_tween()
			tween.tween_property(needle, "rotation_degrees:y", float(_turn_count) * 45.0, 0.16)
	elif visual_kind == "lever":
		if is_instance_valid(_lever_animation_player):
			for animation_name in _lever_animation_player.get_animation_list():
				if animation_name.to_upper() != "RESET":
					_lever_animation_player.play(animation_name)
					break

	activated.emit(task_id, player)
	if one_shot:
		complete(true)


func complete(hide_visual: bool = false) -> void:
	if _is_complete:
		return
	_is_complete = true
	remove_from_group("interactable")
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	if hide_visual:
		visual_root.visible = false


func _build_visual() -> void:
	if visual_kind == "lever":
		var lever_visual := INDUSTRIAL_LEVER_SCENE.instantiate() as Node3D
		lever_visual.name = "IndustrialLever"
		visual_root.add_child(lever_visual)
		_lever_animation_player = lever_visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if _lever_animation_player != null:
			_lever_animation_player.speed_scale = INDUSTRIAL_LEVER_ANIMATION_SPEED
		_add_display_label()
		return

	var material := StandardMaterial3D.new()
	material.albedo_color = visual_color
	material.roughness = 0.56
	material.metallic = 0.2
	if visual_kind == "fuse" or visual_kind == "dial":
		material.emission_enabled = true
		material.emission = visual_color * 0.22

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "TaskMesh"
	mesh_instance.material_override = material
	match visual_kind:
		"fuse":
			var fuse_mesh := CylinderMesh.new()
			fuse_mesh.top_radius = 0.11
			fuse_mesh.bottom_radius = 0.14
			fuse_mesh.height = 0.42
			mesh_instance.mesh = fuse_mesh
		"panel":
			var panel_mesh := BoxMesh.new()
			panel_mesh.size = Vector3(0.72, 0.9, 0.14)
			mesh_instance.mesh = panel_mesh
		"note":
			var note_mesh := BoxMesh.new()
			note_mesh.size = Vector3(0.66, 0.06, 0.48)
			mesh_instance.mesh = note_mesh
			mesh_instance.position.y = 0.05
		"dial":
			var dial_mesh := CylinderMesh.new()
			dial_mesh.top_radius = 0.34
			dial_mesh.bottom_radius = 0.34
			dial_mesh.height = 0.12
			mesh_instance.mesh = dial_mesh
			mesh_instance.position.y = 0.04
		"parcel":
			var parcel_mesh := BoxMesh.new()
			parcel_mesh.size = Vector3(0.5, 0.38, 0.48)
			mesh_instance.mesh = parcel_mesh
		"slot":
			var slot_mesh := BoxMesh.new()
			slot_mesh.size = Vector3(0.52, 0.52, 0.16)
			mesh_instance.mesh = slot_mesh
			mesh_instance.position.y = 0.18
	visual_root.add_child(mesh_instance)

	if visual_kind == "dial":
		var needle := MeshInstance3D.new()
		needle.name = "DialNeedle"
		var needle_mesh := BoxMesh.new()
		needle_mesh.size = Vector3(0.055, 0.05, 0.27)
		needle.mesh = needle_mesh
		needle.position = Vector3(0.0, 0.13, -0.08)
		needle.material_override = material
		visual_root.add_child(needle)

	_add_display_label()


func _add_display_label() -> void:
	var label := Label3D.new()
	label.name = "DisplayLabel"
	label.text = display_label
	label.position = Vector3(0.0, 0.58, 0.0)
	label.font_size = 32
	label.pixel_size = 0.005
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.91, 0.96, 1.0, 1.0)
	visual_root.add_child(label)
