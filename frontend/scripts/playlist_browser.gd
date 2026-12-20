
class_name PlaylistBrowser
extends Window
## Graphical manager for WOM-Pi playlists.

var manager: PlaylistManager
var library: MusicLibrary

var playlist_list: ItemList
var track_list: ItemList
var status_label: Label

var selected_playlist: String = ""


func _init(
    playlist_manager: PlaylistManager,
    music_library: MusicLibrary
) -> void:

    manager = playlist_manager
    library = music_library


func _ready() -> void:
    title = "WOM-Pi / Cassette Collection"
    size = Vector2i(600, 420)

    unresizable = true
    exclusive = true
    transient = true

    close_requested.connect(queue_free)

    create_interface()
    refresh_playlists()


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

    var columns = HBoxContainer.new()

    columns.size_flags_vertical = (
        Control.SIZE_EXPAND_FILL
    )

    columns.add_theme_constant_override(
        "separation", 12
    )

    layout.add_child(columns)

    columns.add_child(create_playlist_column())
    columns.add_child(create_track_column())

    status_label = create_label("Cassette collection ready.")

    layout.add_child(status_label)

    var footer = HBoxContainer.new()

    footer.add_child(
        create_button("Play Playlist", play_playlist)
    )

    footer.add_child(
        create_button("Close", queue_free)
    )

    layout.add_child(footer)


func create_playlist_column() -> VBoxContainer:
    var column = VBoxContainer.new()

    column.custom_minimum_size.x = 180

    column.add_child(create_label("PLAYLISTS"))

    playlist_list = create_list()

    playlist_list.item_selected.connect(
        on_playlist_selected
    )

    column.add_child(playlist_list)

    column.add_child(
        create_button("New Playlist", new_playlist)
    )

    column.add_child(
        create_button("Rename", rename_playlist)
    )

    column.add_child(
        create_button("Delete", delete_playlist)
    )

    return column


func create_track_column() -> VBoxContainer:
    var column = VBoxContainer.new()

    column.size_flags_horizontal = (
        Control.SIZE_EXPAND_FILL
    )

    column.add_child(create_label("TRACKS"))

    track_list = create_list()

    track_list.item_activated.connect(
        play_selected_track
    )

    column.add_child(track_list)

    var row = HBoxContainer.new()

    row.add_child(
        create_button("Add", add_track)
    )

    row.add_child(
        create_button("Remove", remove_track)
    )

    row.add_child(
        create_button("Up", move_track.bind(-1))
    )

    row.add_child(
        create_button("Down", move_track.bind(1))
    )

    column.add_child(row)

    return column


func create_list() -> ItemList:
    var items = ItemList.new()

    items.size_flags_vertical = (
        Control.SIZE_EXPAND_FILL
    )

    items.add_theme_font_size_override(
        "font_size", 13
    )

    items.add_theme_constant_override(
        "v_separation", 6
    )

    return items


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

    button.add_theme_font_size_override(
        "font_size", 13
    )

    button.size_flags_horizontal = (
        Control.SIZE_EXPAND_FILL
    )

    button.pressed.connect(action)

    return button


func refresh_playlists() -> void:
    playlist_list.clear()

    var names = manager.get_playlist_names()

    for playlist_name in names:
        playlist_list.add_item(playlist_name)

    if names.is_empty():
        selected_playlist = ""
        refresh_tracks()
        return

    var index = names.find(selected_playlist)

    if index == -1:
        index = 0

    playlist_list.select(index)

    on_playlist_selected(index)


func on_playlist_selected(index: int) -> void:
    selected_playlist = playlist_list.get_item_text(
        index
    )

    refresh_tracks()


func refresh_tracks() -> void:
    track_list.clear()

    var tracks = manager.get_tracks(
        selected_playlist
    )

    for index in range(tracks.size()):
        var track_name = tracks[index].get_file().get_basename()

        track_list.add_item(
            "%02d. %s" % [index + 1, track_name]
        )

    status_label.text = (
        str(tracks.size()) + " tracks."
    )


func new_playlist() -> void:
    open_name_dialog(
        "Create Playlist",
        "",
        create_named_playlist
    )


