"""Finite certificate for the revised one-phase count.
Run python3 -B -S verify.py [--full] beside the saved tables.
"""
import os, subprocess, sys, tempfile
from hashlib import sha256
from fractions import Fraction as F
from pathlib import Path
if not __debug__:raise RuntimeError("do not use -O")
base=Path(__file__).resolve().parent
source=base.parent if (base.parent/'delta.dat').exists() else base.parent/'own'
data=source
V=(data/'v.dat').read_bytes().replace(b'\r\n',b'\n')
assert sha256(V).hexdigest()=='7edb3a11cde1d85101a68d6e3a7ca760240aa340c083fbd788352c98f86c73a0'
values=list(map(int,V.split()))
K=values[0]
assert K==160 and len(values)==1+K*K+(K+1)**2
H=values[1:1+K*K]
T=values[1+K*K:]
gamma=F(25097652704,25097634175)
def atan_den(b,m):
    return sum(F((-1)**j,(2*j+1)*b**(2*j+1)) for j in range(m))
pi_l=16*atan_den(5,10)-4*atan_den(239,5)
pi_u=16*atan_den(5,11)-4*atan_den(239,4)

D=list(map(int,(source/('delta.dat' if source==base.parent else 'c150.dat')).read_text().split()))
assert len(D)==K*K
ds=list(map(F,('.28250','.15200','.08000')))
eta=F(1,10**8)
T=[T[a:a+K+1] for a in range(0,len(T),K+1)]
def corners(i,j):
    return [T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]]
cuts=list(range(915000,1250000,20000))+[1250000]
Z=[0]*((len(cuts)-1)*K*K)
for line in (source/'tiers.dat').read_text().splitlines():
    j,x=map(int,line.split())
    assert 0<=j<len(Z) and Z[j]==0 and 1<=x<=48
    Z[j]=x

g=[]
for p,h in enumerate(H):
    x=F('1.0000024')*(F('1.000475')*gamma*h+D[p])/10**5
    g.append(x)
assert all(g[i*K+j]==g[j*K+i] and g[i*K+j]>=0 for i in range(K) for j in range(K))
mass=sum(g)/(K*K)
print('Mass',mass,float(mass))
assert mass==F(78917996678300730631630021481,50195268350000000000000000000)
def clip(poly,level):
    out=[]
    for i,P in enumerate(poly):
        Q=poly[i-1]
        a,b=level(P),level(Q)
        if (a<0)!=(b<0):
            out.append(tuple(F(a*y-b*x,a-b) for x,y in zip(P,Q)))
        if a<0:out.append(P)
    return out
def area(poly):
    return abs(sum(p[0]*poly[j-1][1]-p[1]*poly[j-1][0] for j,p in enumerate(poly)))*F(1,2)


S=[F() for _ in range(3)]
weak=F()
tiers=[23,22,21,19,18,15,14,13,11,8,5,4,3,3,3,2,0]
for n,h in enumerate(g):
    if not h:continue
    i,j=divmod(n,K)
    a0,b0,c0,d0=corners(i,j)
    assert a0!=d0 or (a0!=b0 and a0!=c0)
    lo,hi=min(corners(i,j)),max(corners(i,j))
    if lo>=1250000:
        weak+=h*F(1,10**7)
        continue
    for a,b in [(1,0),(0,1)]:
        poly=[(i+x,j+y,T[i+x][j+y]) for x,y in [(0,0),(a,b),(1,1)]]
        L=clip(poly,lambda p:p[2]-915000)
        if L:
            for k,t in enumerate([76,80,321]):
                p=h*area(clip(L,lambda p:p[0]+p[1]-t))
                S[k]+=p
        for k,(u,w) in enumerate(zip(cuts,cuts[1:])):
            if lo>=w or hi<=u:continue
            z=Z[n+k*K*K]
            assert tiers[k]<=z<=48
            weak+=h*max(F(z,1000),F(1,10**7))*(area(clip(poly,lambda p:p[2]-w))-area(clip(poly,lambda p:p[2]-u)))
        if hi>1250000:
            weak+=h*F(1,10**7)*(F(1,2)-area(clip(poly,lambda p:p[2]-1250000)))
S=[x/(K*K) for x in S]
P=[a-b for a,b in zip(S,[F()]+S)]
print('Early masses',*[float(x) for x in P])
weak=weak/(K*K)
cost=weak+2*sum(x*y for x,y in zip(P,ds))
print('Weak cost',float(weak),'total cost',float(cost))
# Prepare integer tables for the angular integral.
bands=[955000,995000,1035000,1075000,1095000,1115000,1155000,1235000,9999999]
levels=[220,190,150,130,110,80,40,20,0]
for end,k in zip(bands[:-1],levels[:-1]):
    assert k<=min(z*10 for t,z in zip(cuts,tiers) if t<end)
lines=[]
for n,h in enumerate(g):
    i,j=divmod(n,K)
    mx=max(corners(i,j))
    if mx<=915000:
        x=i+j
        c=0 if x<=74 else 2 if x==75 else 1 if x<=78 else 4 if x==79 else 3
    else:c=next(j+5 for j,t in enumerate(bands) if mx<=t)
    lines.append(f'{int(h*10**6)} {c}')
raw='\n'.join(lines)+'\n'



assert sha256(raw.encode()).hexdigest()=='4a5839ed854fe5b8632f9223ae5b02d0abf236c7cc9028f97270c7002f6b97d2'
log=(base/'integral.log').read_text().splitlines()
if '--full' in sys.argv:
    with tempfile.TemporaryDirectory() as td:
        exe=Path(td)/'integral'
        flags=['-std=c++17','-O3','-fsanitize=signed-integer-overflow','-fno-sanitize-recover=all']
        if os.getenv('OMP','1')!='0':flags.append('-fopenmp')
        subprocess.run([os.getenv('CXX','g++'),*flags,base/'integral.cpp','-o',exe],check=True)
        r=subprocess.run([exe],input=raw,text=True,stdout=subprocess.PIPE,check=True,
                         env={**os.environ,'OMP_NUM_THREADS':os.getenv('OMP_NUM_THREADS','2')})
        assert r.stdout.splitlines()==log
    print('Integer integral reproduced')
goal=F('1.572219')
assert mass>goal
U,V=map(int,[x.split()[1] for x in log[-2:]])
assert U==7009215825526877 and V==225347081430821
C=F(2*U,10**15)/pi_l**2
credit=F(2*V,10**15)/pi_u**2
exponent=goal-cost-(1+eta)*C+credit
print('Undiscounted energy upper',float(C))
print('Certified discount',float(credit))
print('Count coefficient lower',float(exponent))
assert C<F('1.4203640877') and credit>F('0.0456648660') and cost<F('.144769858')
assert exponent>F('0.05274990')
assert all(d<=0 or min(corners(*divmod(i,K)))>=915000 for i,d in enumerate(D))
trim=F('.0192')/K**2
assert g[45*K+45]>F('.0192') and mass-trim>goal
print('PASS coefficient > 0.05274990 for ceil(1.572219 n) after trimming')
