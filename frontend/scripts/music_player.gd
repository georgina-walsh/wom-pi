
extends Node
## Shared WOM-Pi music playback service.

signal track_changed(track_name: String)
signal playback_changed(is_playing: bool)
signal queue_changed
signal playback_mode_changed

var player: AudioStreamPlayer
var current_track: String = ""
var current_path: String = ""
var volume: float = 0.7
var track_queue: Array[String] = []
var queue_index: int = -1
var shuffle_enabled: bool = false
var repeat_mode: int = 0

var original_queue: Array[String] = []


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
    if repeat_mode == 2:
        player.play()
        playback_changed.emit(true)
        return

    if has_next():
        play_next()

    elif repeat_mode == 1 and not track_queue.is_empty():
        queue_index = 0

        queue_changed.emit()

        if not play_file(track_queue[queue_index]):
            playback_changed.emit(false)

    else:
        playback_changed.emit(false)


func play_queue(
    paths: Array[String],
    start_index: int = 0
) -> bool:

    if paths.is_empty():
        return false

    if start_index < 0 or start_index >= paths.size():
        return false

    original_queue = paths.duplicate()
    track_queue = paths.duplicate()

    queue_index = start_index

    if shuffle_enabled:
        shuffle_queue()

    queue_changed.emit()

    return play_file(track_queue[queue_index])


func play_next() -> void:
    if has_next():
        queue_index += 1

    elif repeat_mode == 1 and not track_queue.is_empty():
        queue_index = 0

    else:
        return

    queue_changed.emit()

    if not play_file(track_queue[queue_index]):
        playback_changed.emit(is_playing())


func play_previous() -> void:
    if get_playback_position() > 3.0:
        seek(0.0)
        return

    if not has_previous():
        seek(0.0)
        return

    queue_index -= 1

    queue_changed.emit()

    play_file(track_queue[queue_index])


func has_next() -> bool:
    return (
        queue_index >= 0
        and queue_index < track_queue.size() - 1
    )


func has_previous() -> bool:
    return queue_index > 0


func get_queue_position() -> int:
    if track_queue.is_empty():
        return 0

    return queue_index + 1


func get_queue_size() -> int:
    return track_queue.size()


func play_single(path: String) -> bool:
    var paths: Array[String] = [path]

    return play_queue(paths)


func toggle_shuffle() -> void:
    shuffle_enabled = not shuffle_enabled

    if not track_queue.is_empty():
        if shuffle_enabled:
            shuffle_queue()
        else:
            restore_queue()

        queue_changed.emit()

    playback_mode_changed.emit()


func shuffle_queue() -> void:
    if track_queue.is_empty():
        return

    var selected_path = track_queue[queue_index]

    track_queue.remove_at(queue_index)
    track_queue.shuffle()

    track_queue.push_front(selected_path)

    queue_index = 0


func restore_queue() -> void:
    var selected_path = track_queue[queue_index]

    track_queue = original_queue.duplicate()

    queue_index = track_queue.find(selected_path)


func cycle_repeat_mode() -> void:
    repeat_mode = (repeat_mode + 1) % 3

    playback_mode_changed.emit()