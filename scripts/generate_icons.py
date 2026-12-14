
"""Generate the initial WOM-Pi pixel-art application icons."""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "frontend" / "assets" / "icons"

BLACK = "#101018"
DARK_GREY = "#454554"
SILVER = "#9696A0"
LIGHT_GREY = "#BEBEC5"
CREAM = "#FFF8E8"

NAVY = "#182039"
BLUE = "#405E96"
MID_BLUE = "#638BC2"
LIGHT_BLUE = "#99BDE3"
PURPLE = "#78558F"

GREEN = "#648052"
LIGHT_GREEN = "#A0B66C"

BROWN = "#785039"
DARK_BROWN = "#453126"
TAN = "#AF8052"
SAND = "#DFC49A"

DARK_RED = "#702C38"
RED = "#AC4048"
CORAL = "#DE6860"

ORANGE = "#D68D38"
GOLD = "#F4C45B"
YELLOW = "#F9E59B"


def create_icon(name, draw_function):
    """Create and save a transparent 32x32 pixel icon."""
    image = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    draw_function(draw)

    image.save(OUTPUT / f"{name}.png")


def draw_hifi(draw):
    """Draw a vintage cassette deck."""
    draw.rectangle((1, 4, 30, 29), fill=DARK_GREY)
    draw.rectangle((2, 3, 29, 26), fill=SILVER)
    draw.rectangle((4, 6, 27, 20), fill=BLACK)

    for x in (10, 22):
        draw.ellipse((x - 5, 8, x + 5, 18), fill=LIGHT_GREY)
        draw.ellipse((x - 2, 11, x + 2, 15), fill=DARK_GREY)

    draw.rectangle((5, 23, 19, 24), fill=MID_BLUE)
    draw.rectangle((25, 23, 27, 24), fill=LIGHT_GREEN)


def draw_cinema(draw):
    """Draw a vintage television."""
    draw.rectangle((1, 4, 30, 27), fill=DARK_BROWN)
    draw.rectangle((2, 3, 29, 25), fill=BROWN)
    draw.rectangle((4, 5, 24, 23), fill=BLACK)
    draw.rectangle((6, 7, 22, 21), fill=MID_BLUE)

    draw.polygon(
        [(7, 20), (13, 12), (22, 20)],
        fill=NAVY,
    )

    draw.rectangle((27, 7, 28, 9), fill=GOLD)
    draw.rectangle((27, 12, 28, 14), fill=SILVER)


def draw_arcade(draw):
    """Draw an arcade cabinet."""
    draw.polygon(
        [(5, 1), (26, 1), (26, 17), (30, 22),
         (30, 31), (1, 31), (1, 22), (5, 17)],
        fill=PURPLE,
    )

    draw.rectangle((8, 5, 23, 17), fill=BLACK)
    draw.rectangle((12, 9, 19, 13), fill=LIGHT_GREEN)
    draw.rectangle((8, 21, 11, 26), fill=CORAL)
    draw.rectangle((20, 24, 25, 26), fill=GOLD)


def draw_writing(draw):
    """Draw paper and a pencil."""
    draw.polygon(
        [(4, 1), (21, 1), (27, 7), (27, 30), (4, 30)],
        fill=CREAM,
    )

    draw.polygon(
        [(21, 1), (21, 7), (27, 7)],
        fill=SILVER,
    )

    for y in range(9, 26, 4):
        draw.line((8, y, 21, y), fill=DARK_GREY)

    draw.polygon(
        [(18, 28), (27, 5), (31, 7), (22, 30)],
        fill=ORANGE,
    )

    draw.polygon(
        [(18, 28), (22, 30), (17, 31)],
        fill=DARK_BROWN,
    )


def draw_diary(draw):
    """Draw a bound diary."""
    draw.rectangle((4, 2, 27, 29), fill=DARK_RED)
    draw.rectangle((6, 3, 27, 26), fill=RED)
    draw.rectangle((9, 3, 10, 26), fill=GOLD)
    draw.rectangle((15, 10, 23, 17), fill=SAND)
    draw.rectangle((7, 28, 26, 29), fill=CREAM)


