"""Room-number signs for SEB and ACEB (WEVE-9) from the Facilities floor plans.

Reads the red room labels on each plan sheet with Tesseract OCR, lines the sheet up with the model's
plan grid (cross-correlation of the wall layout, same method as docs/accuracy), puts each label in the
model room that contains it, and picks a sign spot on the corridor wall beside that room's door.
Writes buildings/<id>/<id>_room_signs.lua in the TEB format: {level, x, z, "number", wx, wz}.

Usage: python3 room_signs_ocr.py <SEB.pdf> <buildings dir>
"""
import sys, os, re, subprocess, glob, numpy as np
from PIL import Image
from scipy import signal, ndimage
Image.MAX_IMAGE_PIXELS = None
PDF, BLD = sys.argv[1], sys.argv[2]
PXM = 63.98            # SEB sheets: 300-dpi pixels per metre (0-50 ft scale bar)
PPC = PXM / 1.5        # pixels per model cell
LEVELS = {'Ground floor': 2, 'Second floor': 3, 'Third floor': 4, 'Fourth floor': 5}

def load_levels(path):
    s = open(path).read()
    out = {}
    for m in re.finditer(r"name = '([^']+)', rows = \{", s):
        j = m.end(); k = s.index('}', j)
        out[m.group(1)] = re.findall(r"'([^']*)',", s[j:k])
    return out

def render(page, dpi):
    subprocess.run(['pdftoppm', '-f', str(page), '-l', str(page), '-r', str(dpi), '-png', PDF, '/tmp/rs'], check=True)
    f = sorted(glob.glob('/tmp/rs*.png'))[-1]
    im = Image.open(f).convert('RGB'); os.remove(f)
    return np.array(im)

def ocr_labels(page, shape300):
    """Red room labels, read from 600-dpi tiles (thin strokes need the resolution), in 300-dpi pixels."""
    H, W = shape300[0] * 2, shape300[1] * 2
    found = []
    T = 4000
    for y0 in range(0, H, T - 400):
        for x0 in range(0, W, T - 400):
            subprocess.run(['pdftoppm', '-f', str(page), '-l', str(page), '-r', '600', '-x', str(x0), '-y', str(y0),
                            '-W', str(T), '-H', str(T), '-png', PDF, '/tmp/rt'], check=True)
            fn = sorted(glob.glob('/tmp/rt*.png'))[-1]
            a = np.array(Image.open(fn).convert('RGB')).astype(int); os.remove(fn)
            red = (a[:, :, 0] > 150) & (a[:, :, 1] < 120) & (a[:, :, 2] < 120)
            if red.sum() < 100: continue
            red = ndimage.binary_dilation(red, iterations=2)
            Image.fromarray(np.where(red, 0, 255).astype(np.uint8)).save('/tmp/rt.png')
            r = subprocess.run(['tesseract', '/tmp/rt.png', '-', '--psm', '11', '-c',
                                'tessedit_char_whitelist=0123456789ABCDEFGHJKLMNPRSTUVWXYZ', 'tsv'],
                               capture_output=True, text=True).stdout
            for line in r.splitlines()[1:]:
                p = line.split('\t')
                if len(p) < 12 or not p[11].strip(): continue
                t = p[11].strip()
                if re.fullmatch(r'\d{4}[A-HJ-NP-Z]?', t) and float(p[10]) > 50:
                    cx = (x0 + int(p[6]) + int(p[8]) / 2) / 2; cy = (y0 + int(p[7]) + int(p[9]) / 2) / 2
                    found.append((t, cx, cy))
    uniq = []
    for t, x, y in found:
        if not any(t == u[0] and abs(x - u[1]) < 40 and abs(y - u[2]) < 40 for u in uniq): uniq.append((t, x, y))
    return uniq

