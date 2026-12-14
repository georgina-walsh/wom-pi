
class_name MusicLibraryBrowser
extends Window
## Graphical browser for the local music collection.

var library: MusicLibrary

var artist_selector: OptionButton
var album_selector: OptionButton
var track_list: ItemList
var status_label: Label

var displayed_tracks: Array[Dictionary] = []


func _init(music_library: MusicLibrary) -> void:
    library = music_library


func _ready() -> void:
    title = "WOM-Pi / Music Library"
    size = Vector2i(580, 400)

    unresizable = true
    exclusive = true
    transient = true

    close_requested.connect(queue_free)

    create_interface()
    populate_artists()
    populate_albums()
    populate_tracks()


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

    layout.add_child(create_filters())
    layout.add_child(create_track_list())

    status_label = create_label("Music library ready.")

    layout.add_child(status_label)
    layout.add_child(create_buttons())


func create_filters() -> HBoxContainer:
    var row = HBoxContainer.new()

    row.add_theme_constant_override(
        "separation", 12
    )

    var artist_column = VBoxContainer.new()

    artist_column.size_flags_horizontal = (
        Control.SIZE_EXPAND_FILL
    )

    artist_column.add_child(create_label("Artist"))

    artist_selector = OptionButton.new()

    artist_selector.add_theme_font_size_override(
        "font_size", 13
    )

    artist_selector.fit_to_longest_item = false
    artist_selector.text_overrun_behavior = (
        TextServer.OVERRUN_TRIM_ELLIPSIS
    )

    artist_selector.item_selected.connect(
        on_artist_selected
    )

    artist_column.add_child(artist_selector)

    row.add_child(artist_column)

    var album_column = VBoxContainer.new()

    album_column.size_flags_horizontal = (
        Control.SIZE_EXPAND_FILL
    )

    album_column.add_child(create_label("Album"))

    album_selector = OptionButton.new()

    album_selector.add_theme_font_size_override(
        "font_size", 13
    )

    album_selector.fit_to_longest_item = false
    album_selector.text_overrun_behavior = (
        TextServer.OVERRUN_TRIM_ELLIPSIS
    )

    album_selector.item_selected.connect(
        on_album_selected
    )

    album_column.add_child(album_selector)

    row.add_child(album_column)

    return row


func create_track_list() -> ItemList:
    track_list = ItemList.new()

    track_list.size_flags_vertical = (
        Control.SIZE_EXPAND_FILL
    )

    track_list.add_theme_font_size_override(
        "font_size", 13
    )

    track_list.add_theme_constant_override(
        "v_separation", 6
    )

    track_list.item_activated.connect(play_track)

    return track_list


func create_buttons() -> HBoxContainer:
    var row = HBoxContainer.new()

    row.add_theme_constant_override(
        "separation", 8
    )

    var play_button = create_button("Play Track")

    play_button.pressed.connect(
        play_selected_track
    )

    row.add_child(play_button)
    
    var album_button = create_button("Play All")

    album_button.pressed.connect(play_all_tracks)

    row.add_child(album_button)

    var refresh_button = create_button(
        "Refresh Library"
    )

    refresh_button.pressed.connect(refresh_library)

    row.add_child(refresh_button)

    var close_button = create_button("Close")

    close_button.pressed.connect(queue_free)

    row.add_child(close_button)

    return row


func create_label(content: String) -> Label:
    var label = Label.new()

    label.text = content

    label.add_theme_font_size_override(
        "font_size", 13
    )

    return label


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


func populate_artists() -> void:
    artist_selector.clear()

    artist_selector.add_item("All artists")

    for artist in library.get_artists():
        artist_selector.add_item(artist)

    artist_selector.select(0)


func populate_albums() -> void:
    album_selector.clear()

    album_selector.add_item("All albums")

    var artist = get_selected_artist()

    for album in library.get_albums(artist):
        album_selector.add_item(album)

    album_selector.select(0)


func populate_tracks() -> void:
    track_list.clear()

    displayed_tracks = library.get_tracks(
        get_selected_artist(),
        get_selected_album()
    )

    for track in displayed_tracks:
        var track_title = track["title"]

        if get_selected_artist().is_empty():
            track_title = (
                track["artist"] + " - " + track_title
            )

        track_list.add_item(track_title)

    status_label.text = (
        str(displayed_tracks.size()) + " tracks found."
    )

    if not displayed_tracks.is_empty():
        track_list.select(0)


func get_selected_artist() -> String:
    if artist_selector.selected <= 0:
        return ""

    return artist_selector.get_item_text(
        artist_selector.selected
    )


func get_selected_album() -> String:
    if album_selector.selected <= 0:
        return ""

    return album_selector.get_item_text(
        album_selector.selected
    )


func on_artist_selected(_index: int) -> void:
    populate_albums()
    populate_tracks()


func on_album_selected(_index: int) -> void:
    populate_tracks()


func play_selected_track() -> void:
    var selected = track_list.get_selected_items()

    if selected.is_empty():
        status_label.text = "Please select a track."
        return

    play_track(selected[0])


func play_track(index: int) -> void:
    if index < 0 or index >= displayed_tracks.size():
        return

    var paths: Array[String] = []

    for track in displayed_tracks:
        paths.append(track["path"])

    if MusicPlayer.play_queue(paths, index):
        status_label.text = (
            "Playing: " + displayed_tracks[index]["title"]
        )
    else:
        status_label.text = "Unable to play track."


func refresh_library() -> void:
    library.scan()

    populate_artists()
    populate_albums()
    populate_tracks()
    
    
func play_all_tracks() -> void:
    if displayed_tracks.is_empty():
        status_label.text = "No tracks available."
        return

    play_track(0)
