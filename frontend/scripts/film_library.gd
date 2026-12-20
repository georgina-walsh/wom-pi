
class_name FilmLibrary
extends RefCounted
## Discovers and catalogues local video files.

const SUPPORTED_FORMATS = [
    "mp4",
    "mkv",
    "avi",
    "mov",
    "webm",
    "mpg",
    "mpeg",
    "wmv",
    "m4v"
]

var films_directory: String
var films: Array[Dictionary] = []


func _init(directory: String) -> void:
    films_directory = directory


func scan() -> Array[Dictionary]:
    films.clear()

    scan_directory(films_directory)

    films.sort_custom(
        func(a: Dictionary, b: Dictionary) -> bool:
            return str(a["title"]).naturalnocasecmp_to(
                str(b["title"])
            ) < 0
    )

    return films


func scan_directory(directory: String) -> void:
    var folder = DirAccess.open(directory)

    if folder == null:
        return

    folder.list_dir_begin()

    var filename = folder.get_next()

    while not filename.is_empty():
        var path = directory.path_join(filename)

        if not filename.begins_with("."):
            if folder.current_is_dir():
                if not folder.is_link(filename):
                    scan_directory(path)

            elif filename.get_extension().to_lower() \
                    in SUPPORTED_FORMATS:

                films.append(create_film(path))

        filename = folder.get_next()

    folder.list_dir_end()


func create_film(path: String) -> Dictionary:
    var filename = path.get_file()
    var title = filename.get_basename()

    title = title.replace("_", " ")

    var relative_path = path.trim_prefix(
        films_directory + "/"
    )

    var category = relative_path.get_base_dir()

    if category.is_empty():
        category = "Uncategorised"

    var file_size: int = 0

    var file = FileAccess.open(
        path,
        FileAccess.READ
    )

    if file != null:
        file_size = file.get_length()
        file.close()

    return {
        "title": title,
        "filename": filename,
        "path": path,
        "relative_path": relative_path,
        "category": category,
        "format": filename.get_extension().to_upper(),
        "size": file_size
    }


func get_films(
    search_query: String = "",
    category: String = ""
) -> Array[Dictionary]:

    var results: Array[Dictionary] = []

    var query = search_query.strip_edges().to_lower()

    for film in films:
        if not category.is_empty():
            if film["category"] != category:
                continue

        if not query.is_empty():
            if not str(film["title"]).to_lower().contains(query):
                continue

        results.append(film)

    return results


func get_categories() -> Array[String]:
    var categories: Array[String] = []

    for film in films:
        var category: String = film["category"]

        if category not in categories:
            categories.append(category)

    categories.sort()

    return categories
