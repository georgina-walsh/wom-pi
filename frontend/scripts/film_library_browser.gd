
class_name FilmLibraryBrowser
extends Window
## Graphical browser for the WOM-Pi film collection.

signal film_selected(path: String, start_time: float)

var library: FilmLibrary

var search_field: LineEdit
var category_selector: OptionButton
var film_list: ItemList
var details_label: Label
var status_label: Label
var watch_button: Button

var displayed_films: Array[Dictionary] = []


func _init(film_library: FilmLibrary) -> void:
    library = film_library


func _ready() -> void:
    title = "WOM-Pi / VHS Collection"

    size = Vector2i(600, 420)

    unresizable = true
    exclusive = true
    transient = true

    close_requested.connect(queue_free)

    create_interface()
    populate_categories()
    populate_films()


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

    for side in ["left", "right", "top", "bottom"]:
        margin.add_theme_constant_override(
            "margin_" + side, 12
        )

    var layout = VBoxContainer.new()

    layout.theme = RetroTheme.create()

    layout.add_theme_constant_override(
        "separation", 10
    )

    margin.add_child(layout)

    layout.add_child(create_search_row())
    layout.add_child(create_film_list())
    layout.add_child(create_details_panel())

    status_label = create_label("Film library ready.")

    layout.add_child(status_label)
    layout.add_child(create_buttons())


func create_search_row() -> HBoxContainer:
    var row = HBoxContainer.new()

    row.add_theme_constant_override(
        "separation", 8
    )

    row.add_child(create_label("Search:"))

    search_field = LineEdit.new()

    search_field.placeholder_text = "Find a film..."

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

    category_selector = OptionButton.new()

    category_selector.custom_minimum_size.x = 150
    category_selector.fit_to_longest_item = false

    category_selector.add_theme_font_size_override(
        "font_size", 13
    )

    category_selector.item_selected.connect(
        on_category_selected
    )

    row.add_child(category_selector)

    return row


func create_film_list() -> ItemList:
    film_list = ItemList.new()

    film_list.size_flags_vertical = (
        Control.SIZE_EXPAND_FILL
    )

    film_list.add_theme_font_size_override(
        "font_size", 13
    )

    film_list.add_theme_constant_override(
        "v_separation", 8
    )

    film_list.item_selected.connect(
        show_film_details
    )

    film_list.item_activated.connect(
        watch_film
    )

    return film_list


func create_details_panel() -> PanelContainer:
    var panel = PanelContainer.new()

    panel.custom_minimum_size.y = 76

    details_label = create_label(
        "Select a film to view its details."
    )

    details_label.autowrap_mode = (
        TextServer.AUTOWRAP_WORD_SMART
    )

    panel.add_child(details_label)

    return panel


func create_buttons() -> HBoxContainer:
    var row = HBoxContainer.new()

    row.add_theme_constant_override(
        "separation", 8
    )

    watch_button = create_button(
        "Watch Film",
        watch_selected_film
    )

    row.add_child(watch_button)

    row.add_child(
        create_button(
            "Refresh Library",
            refresh_library
        )
    )

    row.add_child(
        create_button("Close", queue_free)
    )

    return row


func create_label(content: String) -> Label:
    var label = Label.new()

    label.text = content

    label.add_theme_font_size_override(
        "font_size", 13
    )

    return label


func create_button(
    content: String,
    action: Callable
) -> Button:

    var button = Button.new()

    button.text = content

    button.size_flags_horizontal = (
        Control.SIZE_EXPAND_FILL
    )

    button.add_theme_font_size_override(
        "font_size", 13
    )

    button.pressed.connect(action)

    return button


func populate_categories() -> void:
    category_selector.clear()

    category_selector.add_item("All categories")

    for category in library.get_categories():
        category_selector.add_item(category)

    category_selector.select(0)


