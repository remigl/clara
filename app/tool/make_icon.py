"""Logo de Clara : formes artistiques (papiers découpés), uniquement #f9d8ff, #e4c6ff, #d2b5ff.

Génère app/icon/*.png : icône complète (anciens lanceurs, store) et premier plan transparent
de l'icône adaptative Android (fond uni #f9d8ff). Lancer : python3 app/tool/make_icon.py
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

LIGHT, MID, DEEP = (0xF9, 0xD8, 0xFF), (0xE4, 0xC6, 0xFF), (0xD2, 0xB5, 0xFF)
OUT = Path(__file__).resolve().parents[1] / "icon"
S = 4096  # dessin en grand puis réduction (bords lisses)


def shapes(d: ImageDraw.ImageDraw, size: int, scale: float = 1.0) -> None:
    """Quatre tuiles façon Bauhaus (quart de disque, disque, demi-disque, arche) sur un carré de côté size ;
    scale < 1 resserre au centre (zone sûre de l'icône adaptative)."""
    c = size / 2

    def P(x, y):  # coordonnées 0..1 -> pixels, resserrées autour du centre
        return (c + (x - 0.5) * size * scale, c + (y - 0.5) * size * scale)

    def R(v):
        return v * size * scale

    m, g = 0.17, 0.04          # marge extérieure, espace entre tuiles
    k = (1 - 2 * m - g) / 2    # côté d'une tuile
    x0, x1 = m, m + k + g
    y0, y1 = m, m + k + g

    def box(x, y):
        (ax, ay), (bx, by) = P(x, y), P(x + k, y + k)
        return ax, ay, bx, by

    # haut gauche : quart de disque (pivot en bas à droite de la tuile)
    ax, ay, bx, by = box(x0, y0)
    d.pieslice([ax, ay, bx + (bx - ax), by + (by - ay)], 180, 270, fill=DEEP)
    # haut droite : disque
    ax, ay, bx, by = box(x1, y0)
    d.ellipse([ax, ay, bx, by], fill=MID)
    # bas gauche : arche (fenêtre de musée)
    ax, ay, bx, by = box(x0, y1)
    w = bx - ax
    d.rectangle([ax, ay + w / 2, bx, by], fill=MID)
    d.pieslice([ax, ay, bx, ay + w], 180, 360, fill=MID)
    # bas droite : deux demi-disques qui se touchent
    ax, ay, bx, by = box(x1, y1)
    w = bx - ax
    d.pieslice([ax - w / 2, ay, ax + w / 2, by], 270, 90, fill=DEEP)
    d.pieslice([bx - w / 2, ay, bx + w / 2, by], 90, 270, fill=MID)


def render(bg: bool, scale: float, rounded: bool = False) -> Image.Image:
    im = Image.new("RGBA", (S, S), (*LIGHT, 255) if bg else (0, 0, 0, 0))
    shapes(ImageDraw.Draw(im), S, scale)
    if rounded:
        mask = Image.new("L", (S, S), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, S, S], radius=int(S * 0.22), fill=255)
        im.putalpha(mask)
    return im


def main() -> None:
    OUT.mkdir(exist_ok=True)
    full = render(True, 1.0)
    full.resize((1024, 1024), Image.LANCZOS).convert("RGB").save(OUT / "clara-1024.png")
    rounded = render(True, 1.0, rounded=True)
    for name, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        rounded.resize((px, px), Image.LANCZOS).save(OUT / f"ic_launcher-{name}.png")
    fg = render(False, 0.95)  # formes dans les 66 % centraux (zone visible de l'icône adaptative)
    for name, px in {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}.items():
        fg.resize((px, px), Image.LANCZOS).save(OUT / f"ic_launcher_foreground-{name}.png")


if __name__ == "__main__":
    main()
