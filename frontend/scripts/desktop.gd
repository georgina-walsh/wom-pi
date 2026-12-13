
extends Control
## Main WOM-Pi desktop environment.

const BACKGROUND = Color("#293C68")
const PANEL = Color("#182039")
const SILVER = Color("#9696A0")
const LIGHT_GREY = Color("#BEBEC5")
const DARK_GREY = Color("#454554")
const CREAM = Color("#FFF8E8")
const BLACK = Color("#101018")
const BLUE = Color("#638BC2")

const APPLICATIONS = [
    "Hi-Fi",
    "Cinema",
    "Arcade",
    "Writing",
    "Diary",
    "Recorder",
    "Time Capsule",
    "Library",
    "Internet",
    "Files",
    "Settings",
    "Shutdown"
]

var status_label: Label


func _ready() -> void:
    create_desktop()


func create_desktop() -> void:
    # Desktop background.
    add_panel(Vector2.ZERO, Vector2(320, 256), BACKGROUND)

    # Top menu bar.
    add_panel(Vector2.ZERO, Vector2(320, 14), LIGHT_GREY)

    add_label(
        "WOM-Pi Workbench",
        Vector2(5, 1),
        Vector2(200, 12),
        8,
        BLACK
    )

    add_label(
        "V0.1.0",
        Vector2(280, 1),
        Vector2(40, 12),
        7,
        BLACK
    )

    # Main application area.
    add_panel(
        Vector2(7, 22),
        Vector2(306, 208),
        PANEL
    )

    add_panel(
        Vector2(8, 23),
        Vector2(304, 13),
        BLUE
    )

    add_label(
        "Personal Computing Environment",
        Vector2(13, 23),
        Vector2(290, 13),
        8,
        BLACK
    )

    # Application buttons.
    for i in range(APPLICATIONS.size()):
        var column = i % 4
        var row = floori(i / 4.0)

        var button_position = Vector2(
            18 + column * 74,
            43 + row * 61
        )

        create_application_button(
            APPLICATIONS[i],
            button_position
        )

    # Bottom status bar.
    add_panel(
        Vector2(0, 238),
        Vector2(320, 18),
        LIGHT_GREY
    )

    status_label = add_label(
        "System ready.",
        Vector2(8, 240),
        Vector2(304, 14),
        8,
        BLACK
    )


func add_panel(
    panel_position: Vector2,
    panel_size: Vector2,
    colour: Color
) -> void:
    var panel = ColorRect.new()

    panel.position = panel_position
    panel.size = panel_size
    panel.color = colour
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

    add_child(panel)


func add_label(
    content: String,
    label_position: Vector2,
    label_size: Vector2,
    font_size: int,
    colour: Color
) -> Label:
    var label = Label.new()

    label.text = content
    label.position = label_position
    label.size = label_size

    label.add_theme_font_size_override(
        "font_size", font_size
    )

    label.add_theme_color_override(
        "font_color", colour
    )

    label.mouse_filter = Control.MOUSE_FILTER_IGNORE

    add_child(label)

    return label


func create_application_button(
    application_name: String,
    button_position: Vector2
) -> void:
    var button = Button.new()

    button.text = application_name
    button.position = button_position
    button.size = Vector2(62, 52)

    button.add_theme_font_size_override("font_size", 8)
    button.add_theme_color_override("font_color", CREAM)

    button.add_theme_stylebox_override(
        "normal",
        create_button_style(BACKGROUND)
    )

    button.add_theme_stylebox_override(
        "hover",
        create_button_style(BLUE)
    )

    button.add_theme_stylebox_override(
        "pressed",
        create_button_style(DARK_GREY)
    )

    button.pressed.connect(
        open_application.bind(application_name)
    )

    button.mouse_entered.connect(
        show_application_status.bind(application_name)
    )

    button.mouse_exited.connect(reset_status)

    add_child(button)


func create_button_style(colour: Color) -> StyleBoxFlat:
    var style = StyleBoxFlat.new()

    style.bg_color = colour

    style.border_width_top = 1
    style.border_width_left = 1
    style.border_width_bottom = 1
    style.border_width_right = 1

    style.border_color = SILVER

    return style


func show_application_status(application_name: String) -> void:
    status_label.text = "Open " + application_name


func reset_status() -> void:
    status_label.text = "System ready."


func open_application(application_name: String) -> void:
    status_label.text = application_name + " selected."

    print("Opening application: ", application_name)
