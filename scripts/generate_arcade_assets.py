
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]

BACKGROUNDS = ROOT / "frontend/assets/backgrounds/arcade"
SPRITES = ROOT / "frontend/assets/sprites/arcade"

BACKGROUNDS.mkdir(parents=True, exist_ok=True)
SPRITES.mkdir(parents=True, exist_ok=True)

BLACK = "#101018"
CHARCOAL = "#252532"
DARK_GREY = "#454554"
GREY = "#696978"
SILVER = "#9696A0"
CREAM = "#FFF8E8"

NAVY = "#182039"
DARK_BLUE = "#293C68"
BLUE = "#405E96"

PURPLE = "#78558F"

DARK_GREEN = "#23382C"
FOREST_GREEN = "#3E5940"
GREEN = "#648052"
LIGHT_GREEN = "#A0B66C"

DARK_BROWN = "#453126"
BROWN = "#785039"

DARK_RED = "#702C38"
RED = "#AC4048"
CORAL = "#DE6860"

GOLD = "#F4C45B"
YELLOW = "#F9E59B"


def generate_background():
    image = Image.new("RGB", (320, 256), NAVY)
    draw = ImageDraw.Draw(image)

    # Striped wallpaper.
    for x in range(0, 320, 16):
        draw.rectangle(
            (x, 0, x + 1, 183),
            fill=DARK_BLUE,
        )

    # Chequered floor.
    for y in range(185, 256, 16):
        for x in range(0, 320, 16):
            colour = (
                DARK_GREY
                if (x // 16 + (y - 185) // 16) % 2 == 0
                else CHARCOAL
            )

            draw.rectangle(
                (x, y, x + 15, y + 15),
                fill=colour,
            )

    draw.rectangle((0, 180, 319, 184), fill=BLACK)

    # Arcade sign.
    draw.rectangle(
        (88, 17, 232, 46),
        fill=BLACK,
        outline=PURPLE,
        width=2,
    )

    draw.text(
        (160, 31),
        "WOM ARCADE",
        fill=GOLD,
        anchor="mm",
    )

    # Arcade stools.
    for x in (37, 118, 199):
        draw.rectangle(
            (x, 211, x + 25, 218),
            fill=RED,
        )

        draw.rectangle(
            (x + 10, 219, x + 15, 237),
            fill=SILVER,
        )

        draw.rectangle(
            (x + 3, 237, x + 22, 240),
            fill=GREY,
        )

    # Exit sign.
    draw.rectangle(
        (270, 40, 305, 52),
        fill=DARK_GREEN,
    )

    draw.text(
        (287, 46),
        "EXIT",
        fill=LIGHT_GREEN,
        anchor="mm",
    )

    image.save(BACKGROUNDS / "room.png")


def generate_cabinet(filename, title, colour, style):
    image = Image.new("RGBA", (71, 134))
    draw = ImageDraw.Draw(image)

    # Cabinet silhouette.
    draw.polygon(
        [
            (7, 0),
            (65, 0),
            (65, 20),
            (59, 32),
            (59, 66),
            (70, 81),
            (70, 133),
            (0, 133),
            (0, 81),
            (8, 66),
            (8, 32),
            (2, 20),
            (2, 5),
        ],
        fill=colour,
        outline=BLACK,
        width=2,
    )

    # Marquee.
    draw.rectangle((7, 4, 64, 21), fill=BLACK)

    draw.text(
        (36, 12),
        title,
        fill=YELLOW,
        anchor="mm",
    )

    # CRT monitor.
    draw.rectangle((10, 27, 62, 70), fill=BLACK)

    draw.rounded_rectangle(
        (14, 31, 58, 66),
        radius=3,
        fill=CHARCOAL,
    )

    generate_screen(draw, style)

    # Control panel.
    draw.polygon(
        [(8, 70), (59, 70), (68, 83), (2, 83)],
        fill=GREY,
    )

    # Joystick.
    draw.rectangle((18, 69, 20, 79), fill=BLACK)
    draw.rectangle((15, 65, 23, 71), fill=RED)

    # Buttons.
    draw.rectangle((39, 75, 46, 79), fill=GOLD)
    draw.rectangle((49, 75, 56, 79), fill=RED)

    # Coin compartment.
    draw.rectangle((9, 91, 61, 125), fill=CHARCOAL)
    draw.rectangle((29, 97, 43, 115), fill=BLACK)
    draw.rectangle((33, 101, 39, 103), fill=SILVER)

    draw.rectangle((0, 129, 70, 133), fill=BLACK)

    image.save(SPRITES / filename)


def generate_screen(draw, style):
    if style == "amiga":
        draw.rectangle((19, 36, 53, 60), fill=BLUE)

        for x in range(22, 48, 8):
            draw.rectangle(
                (x, 41, x + 5, 45),
                fill=YELLOW,
            )

        draw.rectangle((32, 52, 41, 57), fill=CORAL)

    elif style == "arcade":
        colours = [LIGHT_GREEN, GOLD, CORAL]

        for row, colour in enumerate(colours):
            for column in range(4):
                x = 18 + column * 10
                y = 35 + row * 6

                draw.rectangle(
                    (x, y, x + 6, y + 4),
                    fill=colour,
                )

        draw.polygon(
            [(30, 60), (43, 60), (36, 54)],
            fill=CREAM,
        )

    elif style == "console":
        draw.rectangle(
            (16, 33, 56, 63),
            fill=DARK_BLUE,
        )

        draw.polygon(
            [
                (16, 57),
                (30, 57),
                (30, 49),
                (42, 49),
                (42, 42),
                (56, 42),
                (56, 63),
                (16, 63),
            ],
            fill=GREEN,
        )

        draw.rectangle((32, 44, 37, 51), fill=CORAL)


def generate_door():
    image = Image.new("RGBA", (49, 129))
    draw = ImageDraw.Draw(image)

    draw.rectangle((0, 0, 48, 128), fill=BLACK)
    draw.rectangle((4, 4, 44, 124), fill=BROWN)
    draw.rectangle((8, 9, 40, 119), fill=DARK_BROWN)

    draw.rectangle((11, 13, 37, 57), fill=BROWN)
    draw.rectangle((11, 64, 37, 115), fill=BROWN)

    draw.rectangle((11, 60, 17, 63), fill=GOLD)

    image.save(SPRITES / "door.png")


def main():
    generate_background()

    generate_cabinet(
        "amiga.png",
        "AMIGA",
        DARK_RED,
        "amiga",
    )

    generate_cabinet(
        "arcade.png",
        "ARCADE",
        DARK_BLUE,
        "arcade",
    )

    generate_cabinet(
        "console.png",
        "CONSOLE",
        FOREST_GREEN,
        "console",
    )

    generate_door()

    print("Arcade artwork generated successfully.")


if __name__ == "__main__":
    main()
