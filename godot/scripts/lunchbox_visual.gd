extends Node3D

const BODY_ALBEDO: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Body_BaseColor.png")
const BODY_METALLIC: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Body_Metallic.png")
const BODY_NORMAL: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Body_Normal.png")
const BODY_ROUGHNESS: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Body_Roughness.png")
const EXTRAS_ALBEDO: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Extras_BaseColor.png")
const EXTRAS_METALLIC: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Extras_Metallic.png")
const EXTRAS_NORMAL: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Extras_Normal.png")
const EXTRAS_ROUGHNESS: Texture2D = preload("res://assets/models/vintage_superman_lunchbox/textures/LunchboxMorris_Extras_Roughness.png")


func _ready() -> void:
	_apply_materials(self)


func _apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				var surface_name: String = mesh_instance.mesh.surface_get_name(surface_index).to_lower()
				if surface_name.contains("body"):
					mesh_instance.set_surface_override_material(surface_index, _make_material(BODY_ALBEDO, BODY_METALLIC, BODY_NORMAL, BODY_ROUGHNESS))
				elif surface_name.contains("extras"):
					mesh_instance.set_surface_override_material(surface_index, _make_material(EXTRAS_ALBEDO, EXTRAS_METALLIC, EXTRAS_NORMAL, EXTRAS_ROUGHNESS))

	for child in node.get_children():
		_apply_materials(child)


func _make_material(albedo: Texture2D, metallic: Texture2D, normal: Texture2D, roughness: Texture2D) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = albedo
	material.metallic = 1.0
	material.metallic_texture = metallic
	material.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	material.normal_enabled = true
	material.normal_texture = normal
	material.roughness = 1.0
	material.roughness_texture = roughness
	material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	return material
