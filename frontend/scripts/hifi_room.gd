
extends Control
## Interactive WOM-Pi hi-fi environment.

const DESKTOP_PATH = "res://scenes/core/desktop.tscn"

var status_label: Label


func _ready() -> void:
	theme = RetroTheme.create()
	create_room()


func create_room() -> void:
	var background = ColorRect.new()
	background.color = WomPalette.DARK_BROWN
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(background)

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var layout = VBoxContainer.new()

	layout.add_theme_constant_override(
		"separation", 8
	)

	add_child(layout)

	layout.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	layout.add_child(create_header())
	layout.add_child(create_room_area())
	layout.add_child(create_playback_controls())
	layout.add_child(create_status_bar())


func create_header() -> HBoxContainer:
	var row = HBoxContainer.new()

	row.custom_minimum_size.y = 42

	var title = Label.new()

	title.text = "WOM-Pi / Hi-Fi Room"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	row.add_child(title)

	var back_button = Button.new()

	back_button.text = "Desktop"
	back_button.pressed.connect(return_to_desktop)

	row.add_child(back_button)

	return row


func create_room_area() -> PanelContainer:
	var panel = PanelContainer.new()

	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var layout = VBoxContainer.new()

	layout.add_theme_constant_override(
		"separation", 12
	)

	panel.add_child(layout)

	var heading = Label.new()

	heading.text = "Personal Hi-Fi"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	layout.add_child(heading)

	var grid = GridContainer.new()

	grid.columns = 2

	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL

	grid.add_theme_constant_override(
		"h_separation", 10
	)

	grid.add_theme_constant_override(
		"v_separation", 10
	)

	layout.add_child(grid)

	var equipment = [
		"Turntable",
		"Cassette Deck",
		"Amplifier",
		"Radio Tuner",
		"Record Collection",
        "Cassette Collection"
	]

	for item in equipment:
		var button = Button.new()

		button.text = item

		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL

		button.pressed.connect(
			select_equipment.bind(item)
		)

		grid.add_child(button)

	return panel


func create_playback_controls() -> HBoxContainer:
	var row = HBoxContainer.new()

	row.custom_minimum_size.y = 44

	var controls = [
		"Previous",
		"Play",
		"Pause",
		"Stop",
        "Next"
	]

	for action in controls:
		var button = Button.new()

		button.text = action

		button.add_theme_font_size_override(
			"font_size", 13
		)

		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		button.pressed.connect(
			playback_action.bind(action)
		)

		row.add_child(button)

	return row


func create_status_bar() -> Label:
	status_label = Label.new()

	status_label.text = "Hi-Fi ready."

	status_label.custom_minimum_size.y = 30

	status_label.add_theme_font_size_override(
		"font_size", 13
	)

	return status_label


func select_equipment(equipment: String) -> void:
	status_label.text = equipment + " selected."

	print("Selected equipment: ", equipment)


func playback_action(action: String) -> void:
	status_label.text = action + " selected."

	print("Playback action: ", action)


func return_to_desktop() -> void:
	get_tree().change_scene_to_file(DESKTOP_PATH)
