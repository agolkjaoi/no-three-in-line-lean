"""Check the target list and per-cell cover accounting. Run replay.py --late to recompute bounds."""
from pathlib import Path
from hashlib import sha256
from collections import Counter
from fractions import Fraction as F
import sys
assert __debug__
root=Path(__file__).resolve().parent
p=root/'board.dat'
assert sha256(p.read_bytes().replace(b'\r\n', b'\n')).hexdigest()=='0c777812a3c4ba18ae801f5b2fab51c2245b59a06aecda9bd8115ca1d6f4d109'
a=list(map(int,p.read_text().split()))
k=a[0];b=1+k*k;c=b+(k+1)**2;d=c+(k+1)**2
assert k==160 and len(a)==d+k*k
h=a[1:b];s=a[b:c];t=a[c:d];g=a[d:]
def sym(v,r):
    return all(v[i*r+j]==v[j*r+i] for i in range(r) for j in range(i))
assert sym(h,k) and sym(g,k) and sym(t,k+1) and sym(s,k+1)
assert all(0<=l<=u<=16*100000 and u-l<=1 for l,u in zip(g,h))
assert all(-4000000<x<4000000 for x in t)
cells={}
for i in range(k):
    for j in range(i+1):
        if not h[i*k+j]:continue
        r=i*161+j
        x,y,z,w=[t[r+q] for q in (0,1,161,162)]
        nt=(max(x,y,w)>=915000)+(max(x,z,w)>=915000)
        if nt:cells[i,j]=nt
assert len(cells)==10954
order=[tuple(map(int,l.split())) for l in (root/'all.in').read_text().splitlines()]
assert len(order)==len(cells) and set(order)==set(cells)
assert F('3.1415926')**2*303964>3000000>F('3.1415927')**2*303963
assert 2*F('.297')+(1-F('.297')+F('1e-8'))*F('.5774')<1
assert 2*F('.181')+(1+F('1e-8')/F('.819'))*F('.6379')<1
assert 2*F('.11711484709564064')+(1+F('1e-8')/F('.85'))*F('.7657')<1
if '--input' in sys.argv:
    print('PASS grid and target list');sys.exit()
log=root/'verified.log'
if '--log' in sys.argv: log=Path(sys.argv[sys.argv.index('--log')+1])
rows={};counts=Counter()
for line in log.read_text().splitlines():
    fields=line.split()
    assert len(fields)==13,fields
    x,y,fail,worst,D,nv,nc,skip,leaf,area=map(int,fields[:10])
    assert (x,y) in cells and (x,y) not in rows,(x,y)
    assert fail==0 and 0<worst<10**9,(x,y,fail,worst)
    assert D in [2**j for j in range(1,10)] and 0<nc<=nv and leaf>0 and skip>=0
    assert 4*(leaf+skip)==3*(nv+skip+cells[x,y])+2,(x,y)
    assert area==2*2048**2
    rows[x,y]=(worst,D,nv,nc,skip,leaf,area);counts[D]+=1
print('covered',len(rows),'of',len(cells),'remaining',len(cells)-len(rows))
print('depths',sorted(counts.items()))
if rows:
    print('max accepted ppb and location',max((v[0],c) for c,v in rows.items()))
    print('upper calls, credit calls, early skips, accepted leaves, area units',*[sum(r[i]for r in rows.values()) for i in range(2,7)])
    data_digest=sha256(''.join(' '.join(map(str,(*c,*rows[c])))+'\n' for c in sorted(rows)).encode()).hexdigest()
    print('data digest',data_digest)
if '--progress' in sys.argv:
    if len(rows)<len(cells):print('INCOMPLETE')
else:
    assert set(rows)==set(cells),'incomplete cover'
    assert data_digest=='0b4e0d79b270e29401b9f7603e71a6eb1c5c1c5b8e590d550ea94ad952a8eeb9'
    print('PASS all eligible cells and cover accounting')
