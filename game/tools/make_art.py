import os
import struct
import zlib

SPRITES_DIR = os.path.join("game", "assets", "sprites")
os.makedirs(SPRITES_DIR, exist_ok=True)


def write_png(path: str, width: int, height: int, pixels: list[tuple[int, int, int, int]]) -> None:
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        for x in range(width):
            r, g, b, a = pixels[y * width + x]
            raw.extend((r, g, b, a))

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    idat = zlib.compress(bytes(raw), 9)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def make_rect_sprite(w: int, h: int, fill: tuple[int, int, int, int], eye: tuple[int, int, int, int]) -> list[tuple[int, int, int, int]]:
    px = [(0, 0, 0, 0)] * (w * h)
    for y in range(2, h - 1):
        for x in range(2, w - 2):
            px[y * w + x] = fill
    if w >= 16 and h >= 16:
        px[6 * w + 5] = eye
        px[6 * w + (w - 6)] = eye
    return px


def main() -> None:
    write_png(os.path.join(SPRITES_DIR, "player.png"), 32, 32, make_rect_sprite(32, 32, (90, 210, 140, 255), (255, 255, 240, 255)))

    tiles = [(0, 0, 0, 0)] * (64 * 16)
    palettes = [
        (42, 110, 62, 255),   # grove green
        (46, 86, 138, 255),   # cave blue
        (168, 112, 46, 255),  # canopy amber
        (122, 54, 144, 255),  # heart violet
    ]
    for idx, col in enumerate(palettes):
        for y in range(16):
            for x in range(16):
                tiles[y * 64 + (idx * 16 + x)] = col
    write_png(os.path.join(SPRITES_DIR, "tileset.png"), 64, 16, tiles)

    actor_colors = {
        "qovoq": (180, 110, 50, 255),
        "ninachi": (120, 200, 220, 255),
        "ildiz_tish": (130, 95, 70, 255),
        "spor": (130, 190, 80, 255),
        "shoxchi": (190, 140, 70, 255),
        "barg": (95, 175, 90, 255),
        "qoriqchi": (160, 170, 190, 255),
        "aks_soya": (140, 80, 180, 255),
        "root_warden": (85, 145, 75, 255),
        "echo": (90, 140, 210, 255),
        "branch_king": (200, 145, 60, 255),
        "forest_heart": (185, 70, 195, 255),
    }
    for aid, col in actor_colors.items():
        write_png(os.path.join(SPRITES_DIR, f"{aid}.png"), 16, 16, make_rect_sprite(16, 16, col, (255, 240, 200, 255)))


if __name__ == "__main__":
    main()
