
extends Node
## Shared WOM-Pi music playback service.

signal track_changed(track_name: String)
signal playback_changed(is_playing: bool)

var player: AudioStreamPlayer
var current_track: String = ""
var current_path: String = ""


func _ready() -> void:
    player = AudioStreamPlayer.new()
    add_child(player)

    player.finished.connect(_on_track_finished)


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

    if not player.playing:
        player.stream_paused = false
        player.play()
    else:
        player.stream_paused = not player.stream_paused

    playback_changed.emit(is_playing())


func stop() -> void:
    player.stop()
    player.stream_paused = false
    playback_changed.emit(false)


func is_playing() -> bool:
    return player.playing and not player.stream_paused


func set_volume(value: float) -> void:
    player.volume_db = linear_to_db(
        clampf(value, 0.0001, 1.0)
    )


func _on_track_finished() -> void:
    playback_changed.emit(false)
