"""Bakes the round icon buttons (I-04 yes, I-05 no, I-06 help, I-07 home) in the flat style of the
pills (BigButton.skin): a solid disc with a darker lip along the bottom and a soft shadow, with the
old icon's picture (glyph / house) cut out and set in the middle of the face.
The old icons it cuts from are in assets/art/_alternates/old_buttons/.

Run: python3 tools/bake_buttons.py   (needs Pillow, numpy, scipy)
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent / "assets" / "art"
SRC = ROOT / "_alternates" / "old_buttons"
UI = ROOT / "ui"


def load(path: Path) -> np.ndarray:
    return np.asarray(Image.open(path).convert("RGBA")).astype(np.float32) / 255.0


def save(arr: np.ndarray, path: Path) -> None:
    Image.fromarray((np.clip(arr, 0, 1) * 255 + 0.5).astype(np.uint8)).save(path, optimize=True)


def lum(a: np.ndarray) -> np.ndarray:
    return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def crop(a: np.ndarray) -> np.ndarray:
    ys, xs = np.nonzero(a[..., 3] > 0.03)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def over(dst: np.ndarray, src: np.ndarray) -> np.ndarray:
    sa = src[..., 3:4]
    da = dst[..., 3:4]
    oa = sa + da * (1 - sa)
    rgb = (src[..., :3] * sa + dst[..., :3] * da * (1 - sa)) / np.maximum(oa, 1e-6)
    return np.concatenate([rgb, oa], axis=-1)


def resize(a: np.ndarray, size: tuple[int, int]) -> np.ndarray:
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.resize(size, Image.LANCZOS)).astype(np.float32) / 255.0


def glyph_from(icon: np.ndarray, keep: np.ndarray) -> np.ndarray:
    """The icon's picture where `keep` (0..1) is, softened at the edge, cropped."""
    alpha = np.asarray(Image.fromarray((keep * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))) / 255.0
    out = icon.copy()
    out[..., 3] = alpha * icon[..., 3]
    return crop(out)


def inner_disc(a: np.ndarray, frac: float) -> np.ndarray:
    h, w = a.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    return ((xx - w / 2) ** 2 + (yy - h / 2) ** 2) < (min(h, w) * frac) ** 2


def sat(a: np.ndarray) -> np.ndarray:
    mx = a[..., :3].max(-1)
    mn = a[..., :3].min(-1)
    return (mx - mn) / np.maximum(mx, 1e-6)


def cut_help(icon: np.ndarray) -> np.ndarray:
    # The blue "?" on a white disc: keep what is coloured.
    keep = np.clip((sat(icon) - 0.15) / 0.2, 0, 1) * inner_disc(icon, 0.4)
    return glyph_from(icon, keep)


def cut_white_glyph(icon: np.ndarray) -> np.ndarray:
    # The white tick / cross on a coloured disc: keep what is pale.
    keep = np.clip((0.35 - sat(icon)) / 0.2, 0, 1) * np.clip((lum(icon) - 0.55) / 0.15, 0, 1)
    keep *= inner_disc(icon, 0.36)
    return glyph_from(icon, keep)


def cut_house(icon: np.ndarray) -> np.ndarray:
    # The house on a white disc: drop the white that touches the disc's edge (flood fill).
    white = (lum(icon) > 0.82) & (sat(icon) < 0.09)
    region = white | ~inner_disc(icon, 0.42)
    labels, _ = ndimage.label(region)
    edge = np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))
    background = np.isin(labels, edge[edge > 0])
    return glyph_from(icon, (~background).astype(np.float32))


def flat_disc(color, side: int) -> tuple[np.ndarray, int]:
    """The flat disc on a square canvas `side` across, and the y of its face's centre."""
    ss = 2  # drawn twice as big, then shrunk: smooth edges
    n = side * ss
    r = int(n * 0.44)
    lip = int(n * 0.045)
    cx, cy = n // 2, n // 2 - lip // 2
    c = tuple(color)
    dark = tuple(int(v * 0.68) for v in color)
    shadow = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse((cx - r, cy - r + lip + n * 0.012, cx + r, cy + r + lip + n * 0.012), fill=(0, 12, 38, 60))
    shadow = shadow.filter(ImageFilter.GaussianBlur(n * 0.012))
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.alpha_composite(shadow)
    d = ImageDraw.Draw(im)
    d.ellipse((cx - r, cy - r + lip, cx + r, cy + r + lip), fill=dark + (255,))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=c + (255,))
    im = im.resize((side, side), Image.LANCZOS)
    return np.asarray(im).astype(np.float32) / 255.0, cy // ss


def round_icon(color, glyph: np.ndarray, glyph_frac: float, side: int = 768) -> np.ndarray:
    sq, cy = flat_disc(color, side)
    gh, gw = glyph.shape[:2]
    scale = side * glyph_frac / max(gh, gw)
    g = resize(glyph, (max(1, int(gw * scale)), max(1, int(gh * scale))))
    gh, gw = g.shape[:2]
    y0, x0 = cy - gh // 2, (side - gw) // 2
    layer = np.zeros_like(sq)
    layer[y0:y0 + gh, x0:x0 + gw] = g
    return over(sq, layer)


def main() -> None:
    icons = {
        "I-07_home": ((74, 122, 208), cut_house(load(SRC / "I-07_home.png")), 0.62),
        "I-06_help": ((250, 190, 50), cut_help(load(SRC / "I-06_help.png")), 0.48),
        "I-04_yes": ((70, 190, 90), cut_white_glyph(load(SRC / "I-04_yes.png")), 0.46),
        "I-05_no": ((232, 80, 80), cut_white_glyph(load(SRC / "I-05_no.png")), 0.42),
    }
    for name, (color, glyph, frac) in icons.items():
        save(round_icon(color, glyph, frac), UI / f"{name}.png")
    print("baked")


if __name__ == "__main__":
    main()
