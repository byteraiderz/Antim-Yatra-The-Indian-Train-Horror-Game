extends Node3D

const CABIN_LIGHT_POSITIONS := [-3.52, -1.16, 1.16, 3.52]
const TEXTURE_DIRECTORY := "res://assets/models/indian_train_coach/textures/"
const TRAIN_DOOR_INTERACTABLE := preload("res://scripts/train_door_interactable.gd")

var _material_cache: Dictionary = {}

@export var coach_model_path: NodePath = ^"../IndianTrainInterior"


func _ready() -> void:
	var coach_model := get_node_or_null(coach_model_path)
	if coach_model == null:
		push_warning("Indian train interior model could not be found at %s." % coach_model_path)
		return

	var open_end_doors := _hide_coach_end_doors(coach_model)
	if open_end_doors == 0:
		push_warning("No coach-end door meshes were found in the Indian train model.")
	_apply_train_materials(coach_model)
	_add_berth_collisions(coach_model)
	_add_openable_train_doors(coach_model)
	_add_cabin_lights()
	_add_indian_route_plaque()


func _hide_coach_end_doors(node: Node) -> int:
	var hidden_count := 0
	for part in node.get_children():
		var part_name := str(part.name).to_lower()
		if part is VisualInstance3D and part_name.begins_with("coach_door"):
			part.visible = false
			hidden_count += 1
		hidden_count += _hide_coach_end_doors(part)
	return hidden_count


