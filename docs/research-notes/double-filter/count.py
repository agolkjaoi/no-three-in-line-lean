"""Entropy from the excess budget on early subboxes only."""
from fractions import Fraction as F
from pathlib import Path
import runpy
if not __debug__: raise RuntimeError("Run without -O")
root=Path(__file__).resolve().parent
v=runpy.run_path(str(root/'check_double.py'))
K,H,T,g=(v[k] for k in ('K','H','T','g'))
L=8
def raw(x,y):
    i,j=min(x//L,K-1),min(y//L,K-1)
    a,b=x-L*i,y-L*j
    idx=i*(K+1)+j
    return T[idx]*(L-max(a,b))+T[idx+K+2]*min(a,b)+T[idx+K+1]*max(a-b,0)+T[idx+1]*max(b-a,0)
def times(x,y):
    return [raw(x+a,y+b) for a in (0,1) for b in (0,1)]
def needed():
    for i in range(K):
        for j in range(i+1):
            if not H[i*K+j] or min([raw((i+a)*L,(j+b)*L) for a in (0,1) for b in (0,1)])>=915000*L:continue
            for x in range(L*i,L*i+L):
                for y in range(L*j,L*j+L):
                    if x>=y and min(times(x,y))<915000*L: yield (x,y)
alpha=[F('.2124'),F('.539'),F('.727'),F('.857')]
mu=[F('.2304'),F('.2304'),F('.096'),F('.051')]
scale=(v['r']*v['s']*v['extra'])**2
unit=10**9
def coeff(k):return (1-mu[k]+v['eta'])*scale*unit/10**6
C=[coeff(i) for i in range(4)]
def part(m):return (m>=66*L)+(m>=76*L)+(m>=80*L)
boxes={}; cnt=[0]*4; weighted=[{} for _ in cnt]
for line in (root/'prefix.dat').read_text().splitlines():
    x,y,q=map(int,line.split())
    assert (x,y) not in boxes and 0<=x<K*L and 0<=y<=x and q>=0
    boxes[x,y]=q
    if max(times(x,y))>915000*L:continue
    pos=(x//L)*K+y//L
    for k in [part(x+y),part(x+y+1)]:
        copies=1+(x!=y)
        cnt[k]+=copies
        saved=max(0,(alpha[k]*unit-C[k]*q)//1)
        weighted[k][pos]=weighted[k].get(pos,0)+copies*saved
assert set(boxes)==set(needed())
amount=[sum(g[j]*a for j,a in row.items())/(unit*2*(K*L)**2) for row in weighted]
print('early boxes',len(boxes),'half-box counts',cnt)
print('by part',[float(a) for a in amount])
lower=sum(amount)-(v['mass']-F('1.57163016'))
print('count exponent lower bound before o(1)',float(lower))
assert len(boxes)==58780 and cnt==[58240,90496,38272,44690]
assert lower>F('.03312167')
assert all(a>b for a,b in zip(amount,map(F,['.00749011','.01865754','.00314575','.00382826'])))
print('PASS count exponent > 0.03312 with fixed slack')
