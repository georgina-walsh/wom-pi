
class_name MusicLibrary
extends RefCounted
## Discovers and organises local music files.

const SUPPORTED_FORMATS = [
    "mp3",
    "ogg",
    "wav"
]

var music_directory: String
var tracks: Array[Dictionary] = []


func _init(directory: String) -> void:
    music_directory = directory


func scan() -> Array[Dictionary]:
    tracks.clear()

    scan_directory(music_directory)

    tracks.sort_custom(
        func(a: Dictionary, b: Dictionary) -> bool:
            return a["path"].naturalnocasecmp_to(
                b["path"]
            ) < 0
    )

    return tracks


func scan_directory(directory: String) -> void:
    var dir = DirAccess.open(directory)

    if dir == null:
        push_warning(
            "Unable to open directory: " + directory
        )
        return

    for folder in dir.get_directories():
        if folder.begins_with("."):
            continue

        var folder_path = directory.path_join(folder)

        if dir.is_link(folder):
            continue

        scan_directory(folder_path)

    for filename in dir.get_files():
        if filename.begins_with("."):
            continue

        var extension = filename.get_extension().to_lower()

        if extension not in SUPPORTED_FORMATS:
            continue

        var path = directory.path_join(filename)

        tracks.append(create_track(path))


func create_track(path: String) -> Dictionary:
    var relative_path = path.trim_prefix(
        music_directory + "/"
    )

    var parts = relative_path.split("/")

    var artist = "Unknown artist"
    var album = "Unknown album"

    if parts.size() >= 3:
        artist = parts[0]
        album = parts[1]

    elif parts.size() == 2:
        album = parts[0]

    return {
        "title": path.get_file().get_basename(),
        "artist": artist,
        "album": album,
        "path": path,
        "format": path.get_extension().to_upper()
    }


func get_artists() -> Array[String]:
    var artists: Array[String] = []

    for track in tracks:
        if track["artist"] not in artists:
            artists.append(track["artist"])

    artists.sort()

    return artists


func get_albums(artist: String = "") -> Array[String]:
    var albums: Array[String] = []

    for track in tracks:
        if not artist.is_empty():
            if track["artist"] != artist:
                continue

        if track["album"] not in albums:
            albums.append(track["album"])

    albums.sort()

    return albums


func get_tracks(
    artist: String = "",
    album: String = ""
) -> Array[Dictionary]:

    var results: Array[Dictionary] = []

    for track in tracks:
        if not artist.is_empty():
            if track["artist"] != artist:
                continue

        if not album.is_empty():
            if track["album"] != album:
                continue

        results.append(track)

    return results
