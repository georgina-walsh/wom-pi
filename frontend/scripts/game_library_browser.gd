
class_name GameLibraryBrowser
extends Window
## Graphical browser for the retro game collection.

signal game_selected(game: Dictionary)

var library: GameLibrary
var category: String

var search_field: LineEdit
var platform_selector: OptionButton
var game_list: ItemList
var details_label: Label
var status_label: Label
var play_button: Button

var platform_ids: Array[String] = []
var displayed_games: Array[Dictionary] = []


func _init(
	game_library: GameLibrary,
	game_category: String
) -> void:

	library = game_library
	category = game_category


func _ready() -> void:
	title = "WOM-Pi / " + category + " Collection"

	size = Vector2i(600, 420)

	unresizable = true
	exclusive = true
	transient = true

	close_requested.connect(queue_free)

	create_interface()
	populate_platforms()
	populate_games()


func create_interface() -> void:
	var background = ColorRect.new()

	background.color = WomPalette.NAVY
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(background)

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var margin = MarginContainer.new()

	add_child(margin)

	margin.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var layout = VBoxContainer.new()

	layout.theme = RetroTheme.create()

	layout.add_theme_constant_override(
		"separation", 8
	)

	margin.add_child(layout)

	layout.add_child(create_search_row())
	layout.add_child(create_game_list())
	layout.add_child(create_details_panel())

	status_label = create_label("Game library ready.")

	layout.add_child(status_label)
	layout.add_child(create_button_row())


func create_search_row() -> HBoxContainer:
	var row = HBoxContainer.new()

	row.add_theme_constant_override(
		"separation", 8
	)

	search_field = LineEdit.new()

	search_field.placeholder_text = "Find a game..."

	search_field.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	search_field.add_theme_font_size_override(
		"font_size", 13
	)

	search_field.text_changed.connect(
		on_search_changed
	)

	row.add_child(search_field)

	platform_selector = OptionButton.new()

	platform_selector.custom_minimum_size.x = 170

	platform_selector.add_theme_font_size_override(
		"font_size", 13
	)

	platform_selector.item_selected.connect(
		on_platform_selected
	)

	row.add_child(platform_selector)

	return row


func create_game_list() -> ItemList:
	game_list = ItemList.new()

	game_list.size_flags_vertical = (
		Control.SIZE_EXPAND_FILL
	)

	game_list.add_theme_font_size_override(
		"font_size", 13
	)

	game_list.add_theme_constant_override(
		"v_separation", 8
	)

	game_list.item_selected.connect(
		show_game_details
	)

	game_list.item_activated.connect(
		play_game
	)

	return game_list


func create_details_panel() -> PanelContainer:
	var panel = PanelContainer.new()

	panel.custom_minimum_size.y = 100

	details_label = create_label(
		"Select a game to view its details."
	)

	details_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	panel.add_child(details_label)

	return panel


func create_button_row() -> HBoxContainer:
	var row = HBoxContainer.new()

	row.add_theme_constant_override(
		"separation", 8
	)

	play_button = create_button("Play Game")

	play_button.pressed.connect(
		play_selected_game
	)

	row.add_child(play_button)

	var refresh_button = create_button(
		"Refresh Library"
	)

	refresh_button.pressed.connect(
		refresh_library
	)

	row.add_child(refresh_button)

	var close_button = create_button("Close")

	close_button.pressed.connect(queue_free)

	row.add_child(close_button)

	return row


func create_button(content: String) -> Button:
	var button = Button.new()

	button.text = content

	button.add_theme_font_size_override(
		"font_size", 13
	)

	button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	return button


func create_label(content: String) -> Label:
	var label = Label.new()

	label.text = content

	label.add_theme_font_size_override(
		"font_size", 13
	)

	return label


func populate_platforms() -> void:
	platform_selector.clear()

	platform_ids = library.get_platform_ids(category)

	platform_selector.add_item("All platforms")

	for platform_id in platform_ids:
		platform_selector.add_item(
			library.get_platform_name(platform_id)
		)

	platform_selector.select(0)


func get_selected_platform() -> String:
	var index = platform_selector.selected

	if index <= 0:
		return ""

	return platform_ids[index - 1]


func populate_games() -> void:
	game_list.clear()

	displayed_games = library.get_games(
		category,
		get_selected_platform(),
		search_field.text
	)

	for game in displayed_games:
		game_list.add_item(
			"%s  [%s]" % [
				game["title"],
				game["platform"]
			]
		)

	status_label.text = (
		str(displayed_games.size())
		+ " games available."
	)

	play_button.disabled = displayed_games.is_empty()

	if displayed_games.is_empty():
		details_label.text = (
			"No games found.\n"
			+ "Add game files to your media/games directory."
		)

	else:
		game_list.select(0)
		show_game_details(0)


func show_game_details(index: int) -> void:
	if index < 0 or index >= displayed_games.size():
		return

	var game = displayed_games[index]

	details_label.text = (
		str(game["title"])
		+ "\nPlatform: " + str(game["platform"])
		+ "\nFormat: " + str(game["format"])
		+ "  |  Size: " + format_size(game["size"])
		+ "\nEmulator core: " + str(game["core"])
	)


func format_size(bytes: int) -> String:
	if bytes >= 1048576:
		return "%.1f MB" % (
			float(bytes) / 1048576.0
		)

	if bytes >= 1024:
		return "%.1f KB" % (
			float(bytes) / 1024.0
		)

	return str(bytes) + " bytes"


func on_search_changed(_query: String) -> void:
	populate_games()


func on_platform_selected(_index: int) -> void:
	populate_games()


func refresh_library() -> void:
	library.scan()
	populate_games()


func play_selected_game() -> void:
	var selected = game_list.get_selected_items()

	if selected.is_empty():
		return

	play_game(selected[0])


func play_game(index: int) -> void:
	if index < 0 or index >= displayed_games.size():
		return

	var game = displayed_games[index]

	if not FileAccess.file_exists(game["path"]):
		status_label.text = "Game file not found."
		return

	game_selected.emit(game)

	status_label.text = (
		"Selected: " + str(game["title"])
	)