def main():
    for bid in ('seb', 'aceb'):
        levels = load_levels(os.path.join(BLD, bid, bid + '_data.lua'))
        signs = []
        for lvname, page in LEVELS.items():
            if lvname not in levels: continue
            lv = list(levels).index(lvname) + 1
            rows = levels[lvname]
            H = len(rows); W = max(len(r) for r in rows)
            grid = np.array([list(r.ljust(W)) for r in rows])
            wall = ~np.isin(grid, [' ', '.'])
            floor = grid == '.'
            rgb = render(page, 300)
            dark = rgb.mean(axis=2) < 200
            Hp, Wp = int(dark.shape[0] // PPC), int(dark.shape[1] // PPC)
            coarse = np.zeros((Hp, Wp), bool)
            for i in range(Hp):
                for j in range(Wp):
                    coarse[i, j] = dark[int(i * PPC):int((i + 1) * PPC), int(j * PPC):int((j + 1) * PPC)].any()
            c = signal.fftconvolve(coarse.astype(float), wall.astype(float)[::-1, ::-1], mode='valid')
            oy, ox = np.unravel_index(np.argmax(c), c.shape)
            closed = wall | ndimage.binary_closing(wall, np.ones((1, 4))) | ndimage.binary_closing(wall, np.ones((4, 1)))
            gaps = floor & closed
            lab, n = ndimage.label(floor & ~closed)
            sizes = ndimage.sum(np.ones_like(lab), lab, range(n + 1))
            labels = ocr_labels(page, rgb.shape)
            used = set()
            for t, px, py in labels:
                # the sheet fixes the first digit (level 02 -> 1xxx). OCR reads this font's 3 as 5 (and 2 as Z/7):
                # a first digit of 5 on a 3xxx floor is corrected; any other mismatch is skipped, not guessed
                want = str(lv - 1)
                if t[0] != want:
                    if (want, t[0]) in (('3', '5'),): t = want + t[1:]
                    else: continue
                cx, cz = int(px / PPC) - ox, int(py / PPC) - oy
                if not (0 <= cz < H and 0 <= cx < W): continue
                k = lab[cz, cx]
                if k == 0:
                    # the label sits on a wall line or desk: take the nearest room cell
                    best = None
                    for dz in range(-2, 3):
                        for dx in range(-2, 3):
                            z, x = cz + dz, cx + dx
                            if 0 <= z < H and 0 <= x < W and lab[z, x]: best = lab[z, x]; break
                        if best: break
                    k = best
                if not k or sizes[k] > 900 or (k, t) in used: continue
                used.add((k, t))
                room = lab == k
                # door: a gap cell touching the room; the corridor cell beyond it
                spot = None
                zz, xx = np.where(room)
                for z, x in zip(zz, xx):
                    if spot: break
                    for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        gz, gx = z + dz, x + dx
                        if 0 <= gz < H and 0 <= gx < W and gaps[gz, gx]:
                            # walk through the gap to the far side
                            oz_, ox_ = gz, gx
                            while 0 <= oz_ < H and 0 <= ox_ < W and gaps[oz_, ox_]: oz_ += dz; ox_ += dx
                            if not (0 <= oz_ < H and 0 <= ox_ < W) or not floor[oz_, ox_] or lab[oz_, ox_] == k: continue
                            # beside the door on the corridor side, with the partition behind it (towards the room)
                            for s in (1, -1, 2, -2):
                                sx, sz = ox_ + s * dz, oz_ + s * dx   # along the wall
                                bx, bz = sx - dx, sz - dz              # behind: towards the room
                                if 0 <= bz < H and 0 <= bx < W and 0 <= sz < H and 0 <= sx < W \
                                        and floor[sz, sx] and not gaps[sz, sx] and wall[bz, bx]:
                                    spot = (int(sx), int(sz), -dx, -dz); break
                            if spot: break
                if spot:
                    signs.append((lv, spot[0], spot[1], t, spot[2], spot[3]))
            print(bid, lvname, 'page', page, 'offset', (oy, ox), 'labels', len(labels), 'signs so far', len(signs))
        signs = sorted(set(signs))
        with open(os.path.join(BLD, bid, bid + '_room_signs.lua'), 'w') as f:
            f.write('-- Room-number signs for %s (WEVE-9), made by tools/room_signs_ocr.py from the red room labels on the\n' % bid.upper())
            f.write('-- Facilities floor plans (sheets SEB-02 to SEB-05). {level, x, z, "number", wx, wz}: the sign hangs on the\n')
            f.write('-- wall in plan direction (wx, wz) from cell (x, z), on the corridor side beside the room\'s door.\n')
            f.write('-- OCR can misread a label: check against the plans before release.\nreturn {\n')
            for s in signs: f.write('  {%d, %d, %d, "%s", %d, %d},\n' % s)
            f.write('}\n')
        print(bid, 'total signs', len(signs))

main()
