
extends Control
## WOM-Pi animated startup screen.

const FONT = preload(
    "res://assets/fonts/CozetteVector.ttf"
)

const DESKTOP_SCENE = preload(
    "res://scenes/core/desktop.tscn"
)

const BOOT_DURATION = 4.0

const MESSAGES = [
    "Initialising Wommit interface",
    "Loading retro colours",
    "Checking all the buttons and wires",
    "Ready to rock!"
]

var elapsed: float = 0.0
var progress: float = 0.0


func _process(delta: float) -> void:
    elapsed += delta
    progress = minf(elapsed / BOOT_DURATION, 1.0)

    queue_redraw()

    if elapsed >= BOOT_DURATION + 1.0:
        set_process(false)
        get_tree().change_scene_to_packed(DESKTOP_SCENE)


func _draw() -> void:
    # Background and border.
    draw_rect(
        Rect2(0, 0, 640, 512),
        WomPalette.BLACK
    )

    draw_rect(
        Rect2(16, 16, 608, 480),
        WomPalette.BLUE,
        false,
        2
    )

    # Header.
    draw_centred_text(
        "THE WOMMIT PERSONAL COMPUTER SYSTEM",
        58,
        13,
        WomPalette.SILVER
    )

    # Logo shadow.
    draw_string(
        FONT,
        Vector2(4, 158),
        "WOM-Pi",
        HORIZONTAL_ALIGNMENT_CENTER,
        640,
        78,
        WomPalette.DARK_BLUE
    )

    # Main logo.
    draw_centred_text(
        "WOM-Pi",
        154,
        78,
        WomPalette.LIGHT_BLUE
    )

    # Rainbow stripe.
    var stripe_colours = [
        WomPalette.CORAL,
        WomPalette.ORANGE,
        WomPalette.GOLD,
        WomPalette.GREEN,
        WomPalette.MID_BLUE,
        WomPalette.PURPLE
    ]

    for i in range(stripe_colours.size()):
        draw_rect(
            Rect2(128 + i * 64, 184, 64, 6),
            stripe_colours[i]
        )

    # Software version.
    draw_centred_text(
        "SYSTEM SOFTWARE V0.1.0",
        220,
        13,
        WomPalette.LIGHT_GREY
    )

    # Startup messages.
    for i in range(MESSAGES.size()):
        if elapsed >= i * 0.8:
            var y = 274 + i * 30

            draw_string(
                FONT,
                Vector2(48, y),
                MESSAGES[i],
                HORIZONTAL_ALIGNMENT_LEFT,
                -1,
                26,
                WomPalette.LIGHT_GREY
            )

            if elapsed >= (i + 1) * 0.8:
                draw_string(
                    FONT,
                    Vector2(550, y),
                    "OK",
                    HORIZONTAL_ALIGNMENT_LEFT,
                    -1,
                    26,
                    WomPalette.LIGHT_GREEN
                )

    # Progress bar outline.
    draw_rect(
        Rect2(48, 386, 544, 24),
        WomPalette.BLUE,
        false,
        2
    )

    # Progress bar segments.
    var segments = int(progress * 25)

    for i in range(segments):
        draw_rect(
            Rect2(52 + i * 21, 391, 18, 14),
            WomPalette.MID_BLUE
        )

    # Startup status.
    var status = "PLEASE WAIT"

    if progress >= 1.0:
        status = "SYSTEM READY"

    draw_centred_text(
        status,
        448,
        26,
        WomPalette.CREAM
    )

    # Footer.
    draw_centred_text(
        "WOMMODORE AMIGA 5000",
        478,
        13,
        WomPalette.SILVER
    )


func draw_centred_text(
    content: String,
    y: float,
    font_size: int,
    colour: Color
) -> void:

    draw_string(
        FONT,
        Vector2(0, y),
        content,
        HORIZONTAL_ALIGNMENT_CENTER,
        640,
        font_size,
        colour
    )
