extends Node


func _ready() -> void:
	var ending_ui := get_node_or_null("EndingChoiceUI")
	if ending_ui != null and ending_ui.has_method("open_choices"):
		ending_ui.call_deferred("open_choices", null)
