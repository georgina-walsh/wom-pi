
"""Pixel artwork for the WOM-Pi hi-fi room."""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]

BACKGROUND_DIR = ROOT / "frontend/assets/backgrounds/hifi"
SPRITE_DIR = ROOT / "frontend/assets/sprites/hifi"

WIDTH = 320
HEIGHT = 256

PALETTE = {
    "black": "#101018",
    "charcoal": "#252532",
    "dark_grey": "#454554",
    "grey": "#696978",
    "silver": "#9696A0",
    "light_grey": "#BEBEC5",
    "white": "#DEDEE0",
    "cream": "#FFF8E8",
    "navy": "#182039",
    "dark_blue": "#293C68",
    "blue": "#405E96",
    "mid_blue": "#638BC2",
    "light_blue": "#99BDE3",
    "dark_purple": "#403050",
    "purple": "#78558F",
    "lavender": "#B18BBE",
    "dark_green": "#23382C",
    "forest_green": "#3E5940",
    "green": "#648052",
    "light_green": "#A0B66C",
    "dark_brown": "#453126",
    "brown": "#785039",
    "tan": "#AF8052",
    "sand": "#DFC49A",
    "dark_red": "#702C38",
    "red": "#AC4048",
    "coral": "#DE6860",
    "peach": "#F4A08A",
    "dark_orange": "#9E582B",
    "orange": "#D68D38",
    "gold": "#F4C45B",
    "yellow": "#F9E59B",
}

P = PALETTE


def draw_wall(draw):
    """Draw wallpaper and skirting boards."""

    draw.rectangle(
        (0, 0, 319, 183),
        fill=P["sand"],
    )

    for x in range(0, WIDTH, 16):
        draw.rectangle(
            (x, 0, x + 3, 176),
            fill=P["tan"],
        )

    draw.rectangle(
        (0, 176, 319, 183),
        fill=P["dark_brown"],
    )

    draw.line(
        (0, 176, 319, 176),
        fill=P["brown"],
    )


def draw_floor(draw):
    """Draw wooden floorboards."""

    draw.rectangle(
        (0, 184, 319, 255),
        fill=P["brown"],
    )

    for y in range(184, 256, 12):
        draw.line(
            (0, y, 319, y),
            fill=P["dark_brown"],
        )

        offset = 0 if y % 24 == 4 else 24

        for x in range(offset, WIDTH, 48):
            draw.line(
                (x, y, x, y + 11),
                fill=P["dark_brown"],
            )

        draw.line(
            (0, y + 1, 319, y + 1),
            fill=P["tan"],
        )


def draw_window(draw):
    """Draw a window overlooking an evening landscape."""

    draw.rectangle(
        (112, 14, 208, 80),
        fill=P["dark_brown"],
    )

    draw.rectangle(
        (117, 19, 203, 75),
        fill=P["navy"],
    )

    draw.ellipse(
        (178, 25, 190, 37),
        fill=P["yellow"],
    )

    draw.polygon(
        [(117, 75), (117, 58), (145, 38), (180, 75)],
        fill=P["dark_blue"],
    )

    draw.polygon(
        [(140, 75), (178, 47), (203, 63), (203, 75)],
        fill=P["dark_green"],
    )

    draw.rectangle(
        (158, 19, 162, 75),
        fill=P["brown"],
    )

    draw.rectangle(
        (117, 45, 203, 49),
        fill=P["brown"],
    )

    draw.rectangle(
        (108, 80, 212, 85),
        fill=P["tan"],
    )


def draw_record_shelf(draw):
    """Draw wooden shelving containing vinyl records."""

    draw.rectangle(
        (12, 54, 78, 191),
        fill=P["dark_brown"],
    )

    draw.rectangle(
        (16, 58, 74, 187),
        fill=P["charcoal"],
    )

    record_colours = [
        P["red"],
        P["mid_blue"],
        P["cream"],
        P["green"],
        P["purple"],
        P["orange"],
        P["dark_red"],
    ]

    for shelf_y in (62, 104, 146):
        for i in range(12):
            x = 18 + i * 4
            height = 28 + (i % 3) * 3

            draw.rectangle(
                (x, shelf_y + 34 - height, x + 2, shelf_y + 34),
                fill=record_colours[i % len(record_colours)],
            )

        draw.rectangle(
            (12, shelf_y + 35, 78, shelf_y + 39),
            fill=P["brown"],
        )


def draw_cabinet(draw):
    """Draw the cabinet supporting the hi-fi equipment."""

    draw.rectangle(
        (96, 153, 224, 205),
        fill=P["dark_brown"],
    )

    draw.rectangle(
        (100, 157, 220, 199),
        fill=P["brown"],
    )

    draw.rectangle(
        (92, 149, 228, 156),
        fill=P["tan"],
    )

    draw.line(
        (160, 158, 160, 199),
        fill=P["dark_brown"],
        width=2,
    )

    draw.rectangle(
        (150, 176, 153, 185),
        fill=P["gold"],
    )

    draw.rectangle(
        (167, 176, 170, 185),
        fill=P["gold"],
    )

    for x in (102, 212):
        draw.rectangle(
            (x, 205, x + 6, 214),
            fill=P["dark_brown"],
        )


