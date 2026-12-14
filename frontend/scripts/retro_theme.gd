
class_name RetroTheme
extends RefCounted
## Shared visual theme for WOM-Pi.

const FONT = preload(
    "res://assets/fonts/CozetteVector.ttf"
)


static func create() -> Theme:
    var theme = Theme.new()

    theme.default_font = FONT
    theme.default_font_size = 26

    # Labels.
    theme.set_color(
        "font_color", "Label", WomPalette.CREAM
    )

    # Button text.
    theme.set_color(
        "font_color", "Button", WomPalette.CREAM
    )

    theme.set_color(
        "font_hover_color", "Button", WomPalette.CREAM
    )

    theme.set_color(
        "font_pressed_color", "Button", WomPalette.CREAM
    )

    theme.set_color(
        "font_focus_color", "Button", WomPalette.CREAM
    )

    # Button states.
    theme.set_stylebox(
        "normal", "Button",
        create_bevel(WomPalette.DARK_BLUE)
    )

    theme.set_stylebox(
        "hover", "Button",
        create_bevel(WomPalette.BLUE)
    )

    theme.set_stylebox(
        "pressed", "Button",
        create_bevel(WomPalette.NAVY, true)
    )

    # Keyboard focus indicator.
    var focus = StyleBoxFlat.new()
    focus.draw_center = false
    focus.set_border_width_all(2)
    focus.border_color = WomPalette.GOLD

    theme.set_stylebox("focus", "Button", focus)

    # General panels.
    theme.set_stylebox(
        "panel", "PanelContainer",
        create_bevel(WomPalette.NAVY)
    )

    return theme


static func create_bevel(
    colour: Color,
    pressed: bool = false
) -> StyleBoxFlat:

    var style = StyleBoxFlat.new()

    style.bg_color = colour
    style.set_border_width_all(2)

    style.border_color = WomPalette.SILVER
    style.border_blend = false

    style.shadow_color = WomPalette.BLACK

    if pressed:
        style.shadow_size = 0
    else:
        style.shadow_size = 2
        style.shadow_offset = Vector2(1, 1)

    style.content_margin_left = 8
    style.content_margin_right = 8
    style.content_margin_top = 6
    style.content_margin_bottom = 6

    style.anti_aliasing = false

    return style
