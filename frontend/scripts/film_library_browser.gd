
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
var viewing_selector: OptionButton
var progress_bar: ProgressBar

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
    layout.add_child(create_viewing_filter_row())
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

    panel.custom_minimum_size.y = 100

    var layout = VBoxContainer.new()

    layout.add_theme_constant_override(
        "separation", 6
    )

    panel.add_child(layout)

    details_label = create_label(
        "Select a film to view its details."
    )

    details_label.autowrap_mode = (
        TextServer.AUTOWRAP_WORD_SMART
    )

    layout.add_child(details_label)

    progress_bar = ProgressBar.new()

    progress_bar.min_value = 0.0
    progress_bar.max_value = 100.0
    progress_bar.value = 0.0

    progress_bar.show_percentage = false

    progress_bar.custom_minimum_size.y = 12

    var background = StyleBoxFlat.new()

    background.bg_color = WomPalette.BLACK
    background.anti_aliasing = false

    var fill = StyleBoxFlat.new()

    fill.bg_color = WomPalette.LIGHT_GREEN
    fill.anti_aliasing = false

    progress_bar.add_theme_stylebox_override(
        "background", background
    )

    progress_bar.add_theme_stylebox_override(
        "fill", fill
    )

    layout.add_child(progress_bar)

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

    var matching_films = library.get_films(
        search_field.text,
        get_selected_category()
    )

    displayed_films = filter_by_viewing_status(
        matching_films
    )

    var history = VideoPlayer.viewing_history

    for film in displayed_films:
        var path: String = film["path"]

        var progress = history.get_progress_percentage(
            path
        )

        var viewing_status: String = ""

        if history.is_completed(path):
            viewing_status = " - Watched"

        elif progress > 0.0:
            viewing_status = (
                " - %.0f%% watched" % progress
            )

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
        progress_bar.value = 0.0
        progress_bar.hide()
        watch_button.text = "Watch Film"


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
    var path: String = film["path"]

    var history = VideoPlayer.viewing_history

    var progress = history.get_progress_percentage(
        path
    )

    var resume_position = history.get_resume_position(
        path
    )

    var viewing_status = "Unwatched"

    if history.is_completed(path):
        viewing_status = "Watched"

    elif resume_position > 0.0:
        viewing_status = (
            "Resume from "
            + format_viewing_time(resume_position)
        )

    elif history.has_history(path):
        viewing_status = "Previously opened"

    details_label.text = (
        str(film["title"])
        + "\nFormat: " + str(film["format"])
        + "  |  Size: " + format_size(film["size"])
        + "\nCategory: " + str(film["category"])
        + "\nStatus: " + viewing_status
    )

    progress_bar.value = progress

    progress_bar.visible = history.has_history(path)

    if resume_position > 0.0:
        watch_button.text = "Resume Film"
    else:
        watch_button.text = "Watch Film"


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



func create_viewing_filter_row() -> HBoxContainer:
    var row = HBoxContainer.new()

    row.add_theme_constant_override(
        "separation", 8
    )

    row.add_child(create_label("Show:"))

    viewing_selector = OptionButton.new()

    viewing_selector.size_flags_horizontal = (
        Control.SIZE_EXPAND_FILL
    )

    viewing_selector.add_theme_font_size_override(
        "font_size", 13
    )

    viewing_selector.add_item("All films", 0)
    viewing_selector.add_item("Recently watched", 1)
    viewing_selector.add_item("Continue watching", 2)
    viewing_selector.add_item("Watched", 3)
    viewing_selector.add_item("Unwatched", 4)

    viewing_selector.select(0)

    viewing_selector.item_selected.connect(
        on_viewing_filter_changed
    )

    row.add_child(viewing_selector)

    return row


func on_viewing_filter_changed(_index: int) -> void:
    populate_films()



func filter_by_viewing_status(
    films: Array[Dictionary]
) -> Array[Dictionary]:

    var results: Array[Dictionary] = []

    var history = VideoPlayer.viewing_history

    var filter_id = viewing_selector.get_selected_id()

    for film in films:
        var path: String = film["path"]

        match filter_id:
            0:
                results.append(film)

            1:
                if history.has_history(path):
                    results.append(film)

            2:
                if history.get_resume_position(path) > 0.0:
                    results.append(film)

            3:
                if history.is_completed(path):
                    results.append(film)

            4:
                if not history.has_history(path):
                    results.append(film)

    if filter_id in [1, 2]:
        results.sort_custom(
            func(a: Dictionary, b: Dictionary) -> bool:
                return history.get_last_watched(a["path"]) \
                    > history.get_last_watched(b["path"])
        )

    return results
