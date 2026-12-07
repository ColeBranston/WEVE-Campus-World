import sys, subprocess, glob, numpy as np, json
from PIL import Image
from scipy import signal, ndimage
from reg import load_level, model_mask, plan_mask, PXM300
data, lv, pdf, page, tag = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5]
rows = load_level(data, lv)
m = model_mask(rows)
p = plan_mask(pdf, page).astype(float)
c = signal.fftconvolve(p, m.astype(float)[::-1, ::-1], mode='valid')
oy, ox = np.unravel_index(np.argmax(c), c.shape)
score = c[oy, ox] / m.sum()
# high-res plan
subprocess.run(['pdftoppm', '-f', str(page), '-l', str(page), '-r', '300', '-gray', '-png', pdf, '/tmp/hr'], check=True)
f = sorted(glob.glob('/tmp/hr*.png'))[-1]
P = np.array(Image.open(f).convert('L')) < 160
subprocess.run('rm -f /tmp/hr*.png', shell=True)
PPC = PXM300 / 1.5  # 300-dpi pixels per model cell
# rooms: floor regions in the model, bounded by walls
H, W = m.shape
floor = np.zeros_like(m)
for z, r in enumerate(rows):
    for x, ch in enumerate(r):
        if ch == '.': floor[z, x] = True
wall = m.copy()
wall = wall | ndimage.binary_closing(m, structure=np.ones((1, 4))) | ndimage.binary_closing(m, structure=np.ones((4, 1)))
lab, n = ndimage.label(floor & ~wall)
out = []
for k in range(1, n + 1):
    zz, xx = np.where(lab == k)
    area = len(zz)
    if area < 20 or area > 600: continue
    z0, z1, x0, x1 = zz.min(), zz.max(), xx.min(), xx.max()
    bw, bh = x1 - x0 + 1, z1 - z0 + 1
    if area / (bw * bh) < 0.85 or min(bw, bh) < 4: continue
    # plan centre in 300-dpi px
    cy = (oy + (z0 + z1 + 1) / 2) * PPC
    cx = (ox + (x0 + x1 + 1) / 2) * PPC
    # plan: find the inner face of each wall as the dark line nearest the room, parallel to the model edge,
    # searched within 1.5 cells either side of the model's edge; a wall line is dark over >= 50% of the span
    X0, X1 = (ox + x0) * PPC, (ox + x1 + 1) * PPC
    Y0, Y1 = (oy + z0) * PPC, (oy + z1 + 1) * PPC
    def face(edge, lo, hi, vertical, inward):
        a, b = int(lo + 0.1 * (hi - lo)), int(hi - 0.1 * (hi - lo))
        best = None
        rng = range(int(edge - 1.5 * PPC), int(edge + 1.5 * PPC))
        cands = []
        for t in rng:
            if t < 0 or (vertical and t >= P.shape[1]) or (not vertical and t >= P.shape[0]): continue
            line = P[a:b, t] if vertical else P[t, a:b]
            if line.size and line.mean() >= 0.5: cands.append(t)
        if not cands: return None
        # inward = +1 means the room interior lies at larger t
        return max(cands) if inward > 0 else min(cands)
    l = face(X0, Y0, Y1, True, +1); r = face(X1, Y0, Y1, True, -1)
    t_ = face(Y0, X0, X1, False, +1); b_ = face(Y1, X0, X1, False, -1)
    if None in (l, r, t_, b_): continue
    pw, ph = (r - l) / PXM300, (b_ - t_) / PXM300
    mw, mh = bw / 1.5, bh / 1.5
    out.append(dict(room=f'{tag} {lv} cells x{x0}-{x1} z{z0}-{z1}', model_w=round(mw, 2), plan_w=round(pw, 2),
                    model_d=round(mh, 2), plan_d=round(ph, 2), area_cells=int(area)))
print(json.dumps({'score': round(float(score), 3), 'offset': [int(oy), int(ox)], 'rooms': out}))

if len(sys.argv) > 6:
    from PIL import ImageDraw
    scale = 0.25
    img = Image.fromarray((~P).astype(np.uint8) * 255).convert('RGB')
    img = img.resize((int(img.width * scale), int(img.height * scale)))
    d = ImageDraw.Draw(img)
    for r in out:
        import re
        x0, x1, z0, z1 = map(int, re.search(r'x(\d+)-(\d+) z(\d+)-(\d+)', r['room']).groups())
        d.rectangle([(ox + x0) * PPC * scale, (oy + z0) * PPC * scale, (ox + x1 + 1) * PPC * scale, (oy + z1 + 1) * PPC * scale], outline=(255, 0, 0), width=2)
        d.text(((ox + x0) * PPC * scale + 4, (oy + z0) * PPC * scale + 2), str(out.index(r)), fill=(0, 0, 255))
    bb = img.getbbox()
    img.save(sys.argv[6])