func populate_films() -> void:
    film_list.clear()

    displayed_films = library.get_films(
        search_field.text,
        get_selected_category()
    )


    for film in displayed_films:
        var path: String = film["path"]

        var progress = (
            VideoPlayer.viewing_history.get_progress_percentage(
                path
            )
        )

        var viewing_status = ""

        if VideoPlayer.viewing_history.is_completed(path):
            viewing_status = " - Watched"

        elif progress > 0.0:
            viewing_status = " - %.0f%% watched" % progress

        film_list.add_item(
            "%s  [%s]%s" % [
                film["title"],
                film["format"],
                viewing_status
            ]
        )


    status_label.text = (
        str(displayed_films.size())
        + " films available."
    )

    watch_button.disabled = displayed_films.is_empty()

    if not displayed_films.is_empty():
        film_list.select(0)
        show_film_details(0)

    else:
        details_label.text = "No films found."


func get_selected_category() -> String:
    if category_selector.selected <= 0:
        return ""

    return category_selector.get_item_text(
        category_selector.selected
    )


func on_search_changed(_query: String) -> void:
    populate_films()


func on_category_selected(_index: int) -> void:
    populate_films()


func show_film_details(index: int) -> void:
    if index < 0 or index >= displayed_films.size():
        return

    var film = displayed_films[index]

    details_label.text = (
        str(film["title"])
        + "\nFormat: " + str(film["format"])
        + "  |  Size: " + format_size(film["size"])
        + "\nCategory: " + str(film["category"])
    )


func format_size(bytes: int) -> String:
    if bytes >= 1073741824:
        return "%.2f GB" % (
            float(bytes) / 1073741824.0
        )

    if bytes >= 1048576:
        return "%.1f MB" % (
            float(bytes) / 1048576.0
        )

    return "%.1f KB" % (
        float(bytes) / 1024.0
    )


func watch_selected_film() -> void:
    var selected = film_list.get_selected_items()

    if selected.is_empty():
        status_label.text = "Select a film first."
        return

    watch_film(selected[0])




func watch_film(index: int) -> void:
    if index < 0 or index >= displayed_films.size():
        return

    var film = displayed_films[index]
    var path: String = film["path"]

    if not FileAccess.file_exists(path):
        status_label.text = "Film file not found."
        return

    if not VideoPlayer.is_vlc_available():
        status_label.text = "VLC is not installed."
        return

    if VideoPlayer.is_playing():
        status_label.text = "A film is already playing."
        return

    var resume_position = (
        VideoPlayer.viewing_history.get_resume_position(
            path
        )
    )

    if resume_position > 0.0:
        show_resume_dialog(path, resume_position)
    else:
        launch_film(path, 0.0)


func refresh_library() -> void:
    library.scan()

    populate_categories()
    populate_films()



func show_resume_dialog(
    path: String,
    position: float
) -> void:

    var dialog = ConfirmationDialog.new()

    dialog.title = "Resume Film"

    dialog.dialog_text = (
        "Continue watching from "
        + format_viewing_time(position)
        + "?"
    )

    dialog.ok_button_text = "Resume Film"
    dialog.cancel_button_text = "Cancel"

    dialog.add_button(
        "Watch from Beginning",
        true,
        "restart"
    )

    add_child(dialog)

    dialog.confirmed.connect(
        func():
            dialog.queue_free()
            launch_film(path, position)
    )

    dialog.custom_action.connect(
        func(action):
            if action == "restart":
                dialog.queue_free()
                launch_film(path, 0.0)
    )

    dialog.canceled.connect(dialog.queue_free)

    dialog.popup_centered(Vector2i(420, 150))


func launch_film(
    path: String,
    start_time: float
) -> void:

    film_selected.emit(path, start_time)

    if VideoPlayer.is_playing():
        queue_free()
    else:
        status_label.text = VideoPlayer.last_error


func format_viewing_time(seconds: float) -> String:
    var total = int(seconds)

    var hours = int(total / 3600.0)
    var minutes = int(total / 60.0) % 60
    var remaining_seconds = total % 60

    if hours > 0:
        return "%d:%02d:%02d" % [
            hours,
            minutes,
            remaining_seconds
        ]

    return "%d:%02d" % [
        minutes,
        remaining_seconds
    ]