func create_named_playlist(playlist_name: String) -> void:
    if manager.create_playlist(playlist_name):
        selected_playlist = playlist_name.strip_edges()

        refresh_playlists()
    else:
        status_label.text = "Unable to create playlist."


func rename_playlist() -> void:
    if selected_playlist.is_empty():
        return

    open_name_dialog(
        "Rename Playlist",
        selected_playlist,
        rename_selected_playlist
    )


func rename_selected_playlist(new_name: String) -> void:
    if manager.rename_playlist(
        selected_playlist, new_name
    ):
        selected_playlist = new_name.strip_edges()

        refresh_playlists()
    else:
        status_label.text = "Unable to rename playlist."


func open_name_dialog(
    dialog_title: String,
    initial_value: String,
    action: Callable
) -> void:

    var dialog = ConfirmationDialog.new()

    dialog.title = dialog_title
    dialog.dialog_text = "Enter playlist name:"

    var field = LineEdit.new()

    field.text = initial_value
    field.custom_minimum_size.x = 260

    dialog.add_child(field)

    add_child(dialog)

    dialog.confirmed.connect(
        func():
            action.call(field.text)
            dialog.queue_free()
    )

    dialog.canceled.connect(dialog.queue_free)
    dialog.close_requested.connect(dialog.queue_free)

    dialog.popup_centered()

    field.grab_focus()
    field.select_all()


func delete_playlist() -> void:
    if selected_playlist.is_empty():
        return

    var dialog = ConfirmationDialog.new()

    dialog.title = "Delete Playlist"

    dialog.dialog_text = (
        "Delete '" + selected_playlist + "'?"
    )

    add_child(dialog)

    dialog.confirmed.connect(
        func():
            if manager.delete_playlist(selected_playlist):
                selected_playlist = ""
                refresh_playlists()
            else:
                status_label.text = "Unable to delete playlist."

            dialog.queue_free()
    )

    dialog.canceled.connect(dialog.queue_free)
    dialog.close_requested.connect(dialog.queue_free)

    dialog.popup_centered()


func add_track() -> void:
    if selected_playlist.is_empty():
        status_label.text = "Create a playlist first."
        return

    var dialog = ConfirmationDialog.new()

    dialog.title = "Add Music"
    dialog.dialog_text = "Select tracks to add."

    var available_tracks = library.scan()

    var items = create_list()

    items.custom_minimum_size = Vector2(460, 240)

    items.select_mode = ItemList.SELECT_MULTI

    for track in available_tracks:
        items.add_item(
            track["artist"] + " - " + track["title"]
        )

    dialog.add_child(items)

    add_child(dialog)

    dialog.confirmed.connect(
        func():
            var added = 0

            for index in items.get_selected_items():
                var path = available_tracks[index]["path"]

                if manager.add_track(selected_playlist, path):
                    added += 1

            refresh_tracks()

            status_label.text = (
                str(added) + " tracks added."
            )

            dialog.queue_free()
    )

    dialog.canceled.connect(dialog.queue_free)
    dialog.close_requested.connect(dialog.queue_free)

    dialog.popup_centered()


func remove_track() -> void:
    var selected = track_list.get_selected_items()

    if selected.is_empty():
        return

    if manager.remove_track(
        selected_playlist, selected[0]
    ):
        refresh_tracks()
    else:
        status_label.text = "Unable to remove track."


func move_track(direction: int) -> void:
    var selected = track_list.get_selected_items()

    if selected.is_empty():
        return

    var old_index = selected[0]
    var new_index = old_index + direction

    if manager.move_track(
        selected_playlist,
        old_index,
        new_index
    ):
        refresh_tracks()

        track_list.select(new_index)


func play_playlist() -> void:
    if manager.play_playlist(selected_playlist):
        status_label.text = (
            "Playing: " + selected_playlist
        )
    else:
        status_label.text = "No playable tracks."


func play_selected_track(index: int) -> void:
    if manager.play_playlist(
        selected_playlist, index
    ):
        status_label.text = (
            "Playing: " + selected_playlist
        )
    else:
        status_label.text = "Unable to play track."
