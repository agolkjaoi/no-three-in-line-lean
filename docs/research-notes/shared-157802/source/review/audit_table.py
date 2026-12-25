"""Read only. Recompute line loads directly by cell contributions, not convolution."""
from fractions import Fraction as F
from math import gcd
from pathlib import Path
import numpy as np
P=Path(__file__).resolve().parents[1]
a=np.load(P/'extended/candidate.npz',allow_pickle=False)
G,T,S,U,W=[a[k] for k in 'GTSUW']
m=10**12
n=160
assert all(x.dtype==np.int64 and np.array_equal(x,x.T) for x in (G,T,S,U))
assert G.shape==(n,n) and all(x.shape==(n+1,n+1) for x in (T,S,U))
assert 0<=G.min()<=G.max()<12*m and W.shape==(21,) and all(0<u<=v<m//2 for u,v in zip(W[1:],W))
mass=F(sum(map(int,G.ravel())),m*n*n)
print('mass',mass,float(mass))
axis=F(int(G.sum(0).max()),m*n)
peak=F(0)
x,y=np.indices(G.shape)
for b in range(1,6):
 for h in range(-b,b+1):
  k=abs(h)
  if not k or gcd(b,k)>1:continue
  off=b*y-h*x-max(0,h)
  off-=off.min()
  hist=np.zeros(int(off.max())+b+k+1,dtype=np.int64)
  assert int(G.sum())*min(k,b)<2**63
  for r in range(1,b+k):
   np.add.at(hist,(off+r).ravel(),(G*min(r,k,b,b+k-r)).ravel())
  cand=F(int(hist.max()),b*k*n*m)
  if cand>peak:peak=cand;direction=(b,h)
tail=F(int(G.max()),6*m)
print('axis',axis,float(axis),'nonaxis',peak,float(peak),direction,'tail',tail,float(tail))
assert max(axis,peak,tail)<2
roots=[0,0,0]
for i,j in np.ndindex(G.shape):
 t=T[i:i+2,j:j+2]; s=S[i:i+2,j:j+2]
 q=978*10**9
 if t.min()<q:assert np.array_equal(t,s)
 else:assert s.min()>=q
 for h in (0,1):
  tri=[(i,j),(i+1-h,j+h),(i+1,j+1)]
  early=min(T[p] for p in tri)<q
  late=max(T[p] for p in tri)>=q
  if early:assert len({U[p] for p in tri})>1
  if late:assert len({S[p] for p in tri})>1
  if G[i,j]>0 and (i>j or (i==j and h==0)):roots[int(late)+int(early and late)]+=1
print('early only, late only, mixed, total',roots,sum(roots))
assert mass==F(4039731200025609,2560000000000000)>F(157802,100000)
assert roots==[3603,20111,235]
assert min(W)>30000 and 2*int(max(W))<m
prev=P/'original/extended/candidate.npz'
if prev.exists():
 a0=np.load(prev,allow_pickle=False)
 for k in ('G','T','U','W','p'):assert np.array_equal(a0[k],a[k])
 diff=np.zeros_like(S)
 diff[3,138]=diff[138,3]=-50000000
 assert np.array_equal(S-a0['S'],diff)
 print('original to final: S[138,3] and S[3,138] only, both -50000000 / 1e12')
print('PASS exact table checks')
