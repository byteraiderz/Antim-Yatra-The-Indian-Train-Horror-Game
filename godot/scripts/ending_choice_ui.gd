extends CanvasLayer

signal ending_selected(choice_id: int)

@onready var shade: ColorRect = $Shade
@onready var choice_panel: PanelContainer = $ChoicePanel
@onready var ending_panel: PanelContainer = $EndingPanel
@onready var ending_title: Label = $EndingPanel/EndingVBox/EndingTitle
@onready var ending_text: Label = $EndingPanel/EndingVBox/EndingText
@onready var choice_one_button: Button = $ChoicePanel/ChoiceVBox/ChoiceOneButton
@onready var choice_two_button: Button = $ChoicePanel/ChoiceVBox/ChoiceTwoButton
@onready var finish_button: Button = $EndingPanel/EndingVBox/FinishButton

var _opened := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("ending_choice_ui")
	choice_one_button.pressed.connect(_on_choice_one_pressed)
	choice_two_button.pressed.connect(_on_choice_two_pressed)
	finish_button.pressed.connect(_on_finish_pressed)
	_hide_all()


func open_choices(_player: Node3D) -> void:
	if _opened:
		return

	_opened = true
	shade.visible = true
	choice_panel.visible = true
	ending_panel.visible = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	choice_one_button.grab_focus()


func _input(event: InputEvent) -> void:
	if not _opened or not choice_panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_1:
			_select_ending(1)
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_2:
			_select_ending(2)
			get_viewport().set_input_as_handled()


func _on_choice_one_pressed() -> void:
	_select_ending(1)


func _on_choice_two_pressed() -> void:
	_select_ending(2)


func _select_ending(choice_id: int) -> void:
	if not _opened or not choice_panel.visible:
		return

	choice_panel.visible = false
	ending_panel.visible = true

	if choice_id == 1:
		ending_title.text = "Journey Complete — Keep the Logbook"
		ending_text.text = "You carry the logbook into the golden morning, preserving the stories you found."
	else:
		ending_title.text = "Journey Complete — Leave a Message"
		ending_text.text = "You leave a message for the next traveler, then step toward the morning."
	ending_selected.emit(choice_id)
	finish_button.grab_focus()


func _on_finish_pressed() -> void:
	get_tree().paused = false
	_opened = false
	_hide_all()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file("res://scenes/act1_carriage.tscn")


func _hide_all() -> void:
	shade.visible = false
	choice_panel.visible = false
	ending_panel.visible = false