def draw_recorder(draw):
    """Draw a microphone."""
    draw.rounded_rectangle(
        (10, 1, 21, 20),
        radius=3,
        fill=LIGHT_GREY,
    )

    for y in (5, 9, 13):
        draw.line((12, y, 19, y), fill=DARK_GREY)

    draw.arc(
        (5, 10, 26, 26),
        start=0,
        end=180,
        fill=SILVER,
        width=2,
    )

    draw.rectangle((15, 25, 17, 30), fill=SILVER)
    draw.rectangle((9, 30, 23, 31), fill=SILVER)


def draw_capsule(draw):
    """Draw a memory chest."""
    draw.rectangle((3, 7, 28, 28), fill=BROWN)
    draw.rectangle((4, 9, 27, 26), fill=TAN)
    draw.rectangle((1, 3, 30, 9), fill=SAND)
    draw.rectangle((13, 10, 18, 28), fill=BROWN)
    draw.rectangle((12, 14, 19, 21), fill=GOLD)
    draw.rectangle((15, 17, 16, 19), fill=DARK_BROWN)


def draw_library(draw):
    """Draw a row of books."""
    colours = [RED, GREEN, MID_BLUE, ORANGE]

    for i, colour in enumerate(colours):
        x = 2 + i * 7
        y = 2 + (i % 2) * 4

        draw.rectangle((x, y, x + 5, 29), fill=colour)
        draw.rectangle((x + 1, 10, x + 4, 11), fill=CREAM)
        draw.rectangle((x + 1, 25, x + 4, 26), fill=SAND)


def draw_internet(draw):
    """Draw a globe."""
    draw.ellipse((2, 2, 29, 29), fill=MID_BLUE)

    draw.polygon(
        [(7, 7), (16, 7), (16, 11),
         (12, 11), (12, 16), (6, 16)],
        fill=LIGHT_GREEN,
    )

    draw.polygon(
        [(18, 17), (26, 17), (26, 22),
         (22, 22), (22, 27), (17, 27)],
        fill=LIGHT_GREEN,
    )

    draw.ellipse((9, 2, 22, 29), outline=BLUE)
    draw.line((2, 16, 29, 16), fill=BLUE)


def draw_files(draw):
    """Draw a file folder."""
    draw.polygon(
        [(1, 5), (14, 5), (18, 10),
         (30, 10), (30, 29), (1, 29)],
        fill=ORANGE,
    )

    draw.rectangle((2, 14, 29, 28), fill=GOLD)
    draw.rectangle((4, 16, 27, 17), fill=YELLOW)


def draw_settings(draw):
    """Draw a settings cog."""
    draw.ellipse((4, 4, 27, 27), fill=SILVER)

    draw.rectangle((12, 0, 19, 31), fill=SILVER)
    draw.rectangle((0, 12, 31, 19), fill=SILVER)

    draw.polygon(
        [(3, 7), (7, 3), (28, 24), (24, 28)],
        fill=SILVER,
    )

    draw.polygon(
        [(24, 3), (28, 7), (7, 28), (3, 24)],
        fill=SILVER,
    )

    draw.ellipse((8, 8, 23, 23), fill=DARK_GREY)
    draw.ellipse((11, 11, 20, 20), fill=NAVY)


def draw_shutdown(draw):
    """Draw a power symbol."""
    draw.arc(
        (4, 6, 27, 29),
        start=0,
        end=360,
        fill=CORAL,
        width=4,
    )

    draw.rectangle((12, 0, 19, 16), fill=(0, 0, 0, 0))
    draw.rectangle((14, 1, 17, 15), fill=CORAL)


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)

    icons = {
        "hi_fi": draw_hifi,
        "cinema": draw_cinema,
        "arcade": draw_arcade,
        "writing": draw_writing,
        "diary": draw_diary,
        "recorder": draw_recorder,
        "time_capsule": draw_capsule,
        "library": draw_library,
        "internet": draw_internet,
        "files": draw_files,
        "settings": draw_settings,
        "shutdown": draw_shutdown,
    }

    for name, draw_function in icons.items():
        create_icon(name, draw_function)
        print(f"Created {name}.png")

    print(f"\nGenerated {len(icons)} icons.")


if __name__ == "__main__":
    main()
