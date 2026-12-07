import sys, collections
dump=sys.argv[1]
W={}
for l in open(dump+'.walk'):
    n,w,ob,dt=l.split(); W[n]=(w=='1', ob=='1')
M={}
for l in open(dump):
    k,n,p=l.split(); M[tuple(map(int,k.split(',')))]=n
def passable(c):
    n=M.get(c)
    if n is None: return True
    if 'door' in n: return True           # doors open
    return not W.get(n,(True,))[0]
def solid(c):
    n=M.get(c)
    return n is not None and W.get(n,(True,))[0] and 'door' not in n
def stand(c):
    x,y,z=c
    return passable(c) and passable((x,y+1,z)) and solid((x,y-1,z))
# candidate stand cells: above every solid node
cells=set()
for (x,y,z),n in M.items():
    c=(x,y+1,z)
    if stand(c): cells.add(c)
# elevators: link stand cells next to elevator columns
elev=collections.defaultdict(list)
for (x,y,z),n in M.items():
    if n.endswith('_elevator'):
        for dx,dz in ((1,0),(-1,0),(0,1),(0,-1)):
            for dy in (0,1):
                c=(x+dx,y+dy,z+dz)
                if c in cells: elev[(n,x,z)].append(c)
link=collections.defaultdict(set)
# elevator shafts: same building, same x,z column of elevator nodes => one car
cols=collections.defaultdict(list)
for (n,x,z),cs in elev.items(): cols[(n,x,z)]+=cs
for k,cs in cols.items():
    for a in cs:
        for b in cs: link[a].add(b)
def nbrs(c):
    x,y,z=c
    for dx,dz in ((1,0),(-1,0),(0,1),(0,-1)):
        for dy in (1,0,-1,-2,-3):
            t=(x+dx,y+dy,z+dz)
            if t in cells:
                if dy==1 and not passable((x,y+2,z)): continue
                if dy<0 and not all(passable((x+dx,y+k,z+dz)) for k in range(dy+1,2)): continue
                yield t; break
    for t in link.get(c,()): yield t
starts=[tuple(map(int,a.split(','))) for a in sys.argv[2:]]
seen=set()
q=collections.deque()
for s in starts:
    # snap to nearest stand cell below
    x,y,z=s
    for yy in range(y,y-5,-1):
        if (x,yy,z) in cells: seen.add((x,yy,z)); q.append((x,yy,z)); break
while q:
    c=q.popleft()
    for t in nbrs(c):
        if t not in seen: seen.add(t); q.append(t)
# indoor = has a solid ceiling within 7 blocks
def indoor(c):
    x,y,z=c
    return any(solid((x,y+k,z)) for k in range(2,8))
bld=lambda c: next((M[(c[0],c[1]-1,c[2])].split(':')[1].split('_')[0] for _ in [0]),'?')
un=[c for c in cells if c not in seen and indoor(c)]
# components
unset=set(un); comps=[]
while unset:
    s=unset.pop(); comp=[s]; st=[s]
    while st:
        c=st.pop()
        for t in nbrs(c):
            if t in unset: unset.remove(t); comp.append(t); st.append(t)
    comps.append(comp)
comps.sort(key=len,reverse=True)
print("stand cells",len(cells),"reached",len(seen),"indoor unreached",len(un),"components",len(comps))
for c in comps[:25]:
    xs=[p[0] for p in c]; ys=[p[1] for p in c]; zs=[p[2] for p in c]
    print(len(c), bld(c[0]), (min(xs),max(xs)), (min(ys),max(ys)), (min(zs),max(zs)), M.get((c[0][0],c[0][1]-1,c[0][2])))
print("--- floor-level components (below is floor/stair) ---")
fl=[c for c in comps if any(k in (M.get((c[0][0],c[0][1]-1,c[0][2])) or '') for k in ('floor','stair','step','precast','concrete','paving'))]
tot=sum(len(c) for c in fl)
print(len(fl),"components,",tot,"cells")
for c in fl:
    xs=[p[0] for p in c]; ys=[p[1] for p in c]; zs=[p[2] for p in c]
    print(len(c), (min(xs),max(xs)), ys[0], (min(zs),max(zs)), M.get((c[0][0],c[0][1]-1,c[0][2])).split(':')[1])
