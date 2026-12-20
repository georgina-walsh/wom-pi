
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
	"Amplifier": "Adjust the audio asettings.",
	"Radio Tuner": "Listen to internet radio.",
	"Record Collection": "Browse your music library.",
	"Cassette Collection": "Browse your playlists.",
	"Speaker": "Hi-Fi loudspeaker.",
	"Exit": "Return to the WOM-Pi desktop."
}

var room: Control
var status_label: Label
var status_text: String = "Hi-Fi ready."
var play_button: Button
var volume_label: Label
var progress_slider: HSlider
var elapsed_label: Label
var duration_label: Label
var music_library: MusicLibrary
var playlist_manager: PlaylistManager
var shuffle_button: Button
var repeat_button: Button

var is_seeking: bool = false


func _ready() -> void:
	theme = RetroTheme.create()
	initialise_music_library()
	playlist_manager = PlaylistManager.new()

	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	create_room()
	create_equipment()
	create_hotspots()
	create_interface()

	MusicPlayer.playback_mode_changed.connect(
	update_playback_modes
	)

	MusicPlayer.queue_changed.connect(
		update_playback_status
	)

	update_playback_modes()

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
	create_playback_controls()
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

	panel.position = Vector2(0, 410)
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
				open_music_library()
			else:
				MusicPlayer.toggle_playback()

		"Record Collection":
			open_music_library()

		"Cassette Deck", "Cassette Collection":
			open_playlist_browser()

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
	if MusicPlayer.play_single(path):
		update_playback_status()
	else:
		status_text = "Unable to play this file."
		status_label.text = status_text



func update_playback_status() -> void:
	if MusicPlayer.current_track.is_empty():
		status_text = "Hi-Fi ready."

	elif MusicPlayer.is_playing():
		status_text = "Playing: " + MusicPlayer.current_track

	elif MusicPlayer.player.stream_paused:
		status_text = "Paused: " + MusicPlayer.current_track

	else:
		status_text = "Stopped: " + MusicPlayer.current_track

	if MusicPlayer.get_queue_size() > 1:
		status_text += " [%d/%d]" % [
			MusicPlayer.get_queue_position(),
			MusicPlayer.get_queue_size()
		]

	status_label.text = status_text

	if MusicPlayer.is_playing():
		play_button.text = "Pause"
	else:
		play_button.text = "Play"



func return_to_desktop() -> void:
	get_tree().change_scene_to_file(DESKTOP_PATH)



func create_playback_controls() -> void:
	var panel = PanelContainer.new()

	panel.position = Vector2(0, 436)
	panel.size = Vector2(640, 76)

	panel.add_theme_stylebox_override(
		"panel",
		create_panel_style(WomPalette.NAVY)
	)

	add_child(panel)

	var layout = VBoxContainer.new()

	layout.add_theme_constant_override(
		"separation", 4
	)

	panel.add_child(layout)

	layout.add_child(create_progress_row())
	layout.add_child(create_controls_row())


func create_progress_row() -> HBoxContainer:
	var row = HBoxContainer.new()

	row.add_theme_constant_override(
		"separation", 8
	)

	elapsed_label = create_small_label("0:00")
	elapsed_label.custom_minimum_size.x = 45

	row.add_child(elapsed_label)

	progress_slider = HSlider.new()

	progress_slider.min_value = 0.0
	progress_slider.max_value = 1.0
	progress_slider.step = 0.1

	progress_slider.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	progress_slider.editable = false

	progress_slider.drag_started.connect(
		begin_seek
	)

	progress_slider.drag_ended.connect(
		end_seek
	)

	row.add_child(progress_slider)

	duration_label = create_small_label("0:00")
	duration_label.custom_minimum_size.x = 45

	row.add_child(duration_label)

	shuffle_button = create_control_button("Shuffle")

	shuffle_button.custom_minimum_size.x = 90

	shuffle_button.pressed.connect(
		MusicPlayer.toggle_shuffle
	)

	row.add_child(shuffle_button)

	repeat_button = create_control_button("Repeat: Off")

	repeat_button.custom_minimum_size.x = 110

	repeat_button.pressed.connect(
		MusicPlayer.cycle_repeat_mode
	)

	row.add_child(repeat_button)

	return row


