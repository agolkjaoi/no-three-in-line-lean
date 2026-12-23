"""Check saved inequalities, line capacities and exact arithmetic. No external dependencies."""
import math
from fractions import Fraction as Q
from pathlib import Path
from hashlib import sha256
from math import gcd, isqrt
from collections import defaultdict
if not __debug__:raise RuntimeError('Use Python without -O')
base=Path(__file__).resolve().parent
K=160
def data(name,digest):
    shared=base.parents[1]/"layered-15716"
    path={"v.dat":shared/"base/r2040000_500.dat","d.dat":shared/"delta.dat"}.get(name,base/name)
    if not path.exists(): raise FileNotFoundError(f"{path} missing. See README.md for preparation.")
    raw=path.read_bytes().replace(b'\r\n',b'\n')
    assert sha256(raw).hexdigest()==digest,name
    return list(map(int,raw.split()))
v=data("v.dat","7edb3a11cde1d85101a68d6e3a7ca760240aa340c083fbd788352c98f86c73a0")
d=data("d.dat","21570e9a0bff132c650cf07fc95bcacd760ab20e1685cfe25fb1ec56ab8a3461")
z=data("mask.dat","2e424fbf023879f95ae1aed9d0e34bf4b7d67603c27431b6e5d7fd816efcda77")
w=data("weight.dat","2e6fc491d4f999c31b8c8f7e614b5f9c71cecef1c945b51959e0d9a7b9d84ac9")
H=v[1:K*K+1]; T=v[1+K*K:]
assert v[0]==K and len(H)==len(d)==len(z)==len(w)==K*K and len(T)==(K+1)**2
r=Q('1.0000024'); s=Q('1.000475'); gamma=Q(25097652704,25097634175)
eta=Q(1,10**8);old=Q(1,2*10**7);t=Q(33,10**6)
assert eta<old/3 and Q(60,20000)<Q(461,2000)
def atan(b,m):return sum(Q((-1)**j,(2*j+1)*b**(2*j+1)) for j in range(m))
pl=16*atan(5,10)-4*atan(239,5);pu=16*atan(5,11)-4*atan(239,4)
assert Q('0.303963')<3/pu**2<3/pl**2<Q('0.303964') and pu**2<Q('9.87')
assert (gamma-1)*max(H)<1
assert (1-2*old)-r*r*Q('0.999995')>Q(1,10**7)
assert r*r*(s+Q('1.104')*Q('0.06'))**2<Q('1.14') and Q('1.104')**2>4*Q('0.303964')
assert old*Q('1.14')<Q(60,10**9)
for j in range(1,61):
    assert r*r*(Q('0.999995')-Q(j,10**4))<1-Q(j,10**4)-Q(1,10**7)
for i in list(range(1,49))+[143,273,461]:
    for j in list(range(1,49))+[143,273,461]:
        assert s*s*(Q(min(i,j),2000*(2 if i==j else 3))-eta)>=Q(2*min(i,j)+(i==j)*i,12000)
cells={}; oldmass=Q(); part=Q(); mnew=Q(); g=[];cnt=0
for n,h in enumerate(H):
    i,j=divmod(n,K)
    assert h>=0 and h+d[n]>=0 and abs(d[n])<=6000 and (h or not d[n])
    tt=[T[(i+a)*(K+1)+j+b] for a,b in [(0,0),(1,0),(0,1),(1,1)]]
    assert all(tt[0]!=tt[3] or tt[0]!=tt[q] for q in (1,2))
    lo=min(tt);hi=max(tt)
    assert 0<=z[n]<=60 and 0<=w[n]<=6
    if z[n]:assert h and lo>=1250000 and hi<=1450000
    if w[n]:assert hi<=1250000
    if h and hi<=1250000:assert w[n]>=3
    if h and i>=j and hi>=1450000:cells[i,j]=hi
    raw=r*(s*gamma*h+d[n])
    assert h+d[n]<=raw<=(1000500*h+1000000*d[n]+1100000)//1000000
    assert (raw>0)==(h>0)
    if z[n]:mnew+=raw
    oldmass+=raw
    on=h>0 and 52<=i<=153 and 52<=j<=153 and 1450000<=lo<1950000
    if on:cnt+=1;part+=raw
    g.append(raw*(1+t*on)/10**5)
assert all(g[i*K+j]==g[j*K+i] for i in range(K) for j in range(K))
assert len(cells)==4861 and cnt==7794 and sum(q>0 for q in z)==4592
oldmass/=K*K*10**5;part/=K*K*10**5;mnew/=K*K*10**5
assert oldmass==Q(9860909703718526490723297607,6274408543750000000000000000)
mass=sum(g)/K**2
assert mass==oldmass+t*part==Q(157775438652472564997477086420822279,100390536700000000000000000000000000)
assert mass>Q('1.5716166467')
print('Old mass',oldmass,float(oldmass),'newly filtered',float(mnew),'additional-density region',float(part))
print('Gain',part*t,float(part*t),'new mass',mass,float(mass))
# Check the full line loads, using the integer knots.
unit=math.lcm(*(u.denominator for u in g))
gs=[int(u*unit) for u in g]
peaks=[]
for b in range(1,5):
    peak=Q()
    for a in range(-b,b+1):
        if gcd(a,b)!=1:continue
        if a==0:
            peak=max(peak,Q(max(sum(gs[i*K:i*K+K]) for i in range(K)),K*unit));continue
        col=defaultdict(int);h=abs(a)
        for n,x in enumerate(gs):
            if not x:continue
            i,j=divmod(n,K);l=b*j-a*i-max(0,a)
            for k in range(1,b+h):
                col[l+k]+=min(k,b,h,b+h-k)*x
        peak=max(peak,Q(max(col.values()),K*b*h*unit))
    peaks.append(peak)
peaks.append(max(g)/5)
print('Line maxima by height (last is upper bound)',[float(q) for q in peaks])
assert max(peaks)<Q('1.999994')
def ceiling_root(n):
    a=isqrt(n)
    return a+(a*a!=n)
got={};remaining=[];benefits=[];nb=[];pc=[]
for line in (base/'bounds.txt').read_text().splitlines():
    i,j,h,a,b,c=map(int,line.split())
    assert (i,j) not in got and cells[i,j]==h and a>0 and min(b,c)>=0
    got[i,j]=h
    benefits.append(a);nb.append(b);pc.append(c)
    q=Q(ceiling_root(b*10**9),10**9)
    e=Q(ceiling_root(c*10**9),10**9)
    assert q<=Q('.420') and e<=Q('.0051')
    assert 2*r*(s+e)+t*q<Q('2.016')
    residual=Q(a-60,10**9)-Q('2.016')*t*q
    assert residual>Q(4,10**7)
    remaining.append(residual)
assert got==cells and min(benefits)>=24654
print('Covered cells up to transposition',len(got),'gain min, Y^2 max, D+^2 max (1e-9)',min(benefits),max(nb),max(pc))
print('Lower bound for the net decrease with added density',min(remaining),float(min(remaining)))
print('PASS archived inequalities and exact arithmetic')
