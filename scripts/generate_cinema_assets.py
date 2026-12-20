
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]

BACKGROUNDS = ROOT / "frontend/assets/backgrounds/cinema"
SPRITES = ROOT / "frontend/assets/sprites/cinema"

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
DARK_PURPLE = "#403050"
PURPLE = "#78558F"
DARK_GREEN = "#23382C"
FOREST_GREEN = "#3E5940"
GREEN = "#648052"
LIGHT_GREEN = "#A0B66C"
DARK_BROWN = "#453126"
BROWN = "#785039"
TAN = "#AF8052"
SAND = "#DFC49A"
DARK_RED = "#702C38"
RED = "#AC4048"
ORANGE = "#D68D38"
GOLD = "#F4C45B"
YELLOW = "#F9E59B"


def generate_background():
    image = Image.new("RGB", (320, 256), DARK_PURPLE)
    draw = ImageDraw.Draw(image)

    # Wallpaper.
    for x in range(0, 320, 16):
        draw.rectangle((x, 0, x + 2, 183), fill=PURPLE)

    # Wooden floor.
    draw.rectangle((0, 184, 319, 255), fill=DARK_BROWN)

    for y in range(184, 256, 12):
        draw.line((0, y, 319, y), fill=BROWN)

        offset = 0 if y % 24 == 4 else 32

        for x in range(offset, 320, 64):
            draw.line((x, y, x, y + 12), fill=BROWN)

    draw.rectangle((0, 180, 319, 184), fill=CHARCOAL)

    # Night-time window.
    draw.rectangle((103, 20, 217, 83), fill=BROWN)
    draw.rectangle((109, 26, 211, 77), fill=NAVY)

    draw.rectangle((159, 26, 162, 77), fill=BROWN)
    draw.rectangle((109, 50, 211, 53), fill=BROWN)

    stars = [
        (120, 33),
        (145, 42),
        (180, 32),
        (195, 42),
        (130, 64),
        (201, 66),
    ]

    for star in stars:
        draw.point(star, fill=YELLOW)

    # Curtains.
    draw.polygon(
        [(96, 18), (126, 18), (121, 86), (94, 86)],
        fill=DARK_RED,
    )

    draw.polygon(
        [(194, 18), (224, 18), (226, 86), (199, 86)],
        fill=DARK_RED,
    )

    for x in (100, 108, 116, 202, 210, 218):
        draw.rectangle((x, 22, x + 2, 80), fill=RED)

    draw.rectangle((92, 14, 228, 19), fill=CHARCOAL)

    # Television cabinet.
    draw.rectangle((93, 153, 227, 197), fill=DARK_BROWN)
    draw.rectangle((89, 151, 231, 156), fill=TAN)
    draw.rectangle((101, 162, 219, 185), fill=CHARCOAL)

    draw.rectangle((103, 193, 111, 201), fill=CHARCOAL)
    draw.rectangle((209, 193, 217, 201), fill=CHARCOAL)

    # Rug.
    draw.rectangle((79, 208, 241, 251), fill=DARK_RED)
    draw.rectangle((85, 213, 235, 246), fill=RED)
    draw.rectangle((90, 218, 230, 241), fill=DARK_RED)

    # Sofa.
    draw.rounded_rectangle(
        (96, 216, 224, 246),
        radius=5,
        fill=CHARCOAL,
    )

    draw.rounded_rectangle(
        (101, 208, 219, 234),
        radius=5,
        fill=FOREST_GREEN,
    )

    for x in (106, 161):
        draw.rounded_rectangle(
            (x, 211, x + 53, 231),
            radius=3,
            fill=GREEN,
        )

    for x in (92, 214):
        draw.rounded_rectangle(
            (x, 219, x + 14, 243),
            radius=3,
            fill=FOREST_GREEN,
        )

    draw.rectangle((106, 234, 214, 242), fill=DARK_GREEN)

    # Floor lamp.
    draw.rectangle((240, 112, 243, 192), fill=TAN)
    draw.rectangle((232, 190, 251, 193), fill=BROWN)

    draw.polygon(
        [(230, 91), (253, 91), (259, 115), (224, 115)],
        fill=SAND,
    )

    draw.rectangle((228, 113, 255, 116), fill=ORANGE)

    image.save(BACKGROUNDS / "room.png")


