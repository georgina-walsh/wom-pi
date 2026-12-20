
extends Node
## Cross-platform VLC playback and progress tracking.

signal playback_started(path: String)
signal playback_finished(path: String)
signal playback_failed(message: String)

const MAC_VLC = "/Applications/VLC.app/Contents/MacOS/VLC"
const LINUX_VLC = "/usr/bin/vlc"

const HTTP_HOST = "127.0.0.1"
const HTTP_PORT = 42127

var http_password: String = ""

var process_id: int = -1
var current_path: String = ""
var last_error: String = ""

var monitor_timer: Timer
var progress_timer: Timer
var http_request: HTTPRequest

var viewing_history: ViewingHistory

var playback_position: float = 0.0
var playback_duration: float = 0.0

var request_pending: bool = false
var session_id: int = 0
var request_session_id: int = -1


func _ready() -> void:
    viewing_history = ViewingHistory.new()

    create_timers()
    create_http_client()


func create_timers() -> void:
    monitor_timer = Timer.new()

    monitor_timer.wait_time = 0.5
    monitor_timer.one_shot = false

    monitor_timer.timeout.connect(
        check_playback_process
    )

    add_child(monitor_timer)

    progress_timer = Timer.new()

    progress_timer.wait_time = 5.0
    progress_timer.one_shot = false

    progress_timer.timeout.connect(
        request_playback_status
    )

    add_child(progress_timer)


func create_http_client() -> void:
    http_request = HTTPRequest.new()

    http_request.timeout = 2.0

    add_child(http_request)

    http_request.request_completed.connect(
        on_status_received
    )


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

    if process_id > 0:
        if is_playing():
            return fail("A film is already playing.")

        finish_playback()

    if not FileAccess.file_exists(path):
        return fail("Film file not found.")

    if not is_vlc_available():
        return fail("VLC Media Player is not installed.")

    http_password = Crypto.new().generate_random_bytes(
        24
    ).hex_encode()

    var arguments = PackedStringArray([
        "--fullscreen",
        "--play-and-exit",
        "--no-video-title-show",
        "--extraintf=http",
        "--http-host=" + HTTP_HOST,
        "--http-port=" + str(HTTP_PORT),
        "--http-password=" + http_password
    ])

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

    session_id += 1

    current_path = path
    last_error = ""

    playback_position = 0.0
    playback_duration = 0.0

    monitor_timer.start()
    progress_timer.start()

    playback_started.emit(current_path)

    return true


func request_playback_status() -> void:
    if not is_playing():
        return

    if request_pending:
        return

    var url = (
        "http://" + HTTP_HOST
        + ":" + str(HTTP_PORT)
        + "/requests/status.json"
    )

    var credentials = Marshalls.utf8_to_base64(
        ":" + http_password
    )

    var headers = PackedStringArray([
        "Authorization: Basic " + credentials
    ])

    var result = http_request.request(
        url,
        headers
    )

    if result == OK:
        request_pending = true
        request_session_id = session_id


func on_status_received(
    result: int,
    response_code: int,
    _headers: PackedStringArray,
    body: PackedByteArray
) -> void:

    request_pending = false

    if request_session_id != session_id:
        return

    if current_path.is_empty():
        return

    if result != HTTPRequest.RESULT_SUCCESS:
        return

    if response_code != 200:
        return

    var parsed = JSON.parse_string(
        body.get_string_from_utf8()
    )

    if not parsed is Dictionary:
        return

    var state = str(parsed.get("state", ""))

    if state not in ["playing", "paused"]:
        return

    var duration = float(
        parsed.get("length", 0.0)
    )

    var position = float(
        parsed.get("time", 0.0)
    )

    if duration <= 0.0:
        return

    playback_position = position
    playback_duration = duration

    save_current_progress()


func save_current_progress() -> void:
    if current_path.is_empty():
        return

    if playback_duration <= 0.0:
        return

    viewing_history.update_progress(
        current_path,
        playback_position,
        playback_duration
    )


func check_playback_process() -> void:
    if process_id <= 0:
        monitor_timer.stop()
        return

    if not OS.is_process_running(process_id):
        finish_playback()


func finish_playback() -> void:
    var finished_path = current_path

    save_current_progress()

    monitor_timer.stop()
    progress_timer.stop()

    http_request.cancel_request()
    request_pending = false

    session_id += 1

    process_id = -1
    current_path = ""

    playback_position = 0.0
    playback_duration = 0.0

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
    save_current_progress()

    if is_playing():
        OS.kill(process_id)
