"""Independent arithmetic for the point-count claim. Python 3 standard library.
Does not reimplement either angular enclosure or prove the asymptotic lemmas.
"""
from pathlib import Path
from fractions import Fraction as Q
from hashlib import sha256
from math import gcd
from itertools import product
from collections import defaultdict
import os
os.chdir(Path(__file__).resolve().parent)
if not __debug__:raise RuntimeError("requires asserts")
src=Path(".")
original=Path("base/input")
def ints(name):
    return list(map(int,(src/name).read_text().split()))
a=ints("base/r2040000_500.dat")
K=a[0]
assert K==160
assert sha256((original/"v160.dat").read_bytes().replace(b'\r\n',b'\n')).hexdigest()=="601f729959721039814cd3906e85802f4ec5e40140bda44a66307cfc56495448"
old=list(map(int,(original/"v160.dat").read_text().split()))
for line in Path('base/r2040000_500.patch').read_text().splitlines():
    i,j,v=map(int,line.split())
    for x,y in {(i,j),(j,i)}:old[1+x*K+y]+=v
assert old==a
def arctan(p,n):
    return sum(Q((-1)**i,(2*i+1)*p**(2*i+1)) for i in range(n))
pilo=16*arctan(5,18)-4*arctan(239,7)
s=Q('1.000475')
gamma=Q(25097652704,25097634175)
rec=iter((original/"records.txt").read_text().splitlines())
maxq=Q()
total=0
for j in range(32):
    assert next(rec)==f'part {j} of 32' and next(rec)=='mass 4015621468/2560000000'
    n0=sum(20**2*(2*r+1) for r in range(j,K,32))
    d,m,b=20,2240,n0
    seen=good=0
    while b:
        assert next(rec)==f'D {d} N {m} count {b}'
        t=next(rec).split()
        ok,v,unresolved=map(int,[t[1],t[3],t[7]])
        assert b==ok+unresolved and v*303964<m*10**18
        maxq=max(maxq,Q(v,m*10**12))
        seen+=b;good+=ok
        b=4*unresolved;d*=2;m=min(m*2,32768)
    assert next(rec)==f'PASS triangles {seen} leaves {good}'
    total+=seen
assert next(rec,None) is None and total==14536936
assert maxq==Q(1842323432599,560000000000)
slack=1-3*gamma**2*maxq/pilo**2
assert slack>Q(1,10**9)
print('original records (reported scores only)',total,maxq,'slack',float(slack))
D=ints("delta.dat")
H=a[1:1+K*K]
T=a[1+K*K:]
assert len(T)==(K+1)**2 and len(H)==len(D)==K*K
sf=s*gamma
# Independently reconstruct the signs, cells, time bands and integer increments.
seed=ints("original/delta.dat")
assert sha256(Path('original/delta.dat').read_bytes().replace(b'\r\n',b'\n')).hexdigest()=='2c808e4eeeb1943b778f7610c53c90fa5fd5815428b5177aed7c71e790b0e67b'
for i,j in [(152,154),(154,152)]:
    assert H[K*i+j]==0 and seed[K*i+j]==-1
    seed[K*i+j]=0
free=[i for i in range(K) if sum(H[K*i:K*i+K])*sf+sum(seed[K*i:K*i+K])<199000*K]
print("eligible axes",min(free),max(free),len(free))
assert free==list(range(52,154))
cuts=[1000,1150,1250,1350,1450,1500,1550,1600,1650,1700,1750,1800,1850,1900,2000]
val=[0,190,140,100,80,70,60,48,30,20,14,5,0,-10,-15,-15]
d0=seed.copy()
for i,j in product(free,repeat=2):
    if H[i*K+j]:
        t=min(T[(i+u)*(K+1)+j+v] for u,v in product([0,1],repeat=2))
        d0[i*K+j]+=val[sum(t>=1000*a for a in cuts)]
assert D==d0 and sum(D)==5727096
assert sum(d!=e for d,e in zip(seed,D))==9822 and sum(D)-sum(seed)==465781
print("combined integral numerator inputs",sum(H),sum(seed),sum(D))

