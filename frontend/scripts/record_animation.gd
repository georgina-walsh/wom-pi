
class_name RecordAnimation
extends Control
## Animates the vinyl record during music playback.

const RECORD_CENTRE = Vector2(38, 10)
const RECORD_RADIUS = Vector2(27, 8)
const ROTATION_SPEED = 3.49

var rotation_angle: float = 0.0


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE

    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

    queue_redraw()


func _process(delta: float) -> void:
    if MusicPlayer.is_playing():
        rotation_angle = fposmod(
            rotation_angle + delta * ROTATION_SPEED,
            TAU
        )

        queue_redraw()


func _draw() -> void:
    draw_record_reflections()
    draw_label_marker()


func draw_record_reflections() -> void:
    for index in range(3):
        var angle = rotation_angle + index * 0.18

        var position = RECORD_CENTRE + Vector2(
            cos(angle) * RECORD_RADIUS.x * 0.85,
            sin(angle) * RECORD_RADIUS.y * 0.85
        )

        draw_rect(
            Rect2(position.round(), Vector2(2, 1)),
            WomPalette.GREY
        )


func draw_label_marker() -> void:
    var position = RECORD_CENTRE + Vector2(
        cos(rotation_angle) * 4.0,
        sin(rotation_angle) * 2.0
    )

    draw_rect(
        Rect2(position.round(), Vector2(2, 1)),
        WomPalette.CREAM
    )
