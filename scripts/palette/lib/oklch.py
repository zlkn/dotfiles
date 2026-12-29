import math

from palettes import Palette

from .deltae import linear
from .roles import rows
from .wcag import contrast, paint

type Vector = tuple[float, float, float]

MIN_DISTANCE = 6.0


def oklab(color: str) -> Vector:
    r, g, b = linear(color)
    l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l, m, s = (math.cbrt(x) for x in (l, m, s))
    lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    b = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return lightness, a, b


def oklch(color: str) -> Vector:
    lightness, a, b = oklab(color)
    return lightness, math.hypot(a, b), math.degrees(math.atan2(b, a)) % 360


def distance(c1: str, c2: str) -> float:
    return 100 * math.dist(oklab(c1), oklab(c2))


def short(name: str) -> str:
    return name.removeprefix("ansi_").replace("bright_", "br_")


def report(variant: str, palette: Palette) -> None:
    bg = palette["background"]
    colors = [(short(name), color) for name, color, _ in rows(palette)]
    header = "".join(paint(f"{name:>9}", color, bg) for name, color in colors)

    print(f"{variant} (background {bg})")
    print(f"  {'color':<18}  {'L':>4}  {'C':>4}  {'H':>3}  {'ratio':>5} {header}")
    for name, color in colors:
        lightness, chroma, hue = oklch(color)
        cells = ""
        for other, other_color in colors:
            if other == name:
                cells += f"{'·':>8} "
                continue
            de = distance(color, other_color)
            cells += f"{de:8.1f}{'*' if de < MIN_DISTANCE else ' '}"
        sample = paint(f" {name:<8} {color} ", color, bg)
        print(
            f"  {sample}  {100 * lightness:4.1f}  {100 * chroma:4.1f}  {hue:3.0f}"
            f"  {contrast(color, bg):5.2f} {cells.rstrip()}"
        )
    print(f"  distances: OKLab ΔE x100, * < {MIN_DISTANCE:g}")
    print()
