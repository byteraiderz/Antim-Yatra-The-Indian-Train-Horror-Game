extends Node3D


func _ready() -> void:
	_apply_lantern_materials(self)


func _apply_lantern_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				var source_material := mesh_instance.get_active_material(surface_index)
				var material := _make_lantern_material(
					str(source_material.resource_name).to_lower() if source_material != null else ""
				)
				mesh_instance.set_surface_override_material(surface_index, material)

	for child in node.get_children():
		_apply_lantern_materials(child)


func _make_lantern_material(source_name: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.roughness = 0.4
	if source_name.contains("metal"):
		material.resource_name = "WarmBrassLantern"
		material.albedo_color = Color(0.58, 0.34, 0.12, 1.0)
		material.metallic = 0.7
	else:
		material.resource_name = "LanternInnerGlow"
		material.albedo_color = Color(1.0, 0.48, 0.13, 1.0)
		material.metallic = 0.15
		material.emission_enabled = true
		material.emission = Color(1.0, 0.25, 0.035, 1.0)
		material.emission_energy_multiplier = 0.55
	return material