g=[sf.numerator*h+sf.denominator*d for h,d in zip(H,D)]
unit=sf.denominator*10**5
for i,j in product(range(K),repeat=2):
    n=K*i+j
    assert g[n]==g[j*K+i] and g[n]>=0 and (H[n]>0)==(g[n]>0)
    if D[n]>0:assert min(T[(i+u)*(K+1)+j+v] for u,v in product(range(2),repeat=2))>=915000
mass=Q(sum(g),K*K*unit)
print("mass",mass,"gain vs 1.571403580955275",float(mass-Q("1.571403580955275")))
assert mass==Q(7888708830073629015869,5019526835000000000000)>Q("1.5716")
# Sample at piecewise-constant subinterval midpoints for each integer intercept.
peaks=[]
for b in range(1,5):
    best=Q()
    for h in range(-b,b+1):
        if gcd(h,b)!=1:continue
        if h==0:
            best=max(best,Q(max(sum(g[i*K:(i+1)*K]) for i in range(K)),K*unit))
            continue
        r=abs(h)
        for c in range(min(-K*h,0)+1,K*b+max(0,-K*h)):
            v=0
            for u in range(K*r):
                j=(h*(2*u+1)+2*c*r)//(2*b*r)
                if 0<=j<K:v+=g[(u//r)*K+j]
            best=max(best,Q(v,r*b*K*unit))
    peaks.append(best)
peaks.append(Q(max(g),5*unit))
print('line maxima, last entry is tail bound',list(map(float,peaks)))
assert max(peaks)==Q(1003899821640652130143,501952683500000000000)<Q('1.999989')
z=[461,273,143]+list(range(1,49))+[Q(1,10000)]
def rate(v,i,j):return Q(min(z[i],z[j]),2000*len({v,i,j}))
# Eliminate the three leading positive definite matrices without determinant expansion.
for v in range(3):
    lower=Q([2304,960,510][v],10000)
    b=Q([699000,802750,902000][v],1000000)
    M=[[rate(v,i,j)-lower for j in range(v+1)] for i in range(v+1)]
    while M:
        assert M[0][0]>0
        M=[[M[i][j]-M[i][0]*M[0][j]/M[0][0] for j in range(1,len(M))] for i in range(1,len(M))]
    margin=1-Q(z[v],1000)-s**2*b*(1-lower+Q(1,10**7))
    assert margin>Q(1,10000)
    print('early layer',v+1,'slack',float(margin))
count=0
for v,i,j in product(range(3,52),range(51),range(51)):
    req=Q(2*min(z[i],z[j])+int(i==j)*z[i],12000)
    assert s**2*(rate(v,i,j)-Q(1,10**7))>=req
    count+=1
print('late triples',count)
# Check the only exceptional integral resonance from Appendix I, in reduced form.
r=0
for v,x,y in product(range(1,53),repeat=3):
    if len({v,x,y})!=3:continue
    f=Q(x-v,y-v)
    if abs(f)>1:continue
    i,b=f.numerator,f.denominator
    c=(b-i)*v*v-b*x*x+i*y*y
    assert c==b*(x-v)*(y-x) and 0<2*abs(c)<2*53**3+1
    r+=1
print('exceptional resonances with nonzero offset',r)
assert Q(461,2000)<Q(2,5)<Q(539,1000)
assert Q(1,50)<(Q(539,1000)-Q(2,5))/2
assert Q(1,100)<min(Q(1,50),Q(539,4000))
# A common dilation after all tier assignments. Tier 52 has a positive
# exponent 5e-8, and appears in none of the credited predecessor pairs.
delta52=Q(z[-1],2000)
eta=Q(1,10**8)
assert delta52==Q(5,10**8) and delta52/3>eta
scale=Q("1.0000024")
A=mass*scale
weak=1-2*delta52-Q("0.999995")*scale**2
print("weakest-layer slack",weak,float(weak))
assert weak>Q(1,10**7)
assert all((1-Q(k,1000))-(Q("0.999995")-Q(k,1000))*scale**2>Q(1,10**7) for k in range(1,49))
assert Q(1,10000)-(scale**2-1)>Q(1,10**7)
assert max(peaks)*scale<Q("1.999994")
print("scaled line max",max(peaks)*scale,float(max(peaks)*scale))
assert A==Q(9860909703718526490723297607,6274408543750000000000000000)>Q("1.57160784")
print("scaled mass",A,float(A),"gain",float(A-Q("1.571403580955275")))
print("PASS")
