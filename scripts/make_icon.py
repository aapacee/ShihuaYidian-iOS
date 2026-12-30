"""Generate the 1024x1024 AppIcon.png using only the Python standard library.

The binary PNG is intentionally not committed; GitHub Actions runs this script
before XcodeGen so the asset catalog always has a valid app icon.
"""
import struct
import zlib
from pathlib import Path

W = H = 1024
root = Path(__file__).resolve().parent.parent
out = root / "ShihuaYidian" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
out.parent.mkdir(parents=True, exist_ok=True)


def lerp(a, b, t):
    return a + (b - a) * t


def in_poly(x, y, pts):
    inside = False
    j = len(pts) - 1
    for i in range(len(pts)):
        xi, yi = pts[i]
        xj, yj = pts[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


bolt = [(0.575, 0.155), (0.335, 0.545), (0.485, 0.545), (0.415, 0.855),
        (0.700, 0.435), (0.540, 0.435), (0.635, 0.155)]
bolt = [(x * W, y * H) for x, y in bolt]

rows = bytearray()
for y in range(H):
    row = bytearray(b"\x00")  # PNG filter type 0
    fy = y / H
    for x in range(W):
        fx = x / W
        t = min(1.0, max(0.0, 0.35 * fx + 0.65 * fy))
        r, g, b = lerp(4, 12, t), lerp(72, 138, t), lerp(150, 214, t)
        d = ((fx - 0.86) ** 2 + (fy - 0.12) ** 2) ** 0.5
        glow = max(0.0, 1.0 - d / 0.46) ** 2 * 0.55
        r, g, b = lerp(r, 226, glow), lerp(g, 40, glow), lerp(b, 52, glow)
        ring = ((fx - 0.50) ** 2 + (fy - 0.50) ** 2) ** 0.5
        if 0.395 < ring < 0.408:
            r, g, b = 255, 255, 255
        if in_poly(x, y, bolt):
            r, g, b = 255, 255, 255
        row += bytes((int(r), int(g), int(b)))
    rows += row


def chunk(tag, data):
    return (struct.pack(">I", len(data)) + tag + data +
            struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))


png = (b"\x89PNG\r\n\x1a\n" +
       chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)) +
       chunk(b"IDAT", zlib.compress(bytes(rows), 9)) +
       chunk(b"IEND", b""))
out.write_bytes(png)
print(f"wrote {out} ({len(png)} bytes)")
