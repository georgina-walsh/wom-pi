
class_name WomPaths
extends RefCounted
## Centralised paths for WOM-Pi applications.


static func project_directory() -> String:
    return ProjectSettings.globalize_path(
        "res://"
    ).path_join("..").simplify_path()


static func media_directory() -> String:
    return project_directory().path_join("media")


static func music_directory() -> String:
    return media_directory().path_join("music")


static func relative_music_path(path: String) -> String:
    var root = music_directory().simplify_path() + "/"
    var normalised = path.simplify_path()

    if not normalised.begins_with(root):
        return ""

    return normalised.trim_prefix(root)


static func resolve_music_path(path: String) -> String:
    if path.is_empty() or path.is_absolute_path():
        return ""

    var root = music_directory().simplify_path() + "/"

    var resolved = root.path_join(path).simplify_path()

    if not resolved.begins_with(root):
        return ""

    return resolved


static func films_directory() -> String:
    return media_directory().path_join("films")


static func games_directory() -> String:
    return media_directory().path_join("games")


static func bios_directory() -> String:
    return media_directory().path_join("bios")
