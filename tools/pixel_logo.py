"""Wappi's brand art in pixel art: a portal with a W, and a pixel wordmark.
Run from the repository root: python tools/pixel_logo.py
Writes the six branded textures in Wappi/Media and PNGs in brand/."""
import math
import os
import random

from PIL import Image

MEDIA = "Wappi/Media"

INK = (22, 14, 40, 255)
PORTAL = [(58, 26, 112, 255), (108, 48, 190, 255), (168, 92, 232, 255), (228, 160, 252, 255)]
GOLD, GOLD_DARK = (250, 200, 72, 255), (172, 112, 32, 255)
WHITE, NIGHT = (255, 255, 255, 255), (16, 12, 32, 255)

FONT = {
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "I": ["###", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    " ": ["..", "..", "..", "..", "..", "..", ".."],
}


def word(text, fill, shadow=None):
    """The word at one pixel per font dot, with an optional 1 px drop shadow."""
    width = sum(len(FONT[c][0]) + 1 for c in text) - 1
    img = Image.new("RGBA", (width + 1, 8))
    for dx, colour in ([(1, shadow)] if shadow else []) + [(0, fill)]:
        x = 0
        for c in text:
            for y, row in enumerate(FONT[c]):
                for i, dot in enumerate(row):
                    if dot == "#":
                        img.putpixel((x + i + dx, y + dx), colour)
            x += len(FONT[c][0]) + 1
    return img


def portal(n=32):
    """The mark: a three-armed swirl in a gold ring, a white W in the middle."""
    img = Image.new("RGBA", (n, n))
    c = (n - 1) / 2
    for y in range(n):
        for x in range(n):
            r = math.hypot(x - c, y - c)
            if r > n / 2:
                continue
            if r > n / 2 - 1:
                img.putpixel((x, y), INK)
            elif r > n / 2 - 3:
                img.putpixel((x, y), GOLD if (x - c) + (y - c) < 0 else GOLD_DARK)
            else:
                swirl = math.sin(3 * math.atan2(y - c, x - c) + r * 0.62)
                img.putpixel((x, y), PORTAL[min(3, int((swirl + 1) * 2))])
    w = word("W", WHITE)
    big = Image.new("RGBA", (w.width * 2, w.height * 2))
    big.alpha_composite(word("W", INK).resize(big.size, Image.NEAREST))
    at = ((n - 10) // 2, (n - 14) // 2)
    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1), (1, 1)):
        img.alpha_composite(big, (at[0] + dx, at[1] + dy))
    img.alpha_composite(w.resize(big.size, Image.NEAREST), at)
    return img


def place(canvas, art, scale, cx, cy):
    art = art.resize((art.width * scale, art.height * scale), Image.NEAREST)
    canvas.alpha_composite(art, (cx - art.width // 2, cy - art.height // 2))


def badge():
    """64x64: the mark over the name, on a night tile with a gold edge."""
    img = Image.new("RGBA", (64, 64), NIGHT)
    for i in range(64):
        for p in ((i, 0), (i, 63), (0, i), (63, i)):
            img.putpixel(p, GOLD_DARK)
    place(img, portal(), 1, 32, 24)
    place(img, word("WAPPI", GOLD, INK), 2, 32, 51)
    return img


def header():
    """128x64 scene: stars, the mark and the name."""
    img = Image.new("RGBA", (128, 64), NIGHT)
    rng = random.Random(7)
    for _ in range(90):
        img.putpixel((rng.randrange(128), rng.randrange(64)), PORTAL[rng.randrange(1, 4)])
    place(img, portal(), 1, 64, 22)
    place(img, word("WAPPI", GOLD, INK), 2, 64, 50)
    return img


def eats_sign():
    img = Image.new("RGBA", (64, 32))
    place(img, word("WAPPI", GOLD, INK), 1, 32, 10)
    place(img, word("EATS", WHITE, INK), 1, 32, 22)
    return img


def wordmark():
    img = Image.new("RGBA", (64, 16))
    w = word("WAPPI", WHITE)
    img.alpha_composite(w, (1, 4))
    return img


def save(art, path, scale):
    art = art.resize((art.width * scale, art.height * scale), Image.NEAREST)
    if path.endswith(".tga"):
        art.save(path, compression=None, orientation=-1)
    else:
        art.save(path)


if __name__ == "__main__":
    os.makedirs("brand", exist_ok=True)
    for name, art, scale in (("icon", portal(), 2), ("crest", portal(), 4), ("badge", badge(), 8),
                             ("header", header(), 8), ("eats_sign", eats_sign(), 4), ("wordmark", wordmark(), 4)):
        save(art, "%s/%s.tga" % (MEDIA, name), scale)
    save(portal(), "brand/wappi-icon.png", 16)
    save(badge(), "brand/wappi-badge.png", 8)
    save(header(), "brand/wappi-wide.png", 10)
