
extends Node
## Shared WOM-Pi music playback service.

signal track_changed(track_name: String)
signal playback_changed(is_playing: bool)

var player: AudioStreamPlayer
var current_track: String = ""
var current_path: String = ""
var volume: float = 0.7


func _ready() -> void:
    player = AudioStreamPlayer.new()
    add_child(player)

    player.finished.connect(_on_track_finished)

    set_volume(volume)


func play_file(path: String) -> bool:
    var stream: AudioStream

    match path.get_extension().to_lower():
        "mp3":
            stream = AudioStreamMP3.load_from_file(path)

        "ogg":
            stream = AudioStreamOggVorbis.load_from_file(path)

        "wav":
            stream = AudioStreamWAV.load_from_file(path)

        _:
            push_error("Unsupported audio format.")
            return false

    if stream == null:
        push_error("Unable to load audio file: " + path)
        return false

    player.stop()
    player.stream = stream
    player.stream_paused = false

    current_path = path
    current_track = path.get_file().get_basename()

    player.play()

    track_changed.emit(current_track)
    playback_changed.emit(true)

    return true


func toggle_playback() -> void:
    if player.stream == null:
        return

    if player.stream_paused:
        player.stream_paused = false

    elif player.playing:
        player.stream_paused = true

    else:
        player.play()

    playback_changed.emit(is_playing())


func stop() -> void:
    player.stop()
    player.stream_paused = false

    playback_changed.emit(false)


func is_playing() -> bool:
    return player.playing and not player.stream_paused


func set_volume(value: float) -> void:
    volume = clampf(value, 0.0, 1.0)

    if volume == 0.0:
        player.volume_db = -80.0
    else:
        player.volume_db = linear_to_db(volume)


func get_playback_position() -> float:
    return player.get_playback_position()


func get_track_duration() -> float:
    if player.stream == null:
        return 0.0

    return player.stream.get_length()


func seek(seconds: float) -> void:
    if player.playing:
        player.seek(
            clampf(seconds, 0.0, get_track_duration())
        )


func _on_track_finished() -> void:
    playback_changed.emit(false)
