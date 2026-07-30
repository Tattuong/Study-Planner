"""Generate Study Planner app icon — polished, square 1024x1024, no rounded canvas."""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
ROOT = Path(__file__).resolve().parents[1]
LOGO = ROOT / "assets" / "logo.png"

BLUE_TOP = (25, 118, 210)
BLUE_MID = (66, 165, 245)
BLUE_LIGHT = (144, 202, 249)
MINT = (128, 203, 196)
YELLOW = (255, 213, 79)
YELLOW_BRIGHT = (255, 235, 59)
WHITE = (255, 255, 255)
CREAM = (255, 252, 245)
INK_SOFT = (84, 110, 122)
CHECK_GREEN = (102, 187, 106)


def _lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def _lerp_color(c1: tuple[int, int, int], c2: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return (
        int(_lerp(c1[0], c2[0], t)),
        int(_lerp(c1[1], c2[1], t)),
        int(_lerp(c1[2], c2[2], t)),
    )


def _gradient_bg() -> Image.Image:
    img = Image.new("RGB", (SIZE, SIZE))
    px = img.load()
    for y in range(SIZE):
        t = y / (SIZE - 1)
        row = _lerp_color(BLUE_TOP, BLUE_MID, t * 0.55)
        row = _lerp_color(row, MINT, max(0, (t - 0.45) / 0.55))
        for x in range(SIZE):
            tx = x / (SIZE - 1)
            px[x, y] = _lerp_color(row, BLUE_LIGHT, tx * 0.18)
    return img


def _radial_glow(base: Image.Image, cx: int, cy: int, radius: int, color: tuple[int, int, int], alpha: float) -> None:
    overlay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    for i in range(40, 0, -1):
        r = radius * i / 40
        a = int(255 * alpha * (i / 40) ** 2)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*color, a))
    composited = Image.alpha_composite(base.convert("RGBA"), overlay)
    base.paste(composited.convert("RGB"))


def _card_shadow() -> Image.Image:
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    draw.rounded_rectangle([248, 292, 776, 832], radius=52, fill=(0, 0, 0, 75))
    return layer.filter(ImageFilter.GaussianBlur(22))


def _draw_check(draw: ImageDraw.ImageDraw, cx: int, cy: int, size: int, color, width: int = 14) -> None:
    draw.line(
        [(cx - size * 0.35, cy), (cx - size * 0.05, cy + size * 0.28), (cx + size * 0.38, cy - size * 0.32)],
        fill=color,
        width=width,
        joint="curve",
    )


def _draw_planner_card(draw: ImageDraw.ImageDraw) -> None:
    draw.rounded_rectangle([230, 250, 794, 810], radius=56, fill=CREAM)
    draw.rounded_rectangle([230, 250, 794, 340], radius=56, fill=WHITE)
    draw.rectangle([230, 300, 794, 340], fill=WHITE)

    for i, cx in enumerate((290, 340, 390)):
        c = YELLOW_BRIGHT if i == 1 else BLUE_LIGHT
        draw.ellipse([cx - 16, 278, cx + 16, 310], fill=c)

    draw.rounded_rectangle([700, 220, 790, 290], radius=22, fill=YELLOW)
    draw.polygon([(730, 220), (760, 200), (790, 220)], fill=YELLOW)

    left, right = 280, 744
    y0, gap = 390, 92
    for i, (checked, line_w) in enumerate([(True, 0.82), (True, 0.66), (False, 0.50), (False, 0.34)]):
        y = y0 + i * gap
        box = [left, y, left + 52, y + 52]
        if checked:
            draw.rounded_rectangle(box, radius=14, fill=CHECK_GREEN)
            _draw_check(draw, left + 26, y + 28, 36, WHITE, width=12)
        else:
            draw.rounded_rectangle(box, radius=14, fill=WHITE, outline=(210, 220, 228), width=3)

        line_y = y + 26
        line_x2 = left + 80 + int((right - left - 140) * line_w)
        draw.rounded_rectangle(
            [left + 80, line_y - 10, line_x2, line_y + 10],
            radius=8,
            fill=(197, 225, 248) if checked else (225, 232, 237),
        )

    px, py = 680, 690
    draw.polygon([(px, py + 110), (px + 28, py + 82), (px + 110, py), (px + 82, py + 28)], fill=YELLOW)
    draw.polygon([(px + 82, py + 28), (px + 110, py), (px + 128, py + 18), (px + 100, py + 46)], fill=(255, 183, 77))
    draw.rectangle([px + 4, py + 86, px + 32, py + 114], fill=INK_SOFT)


def _draw_ring_accent(draw: ImageDraw.ImageDraw) -> None:
    draw.arc([130, 130, 310, 310], start=300, end=120, fill=YELLOW_BRIGHT, width=22)
    draw.ellipse([198, 198, 242, 242], fill=WHITE)


def main() -> None:
    LOGO.parent.mkdir(parents=True, exist_ok=True)

    canvas = _gradient_bg().convert("RGBA")
    _radial_glow(canvas, 820, 180, 280, WHITE, 0.22)
    _radial_glow(canvas, 180, 860, 320, MINT, 0.18)

    canvas = Image.alpha_composite(canvas, _card_shadow())

    draw = ImageDraw.Draw(canvas)
    _draw_planner_card(draw)
    _draw_ring_accent(draw)

    for sx, sy, sr in [(860, 760, 6), (890, 790, 4), (830, 810, 5)]:
        draw.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=(*YELLOW_BRIGHT, 220))

    canvas.convert("RGB").save(LOGO, format="PNG", optimize=True)
    print(f"Saved {LOGO} ({SIZE}x{SIZE})")


if __name__ == "__main__":
    main()
