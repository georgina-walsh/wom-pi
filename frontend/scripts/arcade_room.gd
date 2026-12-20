
extends Control
## Interactive WOM-Pi retro arcade.

const DESKTOP_PATH = "res://scenes/core/desktop.tscn"

const BACKGROUND = preload(
    "res://assets/backgrounds/arcade/room.png"
)

const SPRITE_PATH = "res://assets/sprites/arcade/"

const DESCRIPTIONS = {
	"Amiga": "Browse your Commodore Amiga games.",
	"Arcade": "Play classic arcade games.",
	"Console": "Browse your retro console collection.",
	"Exit": "Return to the WOM-Pi desktop."
}

var room: Control
var status_label: Label
var game_library: GameLibrary

var status_text: String = "Retro arcade ready."


func _ready() -> void:
	theme = RetroTheme.create()

	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	initialise_game_library()

	create_room()
	create_equipment()
	create_interface()


func create_room() -> void:
	room = Control.new()

	room.size = Vector2(320, 256)
	room.scale = Vector2(2, 2)

	add_child(room)

	var background = TextureRect.new()

	background.texture = BACKGROUND
	background.size = Vector2(320, 256)

	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	room.add_child(background)


func create_equipment() -> void:
	create_equipment_sprite(
		"Amiga",
		"amiga.png",
		Vector2(15, 59)
	)

	create_equipment_sprite(
		"Arcade",
		"arcade.png",
		Vector2(96, 59)
	)

	create_equipment_sprite(
		"Console",
		"console.png",
		Vector2(177, 59)
	)

	create_equipment_sprite(
		"Exit",
		"door.png",
		Vector2(263, 56)
	)


func create_equipment_sprite(
	equipment_name: String,
	filename: String,
	location: Vector2
) -> void:

	var texture = load(SPRITE_PATH + filename)

	var button = TextureButton.new()

	button.texture_normal = texture
	button.position = location
	button.size = texture.get_size()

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


func create_interface() -> void:
	create_header()
	create_status_bar()


func create_header() -> void:
	var panel = PanelContainer.new()

	panel.position = Vector2.ZERO
	panel.size = Vector2(640, 26)

	panel.add_theme_stylebox_override(
		"panel", create_panel_style()
	)

	add_child(panel)

	var row = HBoxContainer.new()

	panel.add_child(row)

	var title_label = Label.new()

	title_label.text = "WOM-Pi / Retro Arcade"

	title_label.add_theme_font_size_override(
		"font_size", 13
	)

	title_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	row.add_child(title_label)

	var desktop_button = Button.new()

	desktop_button.text = "Desktop"

	desktop_button.add_theme_font_size_override(
		"font_size", 13
	)

	desktop_button.pressed.connect(
		return_to_desktop
	)

	row.add_child(desktop_button)


func create_status_bar() -> void:
	var panel = PanelContainer.new()

	panel.position = Vector2(0, 486)
	panel.size = Vector2(640, 26)

	panel.add_theme_stylebox_override(
		"panel", create_panel_style()
	)

	add_child(panel)

	status_label = Label.new()

	status_label.text = status_text

	status_label.add_theme_font_size_override(
		"font_size", 13
	)

	panel.add_child(status_label)


func create_panel_style() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()

	style.bg_color = WomPalette.NAVY

	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 2
	style.content_margin_bottom = 2

	style.anti_aliasing = false

	return style


func highlight_equipment(
	button: TextureButton,
	equipment_name: String
) -> void:

	button.modulate = Color(1.2, 1.2, 1.2)

	status_label.text = DESCRIPTIONS.get(
		equipment_name, equipment_name
	)


func unhighlight_equipment(
	button: TextureButton
) -> void:

	button.modulate = Color.WHITE

	status_label.text = status_text


func select_equipment(equipment_name: String) -> void:
	match equipment_name:
		"Exit":
			return_to_desktop()

		"Amiga", "Arcade", "Console":
			open_game_library(equipment_name)


func open_game_library(category: String) -> void:
	game_library.scan()

	var browser = GameLibraryBrowser.new(
		game_library,
		category
	)

	browser.game_selected.connect(
		on_game_selected
	)

	add_child(browser)

	browser.popup_centered()


func return_to_desktop() -> void:
	get_tree().change_scene_to_file(DESKTOP_PATH)


func initialise_game_library() -> void:
	game_library = GameLibrary.new(
		WomPaths.games_directory()
	)

	game_library.scan()

	print("Game directory: ", WomPaths.games_directory())
	print("Games discovered: ", game_library.games.size())

	for game in game_library.games:
		print(
			game["title"],
			" [",
			game["platform"],
			"]"
		)
  
  
func on_game_selected(game: Dictionary) -> void:
	status_text = (
		"Selected game: " + str(game["title"])
	)

	status_label.text = status_text

	print("Game selected: ", game["title"])
	print("Game path: ", game["path"])
	print("Platform: ", game["platform"])
	print("Required core: ", game["core"])
