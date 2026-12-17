"""Checks and assembles art PNGs for Clockwork Bullet Hell (used by the pixel-art skill).

Run from the repo root:
  python .claude/skills/pixel-art/art_check.py check FILE.png [...] [--frame WxH]
      Per PNG: size, share of pixels in or near the palette (error under 90%), reserved bullet colours outside bullets/,
      half-transparent pixels outside effects/, and with --frame: that the sheet divides
      into frames of that size and which frames are empty. Exit code 1 on an error.
  python .claude/skills/pixel-art/art_check.py combine OUT.png ROW0.png ROW1.png [...]
      Stacks horizontal strips (one per animation, e.g. Pixil spritesheet exports) into one
      sheet: row 0 idle, row 1 walk, ... All strips need the same frame height; shorter
      rows are padded with empty frames.
The palette is read from clockwork-bullet-hell/assets/palette/palette.hex, so new colours count.
"""
import sys
from pathlib import Path
from PIL import Image

GAME = Path(__file__).resolve().parents[3] / "clockwork-bullet-hell"
RESERVED = {"b10000", "ff0000", "ff8400", "ffa94d", "2d74b1", "42a7ff", "4f42ff", "847bff", "a9a3ff"}
ALPHA_OK = ("effects", "shadow", "blast", "pulse", "radius", "aim")  # soft edges allowed


def palette():
    lines = (GAME / "assets/palette/palette.hex").read_text().split()
    return {l.strip().lower().lstrip("#") for l in lines if l.strip()}


NEAR = 24  # RGB distance that still counts as "a similar colour"


def _near(c, pal):
    r, g, b = int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16)
    for h in pal:
        if (r - int(h[0:2], 16)) ** 2 + (g - int(h[2:4], 16)) ** 2 + (b - int(h[4:6], 16)) ** 2 <= NEAR * NEAR:
            return True
    return False


def check(path, frame=None):
    im = Image.open(path).convert("RGBA")
    p = str(path).replace("\\", "/")
    pal = palette()
    errors, warns = [], []
    pixels = list(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata())
    solid = ["%02x%02x%02x" % px[:3] for px in pixels if px[3]]
    seen = set(solid)
    off = seen - pal
    reserved = seen & RESERVED
    if reserved and "/bullets/" not in p and "/watches/" not in p:
        errors.append("reserved bullet colours %s" % sorted(reserved))
    ok = pal | {c for c in off if _near(c, pal)}
    share = 100.0 * sum(1 for c in solid if c in ok) / max(1, len(solid))
    if off and share < 90:
        errors.append("only %.0f%% of pixels are palette colours (rule: about 90%%); off: %s"
                      % (share, sorted(off)[:6]))
    elif off:
        warns.append("%.0f%% palette; %d close-but-off colours %s" % (share, len(off), sorted(off)[:6]))
    half = sum(1 for px in pixels if 0 < px[3] < 255)
    if half and not any(k in p for k in ALPHA_OK):
        warns.append("%d half-transparent pixels (use solid pixels; only shadows/effects fade)" % half)
    if not seen:
        errors.append("image is empty")
    if frame:
        fw, fh = frame
        if im.width % fw or im.height % fh:
            errors.append("%dx%d does not divide into %dx%d frames" % (im.width, im.height, fw, fh))
        else:
            cols, rows = im.width // fw, im.height // fh
            empty = [(c, r) for r in range(rows) for c in range(cols)
                     if im.crop((c * fw, r * fh, c * fw + fw, r * fh + fh)).getbbox() is None]
            warns.append("sheet %d columns x %d rows (hframes %d, vframes %d)" % (cols, rows, cols, rows))
            if empty:
                warns.append("empty frames (column,row): %s" % empty)
    print("%s %dx%d" % (path, im.width, im.height))
    for e in errors:
        print("  ERROR " + e)
    for w in warns:
        print("  note  " + w)
    return not errors


def combine(out, strips):
    ims = [Image.open(s).convert("RGBA") for s in strips]
    fh = ims[0].height
    if any(i.height != fh for i in ims):
        sys.exit("all strips need the same height (one frame tall)")
    width = max(i.width for i in ims)
    sheet = Image.new("RGBA", (width, fh * len(ims)), (0, 0, 0, 0))
    for r, i in enumerate(ims):
        sheet.alpha_composite(i, (0, r * fh))
    sheet.save(out)
    print("wrote %s %dx%d (%d rows)" % (out, sheet.width, sheet.height, len(ims)))


def main(argv):
    if len(argv) < 2 or argv[0] not in ("check", "combine"):
        sys.exit(__doc__)
    if argv[0] == "combine":
        return combine(argv[1], argv[2:])
    frame = None
    files = []
    it = iter(argv[1:])
    for a in it:
        if a == "--frame":
            w, h = next(it).lower().split("x")
            frame = (int(w), int(h))
        else:
            files.append(a)
    ok = all([check(f, frame) for f in files])
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main(sys.argv[1:])
