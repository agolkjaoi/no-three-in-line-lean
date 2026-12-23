"""Exact finite comparisons. Run after reading README.md."""
from fractions import Fraction as Q
from pathlib import Path
from math import gcd, isqrt
import math
from collections import defaultdict
import runpy
if not __debug__: raise RuntimeError("Use Python without -O")
root=Path(__file__).resolve().parent
old=runpy.run_path(str(root/'late'/'check.py'))
K,H,D,T=(old[k] for k in ('K','H','d','T'))
r,s,gamma,eta=(old[k] for k in ('r','s','gamma','eta'))
d,t=Q('.2305'),Q('.1633')
extra=Q('1.000003')
u=Q('.000066')
lam=(d+t)/3
inc=lam-d/2
assert d/2<t<d and d+t<Q('.5')
assert inc==Q(961,60000) and Q('0.303963')<3/old['pu']**2
assert 3*gamma**2/old['pl']**2<Q('.303965')
# Exponent checks for the shorter probability argument in the paper.
theta=Q(".005")
kappa=Q(".1")
kappa1=Q(".3")
c=Q(".02")
assert 3*theta<kappa and 2*(d+t)+kappa+2*c<1
assert 3*theta+3*d<1 and 4*theta+5*(d+t)<2
assert d+theta<kappa1 and kappa1+2*d+2*c<1
assert 2*d+(d+t)+2*Q(".01")<1 and 2*lam>d
assert max(D)<=6000 and all(0<=h<=875337 for h in H)
M=Q(0)
g=[]
on_count=0
for n,h in enumerate(H):
    i,j=divmod(n,K)
    ts=[T[(i+a)*(K+1)+j+b] for a in (0,1) for b in (0,1)]
    if h:
        assert i+j>=57
        if min(ts)<915000:assert D[n]<=0
        if max(ts)>=915000:assert i+j>=66
        if i+j<66:assert max(ts)<915000
    raw=r*(s*gamma*h+D[n])/10**5
    assert raw>=Q(h+D[n],10**5)
    M+=Q(h+D[n],10**5)*max(0,min(2,66-i-j))/2
    on=h>0 and 52<=i<=153 and 52<=j<=153 and 1450000<=min(ts)<1950000
    on_count+=on
    g.append(raw*extra*(1+u*on))
M/=K*K
assert M==Q('.062945365625') and on_count==7794
assert all(g[i*K+j]==g[j*K+i] for i in range(K) for j in range(K))
prefix_margin=1-2*(d+t)-(1-d+eta)*Q('.2755')*(r*s*extra)**2
assert prefix_margin>Q('.00019')
assert 1-extra**2*(1-Q('.0001'))>Q('.00009')
def benefit(max_sum):
    return inc*Q('.303963')*M**2*K**2/(66*max_sum-57**2)
cost=1-1/extra**2
assert benefit(320)>Q('.0000276')>cost
assert old['old']*Q('1.14')<Q(60,10**9)
def rootup(x):
    y=isqrt(x)
    return y+(y*y<x)
margins=[]
for row in (root/'late'/'bounds.txt').read_text().splitlines():
    i,j,h,a,b,c=map(int,row.split())
    y=Q(rootup(b*10**9),10**9)
    delta=Q(rootup(c*10**9),10**9)
    assert 2*r*(s+delta)+u*y<Q('2.016')
    available=benefit(i+j+2)+Q(a-60,10**9)
    margin=available-Q('2.016')*u*y-cost
    margins.append((margin,i,j))
assert len(margins)==4861
margin,i,j=min(margins)
assert margin>Q('0.00000015')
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
assert max(peaks)<2
mass=sum(g)/(K*K)
assert mass==extra*(old['oldmass']+u*old['part'])
assert mass>Q('1.57163016')
print('Double-filter region lower mass',M, 'new discount',lam,'increment',inc)
print('Prefix margin',float(prefix_margin),'minimum credit',float(benefit(320)))
print('Minimum late margin before dilation',float(margin),'cell',min(margins)[1:])
print('Maximum',max(peaks),'capacity margin',float(2-max(peaks)))
print('New mass',mass,float(mass),'gain vs 112 layers',float(mass-old['mass']))
print('PASS double-filter comparisons')

# Sylvester criterion for the early comparisons.
from itertools import permutations
ds=[Q('.2305'),Q('.1365'),Q('.0715')]
def determinant(a):
    k=len(a)
    return sum((-1)**sum(p[i]>p[j] for i in range(k) for j in range(i+1,k))
               *math.prod(a[i][p[i]] for i in range(k)) for p in permutations(range(k)))
for v0,(mu,bound) in enumerate(zip(map(Q,('.2304','.096','.051')),map(Q,('.699','.80275','.902')))):
    for k in range(1,v0+2):
        mat=[[min(ds[i],ds[j])/len({v0,i,j})-mu for j in range(k)] for i in range(k)]
        assert determinant(mat)>0
    assert (1-mu+Q('.0000001'))*(r*s)**2*bound<1-2*ds[v0]-Q('.0001')
assert mass==Q(78888397687207421244749920636938973466837,50195268350000000000000000000000000000000)
assert margin>Q('.00000018')
assert max(peaks)<Q('1.99999975238088')
print('PASS early matrices, stated margins and exact numerator')
