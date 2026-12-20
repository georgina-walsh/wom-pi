
class_name PlaylistManager
extends RefCounted
## Creates, manages and stores music playlists.

const SAVE_PATH = "user://playlists.json"

var playlists: Dictionary = {}


func _init() -> void:
    load_playlists()


func create_playlist(playlist_name: String) -> bool:
    playlist_name = playlist_name.strip_edges()

    if playlist_name.is_empty():
        return false

    if playlists.has(playlist_name):
        return false

    playlists[playlist_name] = []

    return save_playlists()


func delete_playlist(playlist_name: String) -> bool:
    if not playlists.has(playlist_name):
        return false

    playlists.erase(playlist_name)

    return save_playlists()


func rename_playlist(
    old_name: String,
    new_name: String
) -> bool:

    new_name = new_name.strip_edges()

    if not playlists.has(old_name):
        return false

    if new_name.is_empty():
        return false

    if playlists.has(new_name):
        return false

    playlists[new_name] = playlists[old_name]
    playlists.erase(old_name)

    return save_playlists()


func add_track(
    playlist_name: String,
    path: String
) -> bool:

    if not playlists.has(playlist_name):
        return false

    if not FileAccess.file_exists(path):
        return false

    if path in playlists[playlist_name]:
        return false

    playlists[playlist_name].append(path)

    return save_playlists()


func remove_track(
    playlist_name: String,
    index: int
) -> bool:

    if not playlists.has(playlist_name):
        return false

    var tracks: Array = playlists[playlist_name]

    if index < 0 or index >= tracks.size():
        return false

    tracks.remove_at(index)

    return save_playlists()


func move_track(
    playlist_name: String,
    old_index: int,
    new_index: int
) -> bool:

    if not playlists.has(playlist_name):
        return false

    var tracks: Array = playlists[playlist_name]

    if old_index < 0 or old_index >= tracks.size():
        return false

    if new_index < 0 or new_index >= tracks.size():
        return false

    var track = tracks.pop_at(old_index)

    tracks.insert(new_index, track)

    return save_playlists()


func get_playlist_names() -> Array[String]:
    var names: Array[String] = []

    for playlist_name in playlists.keys():
        names.append(str(playlist_name))

    names.sort()

    return names


func get_tracks(
    playlist_name: String
) -> Array[String]:

    var tracks: Array[String] = []

    if not playlists.has(playlist_name):
        return tracks

    for path in playlists[playlist_name]:
        tracks.append(str(path))

    return tracks


func play_playlist(
    playlist_name: String,
    start_index: int = 0
) -> bool:

    var tracks = get_tracks(playlist_name)

    if tracks.is_empty():
        return false

    return MusicPlayer.play_queue(
        tracks, start_index
    )


func save_playlists() -> bool:
    var file = FileAccess.open(
        SAVE_PATH,
        FileAccess.WRITE
    )

    if file == null:
        push_error("Unable to save playlists.")
        return false

    file.store_string(
        JSON.stringify(playlists, "\t")
    )

    file.close()

    return true


func load_playlists() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return

    var file = FileAccess.open(
        SAVE_PATH,
        FileAccess.READ
    )

    if file == null:
        return

    var content = file.get_as_text()

    file.close()

    var parsed = JSON.parse_string(content)

    if not parsed is Dictionary:
        push_warning("Invalid playlist file.")
        return

    playlists.clear()

    for playlist_name in parsed:
        if parsed[playlist_name] is Array:
            playlists[str(playlist_name)] = (
                parsed[playlist_name]
            )
