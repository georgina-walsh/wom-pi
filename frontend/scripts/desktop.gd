
extends Control
## Main WOM-Pi desktop environment.

const APPLICATIONS = [
	"Hi-Fi",
	"Cinema",
	"Arcade",
	"Writing",
	"Diary",
	"Recorder",
	"Time Capsule",
	"Library",
	"Internet",
	"Files",
	"Settings",
    "Shutdown"
]

const ICONS = {
	"Hi-Fi": "hi_fi",
	"Cinema": "cinema",
	"Arcade": "arcade",
	"Writing": "writing",
	"Diary": "diary",
	"Recorder": "recorder",
	"Time Capsule": "time_capsule",
	"Library": "library",
	"Internet": "internet",
	"Files": "files",
	"Settings": "settings",
	"Shutdown": "shutdown"
}

const DESCRIPTIONS = {
	"Hi-Fi": "Listen to music and internet radio.",
	"Cinema": "Watch films and videos.",
	"Arcade": "Play retro games.",
	"Writing": "Create and edit documents.",
	"Diary": "Record memories and thoughts.",
	"Recorder": "Record and manage audio.",
	"Time Capsule": "Preserve memories for the future.",
	"Library": "Browse books and documents.",
	"Internet": "Explore the internet.",
	"Files": "Manage personal files.",
	"Settings": "Configure WOM-Pi.",
	"Shutdown": "Switch off WOM-Pi safely."
}

var status_label: Label


func _ready() -> void:
	theme = RetroTheme.create()
	create_desktop()


func create_desktop() -> void:
	# Background.
	var background = ColorRect.new()
	background.color = WomPalette.DARK_BLUE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(background)

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Main vertical layout.
	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 0)

	add_child(layout)

	layout.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	layout.add_child(create_header())
	layout.add_child(create_application_area())
	layout.add_child(create_status_bar())


func create_header() -> PanelContainer:
	var panel = PanelContainer.new()

	panel.add_theme_stylebox_override(
		"panel",
		create_flat_style(WomPalette.LIGHT_GREY)
	)

	panel.custom_minimum_size.y = 42

	var row = HBoxContainer.new()
	panel.add_child(row)

	var title = create_label(
		"WOM-Pi Workbench",
		WomPalette.BLACK
	)

	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)

	var version = create_label(
		"V0.1.0",
		WomPalette.BLACK
	)

	row.add_child(version)

	return panel


func create_application_area() -> MarginContainer:
	var margin = MarginContainer.new()

	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var panel = PanelContainer.new()
	margin.add_child(panel)

	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)

	panel.add_child(layout)

	# Application window title bar.
	var title_bar = PanelContainer.new()

	title_bar.add_theme_stylebox_override(
		"panel",
		create_flat_style(WomPalette.MID_BLUE)
	)

	title_bar.custom_minimum_size.y = 36

	var title = create_label(
		"Personal Computing Environment",
		WomPalette.BLACK
	)

	title_bar.add_child(title)
	layout.add_child(title_bar)

	# Application grid.
	var grid = GridContainer.new()

	grid.columns = 4

	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL

	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)

	layout.add_child(grid)

	for application_name in APPLICATIONS:
		grid.add_child(
			create_application_button(application_name)
		)

	return margin


func create_application_button(
	application_name: String
) -> Button:

	var button = Button.new()

	button.text = application_name

	var icon_path = (
    "res://assets/icons/"
	+ ICONS[application_name]
	+ ".png"
)

	var icon_texture = load(icon_path) as Texture2D

	if icon_texture != null:
		button.icon = icon_texture

	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP

	button.expand_icon = true

	button.add_theme_constant_override(
		"icon_max_width", 64
	)

	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	button.add_theme_font_size_override(
		"font_size", 26
	)

	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	button.custom_minimum_size = Vector2(120, 90)

	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL

	button.pressed.connect(
		open_application.bind(application_name)
	)

	button.mouse_entered.connect(
		show_application_status.bind(application_name)
	)

	button.mouse_exited.connect(reset_status)

	button.focus_entered.connect(
		show_application_status.bind(application_name)
	)

	button.focus_exited.connect(reset_status)

	return button


func create_status_bar() -> PanelContainer:
	var panel = PanelContainer.new()

	panel.custom_minimum_size.y = 42

	panel.add_theme_stylebox_override(
		"panel",
		create_flat_style(WomPalette.LIGHT_GREY)
	)

	var row = HBoxContainer.new()

	row.add_theme_constant_override("separation", 16)

	panel.add_child(row)

	var system_label = create_label(
		"WOM-Pi",
		WomPalette.BLACK
	)

	row.add_child(system_label)

	status_label = create_label(
		"System ready.",
		WomPalette.BLACK
	)

	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	row.add_child(status_label)

	return panel


func create_label(
	content: String,
	colour: Color
) -> Label:

	var label = Label.new()

	label.text = content

	label.add_theme_font_size_override(
		"font_size", 13
	)

	label.add_theme_color_override(
		"font_color", colour
	)

	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	return label


func create_flat_style(colour: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()

	style.bg_color = colour

	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4

	style.anti_aliasing = false

	return style


func show_application_status(
	application_name: String
) -> void:

	status_label.text = DESCRIPTIONS[application_name]


func reset_status() -> void:
	status_label.text = "System ready."


func open_application(application_name: String) -> void:
	print("Opening application: ", application_name)

	var scene_path: String = ""

	match application_name:
		"Hi-Fi":
			scene_path = "res://scenes/rooms/hifi_room.tscn"

		"Cinema":
			scene_path = "res://scenes/rooms/cinema_room.tscn"

		"Arcade":
			scene_path = "res://scenes/rooms/arcade_room.tscn"

		_:
			status_label.text = application_name + " selected."
			return

	print("Loading scene: ", scene_path)

	if not ResourceLoader.exists(scene_path):
		push_error("Scene not found: " + scene_path)
		status_label.text = "Application scene not found."
		return

	var result = get_tree().change_scene_to_file(scene_path)

	if result != OK:
		push_error("Scene loading failed: " + error_string(result))
		status_label.text = "Unable to open " + application_name
	else:
		print("Scene loaded successfully.")
