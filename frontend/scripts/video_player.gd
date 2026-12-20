
extends Node
## Cross-platform video playback using VLC.

signal playback_started(path: String)
signal playback_finished(path: String)
signal playback_failed(message: String)

const MAC_VLC = "/Applications/VLC.app/Contents/MacOS/VLC"
const LINUX_VLC = "/usr/bin/vlc"

var process_id: int = -1
var current_path: String = ""
var last_error: String = ""

var monitor_timer: Timer


func _ready() -> void:
    monitor_timer = Timer.new()

    monitor_timer.wait_time = 0.5
    monitor_timer.one_shot = false

    monitor_timer.timeout.connect(
        check_playback_process
    )

    add_child(monitor_timer)


func get_vlc_path() -> String:
    match OS.get_name():
        "macOS":
            return MAC_VLC

        "Linux":
            return LINUX_VLC

        _:
            return ""


func is_vlc_available() -> bool:
    var executable = get_vlc_path()

    if executable.is_empty():
        return false

    return FileAccess.file_exists(executable)


func is_playing() -> bool:
    if process_id <= 0:
        return false

    return OS.is_process_running(process_id)


func play_film(
    path: String,
    start_time: float = 0.0
) -> bool:

    if is_playing():
        return fail("A film is already playing.")

    if not FileAccess.file_exists(path):
        return fail("Film file not found.")

    if not is_vlc_available():
        return fail("VLC Media Player is not installed.")

    var arguments = PackedStringArray([
        "--fullscreen",
        "--play-and-exit",
        "--no-video-title-show"
    ])

    # Linux-specific VLC arguments.
    if OS.get_name() == "Linux":
        arguments.append("--no-one-instance")

    if start_time > 0.0:
        arguments.append(
            "--start-time=" + str(start_time)
        )

    arguments.append(path)

    process_id = OS.create_process(
        get_vlc_path(),
        arguments
    )

    if process_id <= 0:
        process_id = -1

        return fail("Unable to launch VLC.")

    current_path = path
    last_error = ""

    monitor_timer.start()

    playback_started.emit(current_path)

    return true


func check_playback_process() -> void:
    if process_id <= 0:
        monitor_timer.stop()
        return

    if not OS.is_process_running(process_id):
        finish_playback()


func finish_playback() -> void:
    var finished_path = current_path

    process_id = -1
    current_path = ""

    monitor_timer.stop()

    playback_finished.emit(finished_path)


func stop_playback() -> void:
    if is_playing():
        var result = OS.kill(process_id)

        if result != OK:
            fail("Unable to stop VLC.")
            return

    if process_id > 0:
        finish_playback()


func fail(message: String) -> bool:
    last_error = message

    push_warning(message)

    playback_failed.emit(message)

    return false


func _exit_tree() -> void:
    if is_playing():
        OS.kill(process_id)
