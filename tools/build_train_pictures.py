"""Builds the island map's train (C-62 and its four frames) and the Pattern Train icon (C-08) from the
game's own train pieces (L-40c engine, L-41c wagon, L-45 wheel), so all three trains match.
Needs Pillow. Run after changing a piece, then reimport:  python3 tools/build_train_pictures.py ."""
import os, sys
from PIL import Image

ART = os.path.join(sys.argv[1], "assets/art")
SCALE = 2  # drawn this much bigger, then shrunk: smooth edges


def piece(name):
    return Image.open(os.path.join(ART, name + ".png")).convert("RGBA")


ENGINE, WAGON, WHEEL = piece("patterns/L-40c_locomotive"), piece("patterns/L-41c_wagon"), piece("patterns/L-45_train_wheel")
# Wheels in the piece's pixels: centre x, centre y, radius (the same numbers as in train_view.gd).
ENGINE_WHEELS, WAGON_WHEELS = [(377.5, 710, 146), (826.5, 676, 180)], [(355.5, 542, 104), (790.5, 542, 104)]


def with_wheels(image, wheels, degrees):
    out = image.copy()
    for x, y, r in wheels:
        wheel = WHEEL.rotate(degrees, Image.BICUBIC).resize((round(r * 2), round(r * 2)), Image.LANCZOS)
        out.alpha_composite(wheel, (round(x - r), round(y - r)))
    return out.crop(out.getchannel("A").point(lambda a: 255 * (a > 40)).getbbox())


def train(width, degrees, cargo=None):
    """An engine and one wagon, `width` wide, standing on the bottom of the picture."""
    unit = width / 2.28
    engine, wagon = with_wheels(ENGINE, ENGINE_WHEELS, degrees), with_wheels(WAGON, WAGON_WHEELS, degrees)
    engine = engine.resize((round(unit * 1.25), round(unit * 1.25 * engine.height / engine.width)), Image.LANCZOS)
    wagon = wagon.resize((round(unit * 1.06), round(unit * 1.06 * wagon.height / wagon.width)), Image.LANCZOS)
    out = Image.new("RGBA", (round(width), engine.height))
    left = out.width - wagon.width
    if cargo is not None:
        load = piece(cargo)
        load = load.crop(load.getbbox()).resize((round(unit * 0.68), round(unit * 0.68)), Image.LANCZOS)
        out.alpha_composite(load, (left + (wagon.width - load.width) // 2, out.height - wagon.height - round(load.height * 0.74)))
    out.alpha_composite(wagon, (left, out.height - wagon.height))
    out.alpha_composite(engine, (0, 0))
    return out


def save(name, size, width, bottom, degrees=0, cargo=None):
    canvas = Image.new("RGBA", (size[0] * SCALE, size[1] * SCALE))
    picture = train(width * SCALE, degrees, cargo)
    canvas.alpha_composite(picture, ((canvas.width - picture.width) // 2, bottom * SCALE - picture.height))
    canvas.resize(size, Image.LANCZOS).save(os.path.join(ART, name + ".png"), optimize=True)


save("menu/C-62_map_train", (1280, 640), 1168, 568)
for frame in range(4):  # the wheel looks the same after a quarter turn; the engine faces left
    save("menu/C-62_map_train_f%d" % (frame + 1), (640, 320), 584, 284, degrees=22.5 * frame)
save("menu/C-08_patterns_train", (1254, 1254), 1200, 880, cargo="sorting/G-K-yellow-star")