def generate_television():
    image = Image.new("RGBA", (116, 65))
    draw = ImageDraw.Draw(image)

    draw.rounded_rectangle(
        (0, 0, 115, 64),
        radius=5,
        fill=CHARCOAL,
    )

    draw.rounded_rectangle(
        (4, 3, 111, 59),
        radius=4,
        fill=GREY,
    )

    draw.rounded_rectangle(
        (8, 7, 92, 55),
        radius=7,
        fill=BLACK,
    )

    draw.rounded_rectangle(
        (12, 11, 88, 51),
        radius=5,
        fill=DARK_BLUE,
    )

    # Standby screen.
    draw.rectangle((23, 23, 77, 39), fill=NAVY)
    draw.text((28, 27), "WOM-TV", fill=CREAM)

    # Speaker grille.
    draw.rectangle((97, 10, 107, 29), fill=DARK_GREY)

    for y in range(13, 28, 4):
        draw.line((99, y, 105, y), fill=BLACK)

    # Controls and standby light.
    draw.ellipse((98, 34, 106, 42), fill=CHARCOAL)
    draw.rectangle((100, 49, 104, 52), fill=LIGHT_GREEN)

    image.save(SPRITES / "television.png")


def generate_vhs_player():
    image = Image.new("RGBA", (104, 16))
    draw = ImageDraw.Draw(image)

    draw.rectangle((0, 0, 103, 15), fill=DARK_GREY)
    draw.line((0, 0, 103, 0), fill=SILVER)
    draw.rectangle((10, 3, 65, 9), fill=BLACK)

    # Digital display.
    draw.rectangle((73, 3, 87, 8), fill=BLACK)
    draw.line((75, 5, 85, 5), fill=LIGHT_GREEN)

    draw.rectangle((94, 3, 99, 8), fill=GREY)

    image.save(SPRITES / "vhs_player.png")


def generate_vhs_collection():
    image = Image.new("RGBA", (65, 143))
    draw = ImageDraw.Draw(image)

    draw.rectangle((0, 0, 64, 142), fill=CHARCOAL)
    draw.rectangle((3, 3, 61, 139), fill=BROWN)

    colours = [
        RED,
        BLUE,
        GREEN,
        PURPLE,
        ORANGE,
        GREY,
    ]

    for shelf in range(3):
        y = 8 + shelf * 42

        draw.rectangle((8, y, 56, y + 37), fill=DARK_BROWN)

        for index in range(6):
            x = 9 + index * 8
            top = y + 4 + (index % 3) * 2

            draw.rectangle(
                (x, top, x + 5, y + 34),
                fill=colours[(index + shelf) % len(colours)],
            )

            draw.rectangle(
                (x + 1, y + 10, x + 4, y + 20),
                fill=SAND,
            )

            draw.rectangle(
                (x + 1, y + 30, x + 4, y + 32),
                fill=CHARCOAL,
            )

        draw.rectangle((3, y + 37, 61, y + 41), fill=TAN)

    image.save(SPRITES / "vhs_collection.png")


def generate_door():
    image = Image.new("RGBA", (59, 154))
    draw = ImageDraw.Draw(image)

    draw.rectangle((0, 0, 58, 153), fill=CHARCOAL)
    draw.rectangle((4, 4, 54, 149), fill=BROWN)
    draw.rectangle((9, 10, 49, 144), fill=DARK_BROWN)

    draw.rectangle((12, 14, 46, 69), fill=BROWN)
    draw.rectangle((12, 74, 46, 139), fill=BROWN)

    draw.rectangle((12, 73, 18, 76), fill=GOLD)

    image.save(SPRITES / "door.png")


def main():
    generate_background()
    generate_television()
    generate_vhs_player()
    generate_vhs_collection()
    generate_door()

    print("Cinema artwork generated successfully.")


if __name__ == "__main__":
    main()