func _apply_train_materials(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		var mesh_instance := node as MeshInstance3D
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var source_material := mesh_instance.get_active_material(surface_index)
			if source_material == null:
				continue
			var family := _texture_family_for(source_material.resource_name)
			if family.is_empty():
				continue
			var mapped_material := _material_cache.get(family) as StandardMaterial3D
			if mapped_material == null:
				mapped_material = _make_pbr_material(family)
				if mapped_material != null:
					_material_cache[family] = mapped_material
			if mapped_material != null:
				mesh_instance.set_surface_override_material(surface_index, mapped_material)

	for child in node.get_children():
		_apply_train_materials(child)


func _texture_family_for(material_name: String) -> String:
	var normalized_name := material_name.to_lower().replace(".", "_")
	match normalized_name:
		"outside", "wall":
			return "Wall"
		"inside":
			return "Inside"
		"gates":
			return "Gates"
		"outergate":
			return "Outergate"
		"metal":
			return "Metal"
		"seats_001", "seats_1":
			return "Seats.001"
		"bathroom":
			return "bathroom"
		_:
			return ""


func _make_pbr_material(family: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.resource_name = "IndianTrain_%s_PBR" % family
	material.albedo_color = Color.WHITE
	material.roughness = 1.0
	material.metallic = 1.0
	material.ao_light_affect = 0.72
	material.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	material.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	var albedo := _load_texture(family, "albedo", "jpg")
	if albedo == null:
		return null
	material.albedo_texture = albedo
	material.normal_texture = _load_texture(family, "normal", "png")
	material.normal_enabled = material.normal_texture != null
	material.ao_texture = _load_texture(family, "AO", "jpg")
	material.ao_enabled = material.ao_texture != null
	material.metallic_texture = _load_texture(family, "metallic", "jpg")
	material.roughness_texture = _load_texture(family, "roughness", "jpg")
	material.emission_texture = _load_texture(family, "emissive", "jpg")
	material.emission_enabled = material.emission_texture != null
	if material.emission_enabled:
		material.emission = Color.WHITE
		material.emission_energy_multiplier = 0.65
	return material


func _load_texture(family: String, map_name: String, extension: String) -> Texture2D:
	var path := "%s%s_%s.%s" % [TEXTURE_DIRECTORY, family, map_name, extension]
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as Texture2D


func _add_berth_collisions(coach_model: Node) -> void:
	var faces := PackedVector3Array()
	var model_to_dressing := global_transform.affine_inverse()
	_collect_berth_faces(coach_model, faces, model_to_dressing)
	if faces.is_empty():
		push_warning("No bunk and berth collision geometry was found in the Indian train model.")
		return

	var berth_body := StaticBody3D.new()
	berth_body.name = "BunkAndBerthCollision"
	var berth_shape := ConcavePolygonShape3D.new()
	berth_shape.backface_collision = true
	berth_shape.set_faces(faces)
	var collision_shape := CollisionShape3D.new()
	collision_shape.name = "BunkAndBerthShape"
	collision_shape.shape = berth_shape
	berth_body.add_child(collision_shape)
	add_child(berth_body)


func _collect_berth_faces(node: Node, faces: PackedVector3Array, model_to_dressing: Transform3D) -> void:
	if node is MeshInstance3D and _is_berth_collision_mesh(str(node.name)):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var mesh_to_dressing := model_to_dressing * mesh_instance.global_transform
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				if mesh_instance.mesh.surface_get_primitive_type(surface_index) != Mesh.PRIMITIVE_TRIANGLES:
					continue
				var surface_arrays := mesh_instance.mesh.surface_get_arrays(surface_index)
				var vertices: PackedVector3Array = surface_arrays[Mesh.ARRAY_VERTEX]
				var indices: PackedInt32Array = surface_arrays[Mesh.ARRAY_INDEX]
				if indices.is_empty():
					for vertex_index in range(0, vertices.size() - 2, 3):
						faces.append(mesh_to_dressing * vertices[vertex_index])
						faces.append(mesh_to_dressing * vertices[vertex_index + 1])
						faces.append(mesh_to_dressing * vertices[vertex_index + 2])
				else:
					for index_offset in range(0, indices.size() - 2, 3):
						faces.append(mesh_to_dressing * vertices[indices[index_offset]])
						faces.append(mesh_to_dressing * vertices[indices[index_offset + 1]])
						faces.append(mesh_to_dressing * vertices[indices[index_offset + 2]])

	for child in node.get_children():
		_collect_berth_faces(child, faces, model_to_dressing)


func _is_berth_collision_mesh(mesh_name: String) -> bool:
	var normalized_name := mesh_name.to_lower()
	return normalized_name.begins_with("seats") or normalized_name.begins_with("metal") or normalized_name.begins_with("siderailing")


func _add_openable_train_doors(coach_model: Node) -> void:
	var door_meshes: Array[MeshInstance3D] = []
	_collect_openable_door_meshes(coach_model, door_meshes)
	for door_mesh in door_meshes:
		if not door_mesh.visible or door_mesh.mesh == null:
			continue
		var local_bounds := door_mesh.get_aabb()
		if local_bounds.size.y < 1.0:
			continue

		var hinge_world := _door_hinge_position(door_mesh, local_bounds)
		var door_pivot := Node3D.new()
		door_pivot.name = "%s_Hinge" % door_mesh.name
		add_child(door_pivot)
		var coach_basis := (coach_model as Node3D).global_basis.orthonormalized()
		door_pivot.global_transform = Transform3D(coach_basis, hinge_world)
		door_mesh.reparent(door_pivot, true)

		var direction := 1.0 if door_mesh.global_position.x > 0.0 else -1.0
		var interaction := TRAIN_DOOR_INTERACTABLE.new() as TrainDoorInteractable
		interaction.name = "DoorInteraction"
		interaction.configure(door_pivot, door_mesh, local_bounds, direction)
		door_mesh.add_child(interaction)


func _door_hinge_position(door_mesh: MeshInstance3D, local_bounds: AABB) -> Vector3:
	var hinge_on_x := local_bounds.size.x > local_bounds.size.z
	var low_edge := local_bounds.get_center()
	var high_edge := local_bounds.get_center()
	low_edge.y = local_bounds.position.y
	high_edge.y = local_bounds.position.y
	if hinge_on_x:
		low_edge.x = local_bounds.position.x
		high_edge.x = local_bounds.end.x
	else:
		low_edge.z = local_bounds.position.z
		high_edge.z = local_bounds.end.z

	var low_world := door_mesh.to_global(low_edge)
	var high_world := door_mesh.to_global(high_edge)
	var low_score := _distance_to_door_frame(low_world, hinge_on_x)
	var high_score := _distance_to_door_frame(high_world, hinge_on_x)
	return low_world if low_score <= high_score else high_world


func _distance_to_door_frame(edge_position: Vector3, hinge_on_x: bool) -> float:
	if hinge_on_x:
		return absf(absf(edge_position.x) - 1.84)
	return absf(absf(edge_position.z) - 7.25)


func _collect_openable_door_meshes(node: Node, door_meshes: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var mesh_name := str(mesh_instance.name).to_lower()
		if mesh_name.begins_with("bathroom_door") or mesh_name.begins_with("compartment_door"):
			door_meshes.append(mesh_instance)
	for child in node.get_children():
		_collect_openable_door_meshes(child, door_meshes)


func _add_cabin_lights() -> void:
	for light_index in range(CABIN_LIGHT_POSITIONS.size()):
		var cabin_light := OmniLight3D.new()
		cabin_light.name = "IndianCoachCabinLight_%d" % (light_index + 1)
		cabin_light.position = Vector3(0.0, 2.48, CABIN_LIGHT_POSITIONS[light_index])
		cabin_light.light_color = Color(1.0, 0.91, 0.77, 1.0)
		cabin_light.light_energy = 0.62
		cabin_light.omni_range = 3.8
		cabin_light.shadow_enabled = false
		add_child(cabin_light)


func _add_indian_route_plaque() -> void:
	var plaque := Node3D.new()
	plaque.name = "IndianRailwayRoutePlaque"
	plaque.position = Vector3(0.0, 2.48, 6.82)
	plaque.rotation.y = PI
	add_child(plaque)

	var brass_material := _make_color_material(Color(0.67, 0.43, 0.16, 1.0), 0.68, 0.35)
	var blue_material := _make_color_material(Color(0.035, 0.105, 0.19, 1.0), 0.32, 0.48)
	_add_plaque_box(plaque, "BrassBacking", Vector3(1.62, 0.44, 0.055), Vector3.ZERO, brass_material)
	_add_plaque_box(plaque, "NavyFace", Vector3(1.54, 0.36, 0.035), Vector3(0.0, 0.0, -0.036), blue_material)

	var tricolor := [
		Color(1.0, 0.48, 0.12, 1.0),
		Color(0.92, 0.9, 0.78, 1.0),
		Color(0.18, 0.52, 0.3, 1.0)
	]
	for stripe_index in range(tricolor.size()):
		var stripe_material := _make_color_material(tricolor[stripe_index], 0.0, 0.66)
		_add_plaque_box(
			plaque,
			"TricolorStripe_%d" % stripe_index,
			Vector3(0.055, 0.255, 0.018),
			Vector3(-0.67, 0.0, -0.064 - float(stripe_index) * 0.002),
			stripe_material
		)

	_add_plaque_text(plaque, "PANIPAT EXPRESS", 24, Vector3(0.12, 0.055, -0.06))
	_add_plaque_text(plaque, "INDIAN RAILWAYS", 16, Vector3(0.12, -0.095, -0.06))


func _add_plaque_box(parent: Node3D, node_name: String, size: Vector3, local_position: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = local_position
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)


func _add_plaque_text(parent: Node3D, text: String, size: int, local_position: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.005
	label.position = local_position
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = Color(1.0, 0.87, 0.58, 1.0)
	label.shaded = false
	parent.add_child(label)


func _make_color_material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
