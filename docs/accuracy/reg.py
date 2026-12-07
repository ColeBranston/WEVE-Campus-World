import sys, subprocess, numpy as np, re
from PIL import Image
from scipy import ndimage, signal
import os
PXM300 = float(os.environ.get("PXM", "87.34"))
def load_level(datafile, lvname):
    s=open(datafile).read()
    i=s.index("name = '%s'"%lvname); j=s.index('rows = {',i)+8
    rows=[]; k=j
    for m in re.finditer(r"'([^']*)',", s[j:]):
        if m.start()>0 and s[j:j+m.start()].count('}')>0: break
        rows.append(m.group(1))
    return rows
def model_mask(rows):
    H=len(rows); W=max(len(r) for r in rows)
    a=np.zeros((H,W),bool)
    for z,r in enumerate(rows):
        for x,c in enumerate(r):
            if c not in ' .': a[z,x]=True
    return a
def plan_mask(pdf,page,ppc=4):
    dpi=300*1.5*ppc/PXM300
    subprocess.run(['pdftoppm','-f',str(page),'-l',str(page),'-r','%.4f'%dpi,'-gray','-png',pdf,'/tmp/pl'],check=True)
    import glob; f=sorted(glob.glob('/tmp/pl*.png'))[-1]
    a=np.array(Image.open(f).convert('L'))<200
    subprocess.run('rm -f /tmp/pl*.png',shell=True)
    H,W=a.shape; H2,W2=H//ppc,W//ppc
    return a[:H2*ppc,:W2*ppc].reshape(H2,ppc,W2,ppc).max(axis=(1,3))
if __name__=='__main__':
    data,lv,pdf,page=sys.argv[1],sys.argv[2],sys.argv[3],int(sys.argv[4])
    m=model_mask(load_level(data,lv)).astype(float)
    p=plan_mask(pdf,page).astype(float)
    print('model',m.shape,'plan',p.shape)
    best=None
    for k in range(4):
        for flip in (False,True):
            t=np.rot90(m,k); t=np.fliplr(t) if flip else t
            if t.shape[0]>p.shape[0] or t.shape[1]>p.shape[1]: continue
            c=signal.fftconvolve(p, t[::-1,::-1], mode='valid')
            idx=np.unravel_index(np.argmax(c),c.shape)
            score=c[idx]/t.sum()
            if best is None or score>best[0]: best=(score,k,flip,idx)
    print('best score %.3f rot%d flip%s offset(y,x)=%s'%best)
