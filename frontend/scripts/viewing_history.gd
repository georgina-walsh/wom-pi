
class_name ViewingHistory
extends RefCounted
## Persistent viewing progress for the personal cinema.

const SAVE_PATH = "user://viewing_history.json"

var history: Dictionary = {}


func _init() -> void:
    load_history()


func get_film_key(path: String) -> String:
    var root = WomPaths.films_directory().simplify_path() + "/"
    var normalised = path.simplify_path()

    if not normalised.begins_with(root):
        return ""

    return normalised.trim_prefix(root)


func update_progress(
    path: String,
    position: float,
    duration: float
) -> void:

    var key = get_film_key(path)

    if key.is_empty() or duration <= 0.0:
        return

    position = clampf(position, 0.0, duration)

    var completed = (
        position / duration >= 0.95
    )

    history[key] = {
        "position": position,
        "duration": duration,
        "completed": completed,
        "last_watched": Time.get_unix_time_from_system()
    }

    save_history()


func get_entry(path: String) -> Dictionary:
    var key = get_film_key(path)

    return history.get(key, {})


func get_resume_position(path: String) -> float:
    var entry = get_entry(path)

    if entry.is_empty():
        return 0.0

    if entry.get("completed", false):
        return 0.0

    var position = float(
        entry.get("position", 0.0)
    )

    if position < 10.0:
        return 0.0

    return position


func get_progress_percentage(path: String) -> float:
    var entry = get_entry(path)

    var duration = float(
        entry.get("duration", 0.0)
    )

    if duration <= 0.0:
        return 0.0

    return clampf(
        float(entry.get("position", 0.0))
        / duration * 100.0,
        0.0,
        100.0
    )


func is_completed(path: String) -> bool:
    return get_entry(path).get("completed", false)


func clear_progress(path: String) -> void:
    var key = get_film_key(path)

    if history.has(key):
        history.erase(key)
        save_history()


func save_history() -> bool:
    var file = FileAccess.open(
        SAVE_PATH,
        FileAccess.WRITE
    )

    if file == null:
        push_warning("Unable to save viewing history.")
        return false

    file.store_string(
        JSON.stringify(history, "\t")
    )

    file.close()

    return true


func load_history() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return

    var file = FileAccess.open(
        SAVE_PATH,
        FileAccess.READ
    )

    if file == null:
        return

    var parsed = JSON.parse_string(
        file.get_as_text()
    )

    file.close()

    if parsed is Dictionary:
        history = parsed
    else:
        push_warning("Invalid viewing history file.")



func has_history(path: String) -> bool:
    return not get_entry(path).is_empty()


func get_last_watched(path: String) -> float:
    var entry = get_entry(path)

    return float(
        entry.get("last_watched", 0.0)
    )


func get_most_recent_unfinished(
    films: Array[Dictionary]
) -> String:

    var latest_path: String = ""
    var latest_timestamp: float = 0.0

    for film in films:
        var path: String = film["path"]

        if not FileAccess.file_exists(path):
            continue

        if get_resume_position(path) <= 0.0:
            continue

        var timestamp = get_last_watched(path)

        if timestamp > latest_timestamp:
            latest_timestamp = timestamp
            latest_path = path

    return latest_path
