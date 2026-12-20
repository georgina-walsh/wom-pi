
extends Control
## Interactive WOM-Pi personal cinema.

const DESKTOP_PATH = "res://scenes/core/desktop.tscn"

const BACKGROUND = preload(
    "res://assets/backgrounds/cinema/room.png"
)

const SPRITE_PATH = "res://assets/sprites/cinema/"

const DESCRIPTIONS = {
    "Television": "Watch or resume a film.",
    "VHS Player": "Select a film to watch.",
    "VHS Collection": "Browse your film library.",
    "Exit": "Return to the WOM-Pi desktop."
}

var room: Control
var status_label: Label
var film_library: FilmLibrary

var status_text: String = "Cinema ready."


func _ready() -> void:
    theme = RetroTheme.create()
    initialise_film_library()

    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

    create_room()
    create_equipment()
    create_interface()
    
    VideoPlayer.playback_started.connect(
    on_playback_started
    )

    VideoPlayer.playback_finished.connect(
        on_playback_finished
    )

    VideoPlayer.playback_failed.connect(
        on_playback_failed
    )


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
        "Television",
        "television.png",
        Vector2(102, 86)
    )

    create_equipment_sprite(
        "VHS Player",
        "vhs_player.png",
        Vector2(108, 165)
    )

    create_equipment_sprite(
        "VHS Collection",
        "vhs_collection.png",
        Vector2(12, 44)
    )

    create_equipment_sprite(
        "Exit",
        "door.png",
        Vector2(249, 31)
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

    title_label.text = "WOM-Pi / Personal Cinema"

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

        "Television":
            resume_recent_film()

        "VHS Player", "VHS Collection":
            open_film_library()


func open_film_library() -> void:
    var browser = FilmLibraryBrowser.new(
        film_library
    )

    browser.film_selected.connect(
        on_film_selected
    )

    add_child(browser)

    browser.popup_centered()


func return_to_desktop() -> void:
    get_tree().change_scene_to_file(DESKTOP_PATH)
    
    
func initialise_film_library() -> void:
    var directory = WomPaths.films_directory()

    film_library = FilmLibrary.new(directory)

    film_library.scan()

    print("Film directory: ", directory)

    print(
        "Film library: ",
        film_library.films.size(),
        " films found."
    )

    for film in film_library.films:
        print(film["title"], " / ", film["format"])


func on_film_selected(
    path: String,
    start_time: float = 0.0
) -> void:

    if VideoPlayer.is_playing():
        status_text = "A film is already playing."
        status_label.text = status_text
        return

    if not VideoPlayer.is_vlc_available():
        status_text = "VLC Media Player is not installed."
        status_label.text = status_text
        return

    if MusicPlayer.is_playing():
        MusicPlayer.toggle_playback()

    VideoPlayer.play_film(path, start_time)


func on_playback_started(path: String) -> void:
    status_text = (
        "Now showing: "
        + path.get_file().get_basename()
    )

    status_label.text = status_text

    print("Film started: ", path)


func on_playback_finished(path: String) -> void:
    status_text = (
        "Playback ended: "
        + path.get_file().get_basename()
    )

    status_label.text = status_text

    print("Playback session ended: ", path)


func on_playback_failed(message: String) -> void:
    status_text = message

    status_label.text = status_text



func resume_recent_film() -> void:
    if VideoPlayer.is_playing():
        status_text = "A film is already playing."
        status_label.text = status_text
        return

    film_library.scan()

    var history = VideoPlayer.viewing_history

    var path = history.get_most_recent_unfinished(
        film_library.films
    )

    if path.is_empty():
        open_film_library()
        return

    var position = history.get_resume_position(path)

    var dialog = ConfirmationDialog.new()

    dialog.title = "Continue Watching"

    dialog.dialog_text = (
        "Resume "
        + path.get_file().get_basename()
        + "?"
    )

    dialog.ok_button_text = "Resume Film"
    dialog.cancel_button_text = "Cancel"

    dialog.add_button(
        "Browse Films",
        true,
        "browse"
    )

    add_child(dialog)

    dialog.confirmed.connect(
        func():
            dialog.queue_free()
            on_film_selected(path, position)
    )

    dialog.custom_action.connect(
        func(action):
            if action == "browse":
                dialog.queue_free()
                open_film_library()
    )

    dialog.canceled.connect(dialog.queue_free)

    dialog.popup_centered(Vector2i(420, 150))
