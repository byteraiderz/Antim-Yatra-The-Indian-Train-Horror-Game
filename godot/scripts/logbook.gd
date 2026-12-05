extends Area3D


func get_interaction_prompt() -> String:
	return "[E] Read the summit logbook"


func interact(player: Node3D) -> void:
	var ending_ui := get_tree().get_first_node_in_group("ending_choice_ui")
	if ending_ui != null and ending_ui.has_method("open_choices"):
		ending_ui.call("open_choices", player)
	elif player.has_method("show_story_message"):
		player.call("show_story_message", "The logbook is ready to be read.", 2.0)
