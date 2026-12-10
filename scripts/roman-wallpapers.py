"""Build the Roman Space Telescope wallpapers in wallpaper/.

Downloads the needed deep-zoom tiles of each release image from STScI,
crops a 16:9 region (chosen to avoid black mosaic edges), scales it to
3840x2160 and adds a small subject label in the bottom-right corner.

Run from the repo root:  nix run .#roman-wallpapers [-- OUT_DIR [NAME...]]
Needs: Pillow, network access to stsci-opo.org, FONT (path to a .ttf).
"""
import concurrent.futures as cf
import io
import math
import os
import ssl
import sys
import urllib.request

from PIL import Image, ImageDraw, ImageFont

OUT_W, OUT_H = 3840, 2160
TILE = 256
CREDIT = "NASA Roman Space Telescope"

# name: (STScI id, full width, full height, tile format, crop, subject)
# crop = (x0, y0, x1, y1) as fractions; height is derived from width (16:9)
# and centered on (y0 + y1) / 2.
IMAGES = {
    "carina-nebula": ("01M8T3MQVVB82KNJ2RBHKEM0ND", 45680, 28406, "jpg",
                      (0.08, 0.10, 0.92, 0.86), "Carina Nebula"),
    "orion-nebula": ("01M8PTVR3M16AVNEX6S6D1HV45", 55320, 57844, "jpg",
                     (0.05, 0.20, 0.95, 0.685), "Orion Nebula"),
    "milky-way-core": ("01M8S7KHFSSGZG3Y26GBBRKDS8", 97501, 107819, "jpg",
                       (0.10, 0.30, 0.90, 0.707), "Milky Way Core"),
    "large-magellanic-cloud": ("01M84PD57MCHYM3B4JF4878WPS", 52205, 31171, "jpg",
                               (0.17, 0.189, 0.83, 0.811),
                               "Large Magellanic Cloud"),
    "fornax-a": ("01M89HW1PJ88FH3T7X9EATNR95", 30237, 19976, "png",
                 (0.07, 0.15, 0.85, 0.81), "Fornax A and NGC 1317"),
    "abell-3128": ("01M8G3A09A2C9YBP30DJNDAQNK", 31000, 21000, "jpg",
                   (0.12, 0.20, 0.88, 0.85), "Galaxy Cluster Abell 3128"),
}

CTX = ssl.create_default_context()  # honours SSL_CERT_FILE


def fetch(url):
    err = None
    for _ in range(4):
        try:
            with urllib.request.urlopen(url, context=CTX, timeout=60) as r:
                return r.read()
        except Exception as e:  # retry transient network errors
            err = e
    raise err


def render(sid, width, height, fmt, crop):
    x0, y0, x1, y1 = crop
    cw = (x1 - x0) * width
    ch = cw * OUT_H / OUT_W
    px0 = x0 * width
    py0 = (y0 + y1) / 2 * height - ch / 2
    max_level = math.ceil(math.log2(max(width, height)))
    level = next(lv for lv in range(max_level + 1)
                 if cw * 2 ** (lv - max_level) >= OUT_W)
    s = 2 ** (level - max_level)
    ax0, ay0 = px0 * s, py0 * s
    ax1, ay1 = (px0 + cw) * s, (py0 + ch) * s
    c0, c1 = int(ax0 // TILE), int(ax1 // TILE)
    r0, r1 = int(ay0 // TILE), int(ay1 // TILE)
    canvas = Image.new("RGB", ((c1 - c0 + 1) * TILE + 2,
                               (r1 - r0 + 1) * TILE + 2))
    base = f"https://stsci-opo.org/STScI-{sid}/manifest_files/{level}"

    def tile(cr):
        c, r = cr
        data = fetch(f"{base}/{c}_{r}.{fmt}")
        return c, r, Image.open(io.BytesIO(data)).convert("RGB")

    cells = [(c, r) for c in range(c0, c1 + 1) for r in range(r0, r1 + 1)]
    with cf.ThreadPoolExecutor(12) as ex:
        for c, r, t in ex.map(tile, cells):
            # Tiles overlap their neighbours by 1 px on the left/top
            ox = c * TILE - (1 if c > 0 else 0) - c0 * TILE + 1
            oy = r * TILE - (1 if r > 0 else 0) - r0 * TILE + 1
            canvas.paste(t, (ox, oy))
    bx, by = ax0 - c0 * TILE + 1, ay0 - r0 * TILE + 1
    box = (round(bx), round(by),
           round(bx + ax1 - ax0), round(by + ay1 - ay0))
    return canvas.crop(box).resize((OUT_W, OUT_H), Image.LANCZOS)


def label(img, subject, font_path):
    """Small text bottom-right, kept clear of a bottom i3 bar."""
    text = f"{subject}  ·  {CREDIT}"
    font = ImageFont.truetype(font_path, 30)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    left, top, right, bottom = draw.textbbox((0, 0), text, font=font)
    x = OUT_W - 64 - (right - left)
    y = OUT_H - 120 - (bottom - top)
    draw.text((x + 2, y + 2), text, font=font, fill=(0, 0, 0, 160))
    draw.text((x, y), text, font=font, fill=(255, 255, 255, 200))
    return Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB")


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else "wallpaper"
    names = sys.argv[2:] or list(IMAGES)
    font_path = os.environ["FONT"]
    for name in names:
        sid, width, height, fmt, crop, subject = IMAGES[name]
        img = label(render(sid, width, height, fmt, crop), subject, font_path)
        out = os.path.join(out_dir, f"roman-{name}.jpg")
        img.save(out, quality=88, optimize=True, progressive=True)
        print(out)


if __name__ == "__main__":
    main()