def draw_door(draw):
    """Draw the exit door."""

    draw.rectangle(
        (255, 30, 307, 183),
        fill=P["dark_brown"],
    )

    draw.rectangle(
        (260, 35, 302, 182),
        fill=P["brown"],
    )

    for top, bottom in ((43, 97), (109, 169)):
        draw.rectangle(
            (265, top, 297, bottom),
            outline=P["dark_brown"],
            width=2,
        )

        draw.line(
            (267, top + 2, 295, top + 2),
            fill=P["tan"],
        )

    draw.ellipse(
        (264, 103, 269, 108),
        fill=P["gold"],
    )


def draw_rug(draw):
    """Draw a patterned rug."""

    draw.polygon(
        [(90, 218), (230, 218), (250, 249), (70, 249)],
        fill=P["dark_red"],
    )

    draw.polygon(
        [(96, 222), (224, 222), (239, 245), (81, 245)],
        outline=P["gold"],
        width=2,
    )

    for x in range(110, 220, 20):
        draw.polygon(
            [(x, 225), (x + 7, 233), (x, 241), (x - 7, 233)],
            fill=P["red"],
        )


def create_room():
    """Generate the complete static room background."""

    image = Image.new(
        "RGB",
        (WIDTH, HEIGHT),
        P["black"],
    )

    draw = ImageDraw.Draw(image)

    draw_wall(draw)
    draw_floor(draw)
    draw_window(draw)
    draw_record_shelf(draw)
    draw_cabinet(draw)
    draw_door(draw)
    draw_rug(draw)

    image.save(BACKGROUND_DIR / "room.png")

    print("Created hi-fi room background.")
    
    

def create_sprite(name, size, draw_function):
    """Create and save a transparent pixel-art sprite."""

    image = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    draw_function(draw)

    image.save(SPRITE_DIR / f"{name}.png")

    print(f"Created {name} sprite.")


