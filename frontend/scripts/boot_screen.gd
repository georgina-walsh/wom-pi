
extends Control
## Retro WOM-Pi startup screen.

const BACKGROUND = Color("#101018")
const BORDER = Color("#405E96")
const TEXT = Color("#BEBEC5")
const MUTED = Color("#9696A0")
const TITLE = Color("#99BDE3")
const SUCCESS = Color("#A0B66C")
const LOADING = Color("#638BC2")

const BOOT_DURATION = 4.0

const DESKTOP_SCENE = preload(
    "res://scenes/core/desktop.tscn"
)

const MESSAGES = [
    "Initialising the Wommit environment",
    "Loading all the retro colours",
    "Preparing all the buttons and wires",
    "Ready to launch!"
]

var elapsed: float = 0.0
var progress: float = 0.0


func _ready() -> void:
    scale = Vector2(2, 2)


func _process(delta: float) -> void:
    elapsed += delta
    progress = minf(elapsed / BOOT_DURATION, 1.0)

    queue_redraw()

    if elapsed >= BOOT_DURATION + 1.0:
        set_process(false)
        get_tree().change_scene_to_packed(DESKTOP_SCENE)


func _draw() -> void:
    var font = preload("res://assets/fonts/CozetteVector.ttf")

    # Background and frame.
    draw_rect(Rect2(0, 0, 320, 256), BACKGROUND)
    draw_rect(Rect2(8, 8, 304, 240), BORDER, false, 1)

    # Header.
    draw_string(
        font, Vector2(0, 32),
        "PERSONAL COMPUTER SYSTEM",
        HORIZONTAL_ALIGNMENT_CENTER, 320, 8, MUTED
    )

    # WOM-Pi logo.
    draw_string(
        font, Vector2(0, 82),
        "WOM-Pi",
        HORIZONTAL_ALIGNMENT_CENTER, 320, 38, TITLE
    )

    # Retro rainbow stripe.
    var stripe_colours = [
        Color("#DE6860"),
        Color("#D68D38"),
        Color("#F4C45B"),
        Color("#648052"),
        Color("#638BC2"),
        Color("#78558F")
    ]

    for i in range(stripe_colours.size()):
        draw_rect(
            Rect2(64 + i * 32, 92, 32, 3),
            stripe_colours[i]
        )

    # Software version.
    draw_string(
        font, Vector2(0, 110),
        "SYSTEM SOFTWARE V0.1.0",
        HORIZONTAL_ALIGNMENT_CENTER, 320, 8, TEXT
    )

    # Startup messages.
    for i in range(MESSAGES.size()):
        if elapsed >= i * 0.8:
            var y = 138 + i * 13

            draw_string(
                font, Vector2(34, y),
                MESSAGES[i],
                HORIZONTAL_ALIGNMENT_LEFT, -1, 9, TEXT
            )

            if elapsed >= (i + 1) * 0.8:
                draw_string(
                    font, Vector2(268, y),
                    "OK",
                    HORIZONTAL_ALIGNMENT_LEFT, -1, 9, SUCCESS
                )

    # Segmented progress bar.
    draw_rect(Rect2(34, 194, 252, 12), BORDER, false, 1)

    var segments = int(progress * 25)

    for i in range(segments):
        draw_rect(
            Rect2(36 + i * 10, 197, 8, 6),
            LOADING
        )

    # Startup status.
    var status = "PLEASE WAIT"

    if progress >= 1.0:
        status = "SYSTEM READY"

    draw_string(
        font, Vector2(0, 222),
        status,
        HORIZONTAL_ALIGNMENT_CENTER, 320, 8, TEXT
    )

    # Footer.
    draw_string(
        font, Vector2(0, 237),
        "WOMMIT WORLD ONLINE",
        HORIZONTAL_ALIGNMENT_CENTER, 320, 7, MUTED
    )
