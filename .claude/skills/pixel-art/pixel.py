"""Pixel-art helper for Clockwork Bullet Hell (used by the pixel-art skill).

Art is written as text grids, one character per pixel, using the palette keys below.
'.' is transparent. Import it from a throwaway script:

    import sys; sys.path.insert(0, ".claude/skills/pixel-art")
    from pixel import *
    frame = grid('''
    ..KK..
    .KYYK.
    ''')
    frame = outline(frame)              # adds the 1 px black outline around the shape
    save_sheet([[f0, f1, f2, f3], [w0, w1, w2, w3]], "clockwork-bullet-hell/assets/sprites/x.png")
    preview("clockwork-bullet-hell/assets/sprites/x.png", "/tmp/x_preview.png")  # look at it with Read

Only palette colours (assets/palette/palette.hex). Bullet reds/oranges/blues are reserved for bullets.
"""
from PIL import Image

# key -> hex, all from assets/palette/palette.hex
PALETTE = {
    "O": "000000",  # outline
    "c": "353432",  # charcoal / stone shadow
    "s": "72685c",  # stone
    "t": "636363",  # steel dark
    "T": "8f8f8f",  # steel
    "W": "ffffff",  # shine
    "p": "948061",  # plaster (added 12-17, stage 2 walls)
    "l": "a8936f",  # plaster light (added 12-17)
    "b": "341e11",  # dark wood / brass shadow
    "B": "4b2b18",
    "y": "ab793f",  # brass dark
    "Y": "d69a51",  # brass
    "Z": "d4a850",  # gold brass
    "L": "e2b886",  # brass light
    "w": "613d1f",  # wood
    "x": "84592c",
    "X": "945623",
    "f": "a2724c",  # floor
    "F": "b88256",
    "j": "563229",  # terracotta dark (added 12-17, stage 2 floor)
    "a": "6b3f31",  # terracotta (added 12-17)
    "A": "84523e",  # terracotta light (added 12-17)
    "d": "732f0c",  # brick / cloth dark
    "r": "894d1d",  # cloth
    "R": "b16425",  # cloth light
    "e": "3c4536",  # moss dark (added 12-17)
    "g": "596551",  # moss grey
    "h": "84917a",  # moss light (added 12-17)
    "S": "fab691",  # skin
    "k": "d88f72",  # skin shadow
    "I": "efe3c4",  # ivory
    "u": "2b2420",  # umber black
    "K": "1e1e23",  # iron black
    "G": "38383f",  # gunmetal
    "P": "a0988e",  # pewter
    "m": "3d2150",  # velvet dark (added 12-17)
    "V": "5a326e",  # velvet purple
    "n": "7d4a94",  # velvet light (added 12-17)
    "1": "14282a",  # teal deep (1-7 added 12-19, stage 3)
    "2": "26312f",  # teal slate, floor
    "3": "1f3d3d",  # teal dark
    "4": "2f5a57",  # teal
    "5": "5c8f86",  # teal light
    "6": "2f716b",  # water
    "7": "8fc2b4",  # water foam
}
RESERVED = {"b10000", "ff0000", "ff8400", "ffa94d", "2d74b1", "42a7ff", "4f42ff", "847bff", "a9a3ff"}


def _rgba(key):
    h = PALETTE[key]
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def grid(text, width=None):
    """Text grid -> RGBA image. Rows are stripped of indentation; short rows are padded."""
    rows = [r.strip() for r in text.strip("\n").splitlines() if r.strip()]
    w = width or max(len(r) for r in rows)
    im = Image.new("RGBA", (w, len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                im.putpixel((x, y), _rgba(ch))
    return im


def canvas(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def paste(dst, src, x, y):
    """Pastes src onto dst at (x, y), keeping dst pixels where src is transparent."""
    dst.alpha_composite(src, (x, y))
    return dst


def outline(im, colour="O"):
    """Adds a 1 px outline (4-neighbour) around every opaque pixel."""
    out = im.copy()
    c = _rgba(colour)
    for y in range(im.height):
        for x in range(im.width):
            if im.getpixel((x, y))[3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < im.width and 0 <= ny < im.height and im.getpixel((nx, ny))[3]:
                    out.putpixel((x, y), c)
                    break
    return out


def shift(im, dx, dy, box=None):
    """Moves the pixels inside box (x0, y0, x1, y1; default all) by dx, dy on a copy."""
    box = box or (0, 0, im.width, im.height)
    part = im.crop(box)
    out = im.copy()
    out.paste((0, 0, 0, 0), box)
    out.alpha_composite(part, (box[0] + dx, box[1] + dy))
    return out


def save_sheet(rows, path):
    """rows = list of animations, each a list of same-size frames. Row = animation, column = frame.
    Set the Sprite2D's hframes to the longest row and vframes to the number of rows."""
    fw, fh = rows[0][0].size
    cols = max(len(r) for r in rows)
    sheet = canvas(fw * cols, fh * len(rows))
    for j, r in enumerate(rows):
        for i, f in enumerate(r):
            sheet.alpha_composite(f, (i * fw, j * fh))
    check_palette(sheet)
    sheet.save(path)
    return sheet


def check_palette(im):
    bad = {"%02x%02x%02x" % p[:3] for p in im.getdata() if p[3]} - {v for v in PALETTE.values()}
    if bad & RESERVED:
        raise ValueError("Uses reserved bullet colours: %s" % (bad & RESERVED))
    return bad  # off-palette colours (fine for alpha shadows)


def preview(path, out, scale=8, bg=(132, 89, 44, 255)):
    """Upscaled copy on a floor-brown background, to look at with the Read tool."""
    im = Image.open(path).convert("RGBA")
    back = Image.new("RGBA", im.size, bg)
    back.alpha_composite(im)
    back.resize((im.width * scale, im.height * scale), Image.NEAREST).save(out)