def draw_turntable(draw):
    """Draw a vintage vinyl turntable."""

    # Wooden base
    draw.rectangle((0, 4, 111, 28), fill=P["dark_brown"])
    draw.rectangle((2, 5, 109, 25), fill=P["brown"])

    # Silver upper surface
    draw.polygon(
        [(5, 0), (106, 0), (111, 20), (0, 20)],
        fill=P["silver"],
    )

    draw.line((5, 0, 106, 0), fill=P["white"])
    draw.line((0, 20, 111, 20), fill=P["dark_grey"])

    # Platter
    draw.ellipse((8, 1, 68, 19), fill=P["dark_grey"])
    draw.ellipse((11, 2, 65, 18), fill=P["black"])

    # Record grooves
    for inset in (3, 6, 9):
        draw.ellipse(
            (11 + inset, 2 + inset // 2,
             65 - inset, 18 - inset // 2),
            outline=P["dark_grey"],
        )

    # Record label and spindle
    draw.ellipse((30, 7, 46, 13), fill=P["red"])
    draw.point((38, 10), fill=P["white"])

    # Tonearm
    draw.ellipse((91, 2, 101, 9), fill=P["dark_grey"])
    draw.line(
        [(96, 5), (94, 13), (77, 17)],
        fill=P["white"],
        width=2,
    )

    draw.rectangle((74, 16, 79, 18), fill=P["black"])

    # Controls
    draw.rectangle((83, 22, 92, 25), fill=P["black"])
    draw.rectangle((96, 22, 105, 25), fill=P["silver"])
    draw.point((86, 23), fill=P["light_green"])

    # Feet
    draw.rectangle((7, 28, 16, 30), fill=P["black"])
    draw.rectangle((95, 28, 104, 30), fill=P["black"])


def draw_cassette_deck(draw):
    """Draw a front-loading cassette deck."""

    draw.rectangle((0, 0, 111, 19), fill=P["dark_grey"])
    draw.rectangle((1, 1, 110, 17), fill=P["silver"])
    draw.line((1, 1, 110, 1), fill=P["white"])

    # Cassette compartment
    draw.rectangle((5, 4, 58, 15), fill=P["black"])
    draw.rectangle((8, 5, 55, 14), fill=P["charcoal"])

    # Cassette label
    draw.rectangle((12, 6, 51, 8), fill=P["cream"])

    # Tape reels
    for x in (18, 44):
        draw.ellipse(
            (x - 4, 7, x + 4, 14),
            fill=P["light_grey"],
        )

        draw.ellipse(
            (x - 1, 9, x + 1, 11),
            fill=P["black"],
        )

    # Tape between reels
    draw.line((22, 13, 40, 13), fill=P["brown"])

    # Level display
    draw.rectangle((64, 4, 105, 9), fill=P["black"])

    for i in range(9):
        colour = P["light_green"]

        if i > 5:
            colour = P["gold"]

        draw.rectangle(
            (66 + i * 4, 6, 68 + i * 4, 7),
            fill=colour,
        )

    # Playback buttons
    for x in range(64, 106, 8):
        draw.rectangle(
            (x, 12, x + 5, 15),
            fill=P["dark_grey"],
        )

        draw.line(
            (x, 12, x + 5, 12),
            fill=P["white"],
        )


def draw_amplifier(draw):
    """Draw a stereo amplifier with analogue meters."""

    draw.rectangle((0, 0, 111, 21), fill=P["dark_grey"])
    draw.rectangle((1, 1, 110, 19), fill=P["silver"])
    draw.line((1, 1, 110, 1), fill=P["white"])

    # Analogue VU meters
    for x in (5, 35):
        draw.rectangle(
            (x, 4, x + 26, 16),
            fill=P["black"],
        )

        draw.rectangle(
            (x + 2, 6, x + 24, 14),
            fill=P["gold"],
        )

        for tick in range(5):
            tick_x = x + 5 + tick * 4

            draw.line(
                (tick_x, 7, tick_x, 9),
                fill=P["brown"],
            )

        draw.line(
            (x + 13, 14, x + 7, 7),
            fill=P["dark_red"],
        )

    # Small control knobs
    for x in (70, 80):
        draw.ellipse(
            (x - 3, 10, x + 3, 16),
            fill=P["dark_grey"],
        )

        draw.point((x, 11), fill=P["white"])

    # Main volume knob
    draw.ellipse((89, 3, 106, 19), fill=P["dark_grey"])
    draw.ellipse((91, 5, 104, 17), fill=P["grey"])
    draw.line((98, 11, 98, 6), fill=P["white"])

    # Power indicator
    draw.rectangle((68, 4, 71, 6), fill=P["light_green"])


def draw_radio(draw):
    """Draw a vintage radio tuner."""

    draw.rectangle((0, 0, 111, 17), fill=P["dark_grey"])
    draw.rectangle((1, 1, 110, 15), fill=P["silver"])
    draw.line((1, 1, 110, 1), fill=P["white"])

    # Illuminated tuning display
    draw.rectangle((5, 3, 84, 13), fill=P["navy"])

    for x in range(8, 82, 4):
        height = 4 if x % 8 == 0 else 2

        draw.line(
            (x, 5, x, 5 + height),
            fill=P["light_green"],
        )

    # Tuning needle
    draw.line((47, 4, 47, 12), fill=P["coral"], width=2)

    # Tuning knob
    draw.ellipse((91, 2, 105, 15), fill=P["dark_grey"])
    draw.ellipse((93, 4, 103, 13), fill=P["grey"])
    draw.line((98, 8, 102, 5), fill=P["white"])


def draw_speaker(draw):
    """Draw a wooden three-way loudspeaker."""

    # Wooden enclosure
    draw.rectangle((0, 0, 29, 65), fill=P["dark_brown"])
    draw.rectangle((1, 1, 28, 63), fill=P["brown"])
    draw.line((1, 1, 28, 1), fill=P["tan"])

    # Front panel
    draw.rectangle((4, 4, 25, 60), fill=P["charcoal"])

    # Tweeter
    draw.ellipse((10, 8, 19, 17), fill=P["grey"])
    draw.ellipse((12, 10, 17, 15), fill=P["black"])

    # Mid-range driver
    draw.ellipse((7, 21, 22, 36), fill=P["dark_grey"])
    draw.ellipse((9, 23, 20, 34), fill=P["grey"])
    draw.ellipse((12, 26, 17, 31), fill=P["black"])

    # Woofer
    draw.ellipse((5, 39, 24, 58), fill=P["dark_grey"])
    draw.ellipse((7, 41, 22, 56), fill=P["grey"])
    draw.ellipse((11, 45, 18, 52), fill=P["black"])

    # Feet
    draw.rectangle((3, 64, 9, 65), fill=P["black"])
    draw.rectangle((20, 64, 26, 65), fill=P["black"])


def draw_cassette_collection(draw):
    """Draw a small collection of cassette cases."""

    colours = [
        P["red"],
        P["cream"],
        P["mid_blue"],
        P["green"],
        P["orange"],
        P["purple"],
    ]

    for i, colour in enumerate(colours):
        x = i * 6

        draw.rectangle(
            (x, 1, x + 5, 19),
            fill=P["dark_grey"],
        )

        draw.rectangle(
            (x + 1, 2, x + 4, 17),
            fill=colour,
        )

        draw.line(
            (x + 1, 5, x + 4, 5),
            fill=P["white"],
        )


def main():
    BACKGROUND_DIR.mkdir(parents=True, exist_ok=True)
    SPRITE_DIR.mkdir(parents=True, exist_ok=True)

    create_room()

    create_sprite("turntable", (112, 31), draw_turntable)
    create_sprite("cassette_deck", (112, 20), draw_cassette_deck)
    create_sprite("amplifier", (112, 22), draw_amplifier)
    create_sprite("radio", (112, 18), draw_radio)
    create_sprite("speaker", (30, 66), draw_speaker)
    create_sprite(
        "cassette_collection",
        (36, 20),
        draw_cassette_collection,
    )


if __name__ == "__main__":
    main()