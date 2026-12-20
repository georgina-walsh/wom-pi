
class_name GameLibrary
extends RefCounted
## Discovers and categorises retro games.

const PLATFORMS = {
	"amiga": {
		"name": "Commodore Amiga",
		"category": "Amiga",
		"formats": ["adf", "hdf", "lha", "m3u"],
		"core": "puae"
	},
	"arcade": {
		"name": "Arcade",
		"category": "Arcade",
		"formats": ["zip", "7z"],
		"core": "fbneo"
	},
	"nes": {
		"name": "Nintendo NES",
		"category": "Console",
		"formats": ["nes"],
		"core": "nestopia"
	},
	"snes": {
		"name": "Super Nintendo",
		"category": "Console",
		"formats": ["sfc", "smc"],
		"core": "snes9x"
	},
	"megadrive": {
		"name": "Sega Mega Drive",
		"category": "Console",
		"formats": ["md", "gen", "bin"],
		"core": "genesis_plus_gx"
	},
	"mastersystem": {
		"name": "Sega Master System",
		"category": "Console",
		"formats": ["sms"],
		"core": "genesis_plus_gx"
	},
	"gameboy": {
		"name": "Game Boy",
		"category": "Console",
		"formats": ["gb"],
		"core": "gambatte"
	},
	"gameboy_color": {
		"name": "Game Boy Color",
		"category": "Console",
		"formats": ["gbc"],
		"core": "gambatte"
	},
	"gameboy_advance": {
		"name": "Game Boy Advance",
		"category": "Console",
		"formats": ["gba"],
		"core": "mgba"
	},
	"atari2600": {
		"name": "Atari 2600",
		"category": "Console",
		"formats": ["a26", "bin"],
		"core": "stella"
	}
}

var games_directory: String

var games: Array[Dictionary] = []


func _init(directory: String) -> void:
	games_directory = directory


func scan() -> void:
	games.clear()

	for platform_id in PLATFORMS:
		var platform_directory = (
			games_directory.path_join(platform_id)
		)

		scan_directory(
			platform_directory,
			platform_id
		)

	games.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return a["title"].naturalnocasecmp_to(
				b["title"]
			) < 0
	)


func scan_directory(
	directory: String,
	platform_id: String
) -> void:

	var access = DirAccess.open(directory)

	if access == null:
		return

	access.list_dir_begin()

	var filename = access.get_next()

	while not filename.is_empty():

		if not filename.begins_with("."):
			var path = directory.path_join(filename)

			if access.current_is_dir():
				if not access.is_link(filename):
					scan_directory(
						path,
						platform_id
					)

			else:
				var extension = (
					filename.get_extension().to_lower()
				)

				var formats = (
					PLATFORMS[platform_id]["formats"]
				)

				if extension in formats:
					games.append(
						create_game(path, platform_id)
					)

		filename = access.get_next()

	access.list_dir_end()


func create_game(
	path: String,
	platform_id: String
) -> Dictionary:

	var platform = PLATFORMS[platform_id]

	var title = (
		path.get_file()
		.get_basename()
		.replace("_", " ")
	)

	var relative_path = path.trim_prefix(
		games_directory + "/"
	)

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
		"path": path,
		"relative_path": relative_path,
		"platform_id": platform_id,
		"platform": platform["name"],
		"category": platform["category"],
		"core": platform["core"],
		"format": path.get_extension().to_upper(),
		"size": file_size
	}


func get_games(
	category: String = "",
	platform_id: String = "",
	search_query: String = ""
) -> Array[Dictionary]:

	var results: Array[Dictionary] = []

	var query = search_query.strip_edges().to_lower()

	for game in games:

		if not category.is_empty():
			if game["category"] != category:
				continue

		if not platform_id.is_empty():
			if game["platform_id"] != platform_id:
				continue

		if not query.is_empty():
			if not game["title"].to_lower().contains(query):
				continue

		results.append(game)

	return results


func get_platform_ids(
	category: String = ""
) -> Array[String]:

	var results: Array[String] = []

	for platform_id in PLATFORMS:

		if category.is_empty():
			results.append(platform_id)

		elif PLATFORMS[platform_id]["category"] == category:
			results.append(platform_id)

	return results


func get_platform_name(platform_id: String) -> String:
	if not PLATFORMS.has(platform_id):
		return "Unknown platform"

	return PLATFORMS[platform_id]["name"]