func create_controls_row() -> HBoxContainer:
	var row = HBoxContainer.new()

	row.add_theme_constant_override(
		"separation", 8
	)

	var open_button = create_control_button("Library")

	open_button.pressed.connect(open_music_library)

	row.add_child(open_button)

	var playlists_button = create_control_button(
    "Playlists"
	)

	playlists_button.pressed.connect(
		open_playlist_browser
	)

	row.add_child(playlists_button)

	var previous_button = create_control_button("<<")

	previous_button.custom_minimum_size.x = 36

	previous_button.pressed.connect(
		MusicPlayer.play_previous
	)

	row.add_child(previous_button)

	play_button = create_control_button("Play")

	play_button.pressed.connect(toggle_music)

	row.add_child(play_button)

	var stop_button = create_control_button("Stop")

	stop_button.pressed.connect(MusicPlayer.stop)

	row.add_child(stop_button)

	var next_button = create_control_button(">>")

	next_button.custom_minimum_size.x = 36

	next_button.pressed.connect(
		MusicPlayer.play_next
	)

	row.add_child(next_button)

	var spacer = Control.new()

	spacer.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	row.add_child(spacer)

	row.add_child(create_small_label("Volume"))

	var volume_slider = HSlider.new()

	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01

	volume_slider.value = MusicPlayer.volume
	volume_slider.custom_minimum_size.x = 90

	volume_slider.value_changed.connect(
		change_volume
	)

	row.add_child(volume_slider)

	volume_label = create_small_label(
		str(roundi(MusicPlayer.volume * 100)) + "%"
	)

	volume_label.custom_minimum_size.x = 40

	row.add_child(volume_label)

	return row


func create_control_button(content: String) -> Button:
	var button = Button.new()

	button.text = content

	button.add_theme_font_size_override(
		"font_size", 13
	)

	button.custom_minimum_size.x = 70

	return button


func create_small_label(content: String) -> Label:
	var label = Label.new()

	label.text = content

	label.add_theme_font_size_override(
		"font_size", 13
	)

	return label


func toggle_music() -> void:
	if MusicPlayer.current_path.is_empty():
		open_music_library()
	else:
		MusicPlayer.toggle_playback()


func change_volume(value: float) -> void:
	MusicPlayer.set_volume(value)

	volume_label.text = str(
		roundi(value * 100)
	) + "%"



func _process(_delta: float) -> void:
	if not is_instance_valid(progress_slider):
		return

	var duration = MusicPlayer.get_track_duration()
	var position = MusicPlayer.get_playback_position()

	progress_slider.max_value = maxf(
		duration, 1.0
	)

	progress_slider.editable = (
		duration > 0.0 and MusicPlayer.player.playing
	)

	if not is_seeking:
		progress_slider.set_value_no_signal(position)

		elapsed_label.text = format_time(position)

	duration_label.text = format_time(duration)


func begin_seek() -> void:
	is_seeking = true


func end_seek(value_changed: bool) -> void:
	if value_changed:
		MusicPlayer.seek(progress_slider.value)

	is_seeking = false


func format_time(seconds: float) -> String:
	var total_seconds = int(maxf(seconds, 0.0))

	var minutes = floori(total_seconds / 60.0)
	var remaining_seconds = total_seconds % 60

	return "%d:%02d" % [
		minutes,
		remaining_seconds
	]


func initialise_music_library() -> void:
	var project_directory = ProjectSettings.globalize_path(
        "res://"
	)

	var music_directory = project_directory.path_join(
        "../media/music"
	).simplify_path()

	music_library = MusicLibrary.new(music_directory)

	var tracks = music_library.scan()

	print("Music directory: ", music_directory)
	print("Music library: ", tracks.size(), " tracks found.")

	for track in tracks:
		print(
			track["artist"], " / ",
			track["album"], " / ",
			track["title"]
		)


func open_music_library() -> void:
	var browser = MusicLibraryBrowser.new(
		music_library
	)

	add_child(browser)

	browser.popup_centered()


func open_playlist_browser() -> void:
	var browser = PlaylistBrowser.new(
		playlist_manager,
		music_library
	)

	add_child(browser)

	browser.popup_centered()



func update_playback_modes() -> void:
	if MusicPlayer.shuffle_enabled:
		shuffle_button.text = "Shuffle: On"

		shuffle_button.add_theme_color_override(
			"font_color", WomPalette.LIGHT_GREEN
		)

		shuffle_button.add_theme_color_override(
			"font_hover_color", WomPalette.LIGHT_GREEN
		)

	else:
		shuffle_button.text = "Shuffle: Off"

		shuffle_button.remove_theme_color_override(
            "font_color"
		)

		shuffle_button.remove_theme_color_override(
            "font_hover_color"
		)

	match MusicPlayer.repeat_mode:
		0:
			repeat_button.text = "Repeat: Off"

		1:
			repeat_button.text = "Repeat: All"

		2:
			repeat_button.text = "Repeat: One"
