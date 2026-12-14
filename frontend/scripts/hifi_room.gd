
extends Control
## Interactive WOM-Pi hi-fi environment.

const DESKTOP_PATH = "res://scenes/core/desktop.tscn"

const BACKGROUND = preload(
    "res://assets/backgrounds/hifi/room.png"
)

const SPRITE_PATH = "res://assets/sprites/hifi/"

const DESCRIPTIONS = {
	"Turntable": "Select and play a vinyl record.",
	"Cassette Deck": "Play a cassette playlist.",
	"Amplifier": "Adjust the audio settings.",
	"Radio Tuner": "Listen to internet radio.",
	"Record Collection": "Browse your music library.",
	"Cassette Collection": "Browse your playlists.",
	"Speaker": "Hi-Fi loudspeaker.",
	"Exit": "Return to the WOM-Pi desktop."
}

var room: Control
var status_label: Label
var status_text: String = "Hi-Fi ready."


func _ready() -> void:
	theme = RetroTheme.create()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	create_room()
	create_equipment()
	create_hotspots()
	create_interface()

	MusicPlayer.playback_changed.connect(
		func(_playing): update_playback_status()
	)

	update_playback_status()


func create_room() -> void:
	room = Control.new()

	room.size = Vector2(320, 256)
	room.scale = Vector2(2, 2)

	add_child(room)

	var background = TextureRect.new()

	background.texture = BACKGROUND
	background.position = Vector2.ZERO
	background.size = Vector2(320, 256)

	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	room.add_child(background)


func create_equipment() -> void:
	create_equipment_sprite(
		"turntable",
		"Turntable",
		Vector2(104, 58)
	)

	create_equipment_sprite(
		"cassette_deck",
		"Cassette Deck",
		Vector2(104, 89)
	)

	create_equipment_sprite(
		"amplifier",
		"Amplifier",
		Vector2(104, 109)
	)

	create_equipment_sprite(
		"radio",
		"Radio Tuner",
		Vector2(104, 131)
	)

	create_equipment_sprite(
		"speaker",
		"Speaker",
		Vector2(80, 145)
	)

	create_equipment_sprite(
		"speaker",
		"Speaker",
		Vector2(225, 145)
	)

	create_equipment_sprite(
		"cassette_collection",
		"Cassette Collection",
		Vector2(174, 158)
	)


func create_equipment_sprite(
	filename: String,
	equipment_name: String,
	location: Vector2
) -> void:

	var sprite_texture = load(
		SPRITE_PATH + filename + ".png"
	) as Texture2D

	if sprite_texture == null:
		push_error("Missing sprite: " + filename)
		return

	var button = TextureButton.new()

	button.texture_normal = sprite_texture
	button.position = location
	button.size = sprite_texture.get_size()

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	button.pressed.connect(
		select_equipment.bind(equipment_name)
	)

	button.mouse_entered.connect(
		highlight_equipment.bind(button, equipment_name)
	)

	button.mouse_exited.connect(
		unhighlight_equipment.bind(button)
	)

	button.focus_entered.connect(
		highlight_equipment.bind(button, equipment_name)
	)

	button.focus_exited.connect(
		unhighlight_equipment.bind(button)
	)

	room.add_child(button)


func create_hotspots() -> void:
	create_hotspot(
		"Record Collection",
		Vector2(12, 54),
		Vector2(67, 138)
	)

	create_hotspot(
		"Exit",
		Vector2(255, 30),
		Vector2(53, 154)
	)


func create_hotspot(
	object_name: String,
	location: Vector2,
	dimensions: Vector2
) -> void:

	var button = Button.new()

	button.position = location
	button.size = dimensions
	button.flat = true

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	var empty_style = StyleBoxEmpty.new()

	for state in [
		"normal",
		"hover",
		"pressed",
		"focus",
        "disabled"
	]:
		button.add_theme_stylebox_override(
			state,
			empty_style
		)

	button.pressed.connect(
		select_equipment.bind(object_name)
	)

	button.mouse_entered.connect(
		show_description.bind(object_name)
	)

	button.mouse_exited.connect(reset_status)

	button.focus_entered.connect(
		show_description.bind(object_name)
	)

	button.focus_exited.connect(reset_status)

	room.add_child(button)


func create_interface() -> void:
	create_header()
	create_status_bar()


func create_header() -> void:
	var panel = PanelContainer.new()

	panel.position = Vector2(0, 0)
	panel.size = Vector2(640, 26)

	panel.add_theme_stylebox_override(
		"panel",
		create_panel_style(WomPalette.NAVY)
	)

	add_child(panel)

	var row = HBoxContainer.new()

	panel.add_child(row)

	var title = Label.new()

	title.text = "WOM-Pi / Hi-Fi Room"

	title.add_theme_font_size_override(
		"font_size", 13
	)

	title.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	row.add_child(title)

	var back_button = Button.new()

	back_button.text = "Desktop"

	back_button.add_theme_font_size_override(
		"font_size", 13
	)

	back_button.pressed.connect(return_to_desktop)

	row.add_child(back_button)


func create_status_bar() -> void:
	var panel = PanelContainer.new()

	panel.position = Vector2(0, 486)
	panel.size = Vector2(640, 26)

	panel.add_theme_stylebox_override(
		"panel",
		create_panel_style(WomPalette.NAVY)
	)

	add_child(panel)

	status_label = Label.new()

	status_label.text = status_text

	status_label.add_theme_font_size_override(
		"font_size", 13
	)

	panel.add_child(status_label)


func create_panel_style(colour: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()

	style.bg_color = colour
	style.anti_aliasing = false

	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 2
	style.content_margin_bottom = 2

	return style


func highlight_equipment(
	button: TextureButton,
	equipment_name: String
) -> void:

	button.modulate = Color(1.2, 1.2, 1.2)

	show_description(equipment_name)


func unhighlight_equipment(
	button: TextureButton
) -> void:

	button.modulate = Color.WHITE

	reset_status()


func show_description(object_name: String) -> void:
	status_label.text = DESCRIPTIONS.get(
		object_name,
		object_name
	)


func reset_status() -> void:
	status_label.text = status_text


func select_equipment(equipment_name: String) -> void:
	match equipment_name:
		"Exit":
			return_to_desktop()

		"Turntable":
			if MusicPlayer.current_path.is_empty():
				open_music_file()
			else:
				MusicPlayer.toggle_playback()

		"Record Collection":
			open_music_file()

		_:
			status_text = equipment_name + " selected."
			status_label.text = status_text


func open_music_file() -> void:
	var dialog = FileDialog.new()

	dialog.title = "Select a record"
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM

	dialog.add_filter("*.mp3", "MP3 audio")
	dialog.add_filter("*.ogg", "OGG audio")
	dialog.add_filter("*.wav", "WAV audio")

	add_child(dialog)

	dialog.file_selected.connect(play_selected_file)
	dialog.file_selected.connect(
		func(_path): dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)

	dialog.popup_centered(Vector2i(580, 420))


func play_selected_file(path: String) -> void:
	if MusicPlayer.play_file(path):
		update_playback_status()
	else:
		status_text = "Unable to play this file."
		status_label.text = status_text


func update_playback_status() -> void:
	if MusicPlayer.current_track.is_empty():
		status_text = "Hi-Fi ready."

	elif MusicPlayer.is_playing():
		status_text = "Playing: " + MusicPlayer.current_track

	else:
		status_text = "Paused / stopped: " + MusicPlayer.current_track

	status_label.text = status_text


func return_to_desktop() -> void:
	get_tree().change_scene_to_file(DESKTOP_PATH)
