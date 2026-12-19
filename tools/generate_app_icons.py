"""Build the game's 16x16 pixel-art launcher icons without external packages."""

from pathlib import Path
import struct
import zlib


ROOT = Path(__file__).resolve().parents[1]
PALETTE = {
    "sky": (24, 38, 52, 255),
    "star": (239, 220, 157, 255),
    "moon": (62, 111, 112, 255),
    "outline": (18, 27, 33, 255),
    "steel": (91, 116, 111, 255),
    "light": (161, 176, 143, 255),
    "copper": (205, 91, 57, 255),
    "gold": (237, 185, 91, 255),
    "grass": (68, 129, 75, 255),
    "leaf": (122, 169, 88, 255),
    "soil": (51, 64, 54, 255),
    "clear": (0, 0, 0, 0),
}


def canvas(fill: str) -> list[list[str]]:
    return [[fill for _ in range(16)] for _ in range(16)]


def rect(pixels: list[list[str]], x: int, y: int, width: int, height: int, color: str) -> None:
    for row in range(max(0, y), min(16, y + height)):
        for column in range(max(0, x), min(16, x + width)):
            pixels[row][column] = color


def draw_factory(pixels: list[list[str]]) -> None:
    for x, y in [(2, 2), (13, 2), (1, 6), (14, 8), (4, 12)]:
        pixels[y][x] = "star"
    pixels[3][12] = "moon"
    pixels[4][13] = "moon"
    pixels[5][12] = "moon"
    pixels[4][3] = "gold"
    pixels[3][10] = "copper"
    rect(pixels, 3, 4, 3, 5, "outline")
    rect(pixels, 4, 5, 1, 3, "copper")
    rect(pixels, 10, 3, 3, 6, "outline")
    rect(pixels, 11, 4, 1, 4, "steel")
    rect(pixels, 2, 7, 12, 2, "outline")
    rect(pixels, 3, 8, 10, 5, "steel")
    rect(pixels, 4, 9, 8, 3, "light")
    rect(pixels, 5, 9, 2, 2, "outline")
    rect(pixels, 9, 9, 2, 2, "outline")
    rect(pixels, 5, 10, 1, 1, "gold")
    rect(pixels, 9, 10, 1, 1, "gold")
    rect(pixels, 7, 11, 2, 2, "copper")
    rect(pixels, 1, 13, 14, 1, "grass")
    rect(pixels, 2, 14, 12, 1, "leaf")
    rect(pixels, 1, 15, 14, 1, "soil")


def chunk(kind: bytes, data: bytes) -> bytes:
    body = kind + data
    return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)


def save_png(path: Path, pixels: list[list[str]], size: int) -> None:
    scale = size // 16
    raw = bytearray()
    for y in range(size):
        raw.append(0)
        for x in range(size):
            raw.extend(PALETTE[pixels[y // scale][x // scale]])
    header = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.write_bytes(png)


def main() -> None:
    assets = ROOT / "assets"
    assets.mkdir(exist_ok=True)
    main_icon = canvas("sky")
    draw_factory(main_icon)
    foreground = canvas("clear")
    draw_factory(foreground)
    background = canvas("sky")
    for name, pixels, size in [
        ("aifactory_icon_256.png", main_icon, 256),
        ("aifactory_icon_192.png", main_icon, 192),
        ("aifactory_icon_foreground_432.png", foreground, 432),
        ("aifactory_icon_background_432.png", background, 432),
    ]:
        save_png(assets / name, pixels, size)


if __name__ == "__main__":
    main()
