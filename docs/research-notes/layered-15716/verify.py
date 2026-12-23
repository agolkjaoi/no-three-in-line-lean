#!/usr/bin/env python3
"""Recompute the new angular and integral tests, line loads and exact arithmetic.
The old all-pivot angular inequality is an external input, not rederived here.
"""
from pathlib import Path
import sys, os, tempfile, subprocess
from hashlib import sha256
from fractions import Fraction as F
from math import gcd
from collections import defaultdict

if not __debug__:
    raise ValueError('Do not use -O')
base = Path(__file__).resolve().parent
src = base/'base/r2040000_500.dat'
data = src.read_bytes()
assert sha256(data.replace(b'\r\n', b'\n')).hexdigest() == '7edb3a11cde1d85101a68d6e3a7ca760240aa340c083fbd788352c98f86c73a0'
vals=list(map(int,data.split()))
K=160
assert vals[0]==K and len(vals)==1+K*K+(K+1)**2
H=[vals[p:p+K] for p in range(1,1+K*K,K)]
T=[vals[p:p+K+1] for p in range(1+K*K,len(vals),K+1)]
assert all(T[i][j]!=T[i+1][j+1] or T[i][j] not in (T[i+1][j],T[i][j+1])
           for i in range(K) for j in range(K))
G=F(25097652704,25097634175)
S=F(1000475,1000000)
M=G*sum(map(sum,H))/(K*K*100000)
assert M==F(1568603294,10**9)+G*F(47460,K*K*100000)
# Modified density on the coarse cells. All updates use one common denominator.

delta=(base/'delta.dat').read_bytes().replace(b'\r\n',b'\n')
assert sha256(delta).hexdigest()=='21570e9a0bff132c650cf07fc95bcacd760ab20e1685cfe25fb1ec56ab8a3461'
tab=[list(map(int,r.split())) for r in delta.strip().splitlines()]
assert len(tab)==K and all(len(row)==K for row in tab)
def added(i,j):
    return tab[i][j]
J=F(1,100000)
assert S*G<F(1001,1000) and (G-1)*max(map(max,H))<1
assert all(H[i][j]==H[j][i] for i in range(K) for j in range(K))
assert all(T[i][j]==T[j][i] for i in range(K+1) for j in range(K+1))
cut=915000
def corners(i,j):
    return [T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]]
pairs=[(i,j) for i in range(K) for j in range(K) if added(i,j)]
assert min(H[i][j] for i,j in pairs)>0
assert all(min(corners(i,j))>=cut or added(i,j)<=0 for i,j in pairs)
assert all(H[i][j]+added(i,j)>=0 for i,j in pairs)
F0=G*S/10**5
den=F0.denominator*J.denominator
v=int(F0*den); w=int(J*den)
assert F(v,den)==F0 and F(w,den)==J
H=[[v*z+w*added(i,j) for j,z in enumerate(row)] for i,row in enumerate(H)]
assert all(H[i][j]==H[j][i] for i in range(K) for j in range(K))
mass=F(sum(map(sum,H)),K*K*den)

extra=sum(added(i,j) for i,j in pairs)
print("Mass",mass,"cells",len(pairs),"total",extra)
assert mass==S*M+F(extra,10**5*K*K)

def max_line(a,b):
    if a==0: return F(max(map(sum,H)),K*den)
    col=defaultdict(int)
    for i,row in enumerate(H):
        for j,z in enumerate(row):
            # coordinates u = a*x, v=b*y. range of v-u is [C,D].
            low,high=sorted((a*i,a*(i+1)))
            for c in range(b*j-high+1,b*(j+1)-low):
                length=max(0,min(high+c,b*(j+1))-max(low+c,b*j))
                col[c]+=length*z
    return F(max(col.values()),K*den*abs(a)*b)
lines=[max(max_line(a,b) for a in range(-b,b+1) if gcd(a,b)==1) for b in range(1,5)]
lines.append(F(max(map(max,H)),5*den))
assert max(lines)<F(1999999,10**6)

print("Line maximum",max(lines))
def atan(n,m):
    return sum(F((-1)**j,(2*j+1)*n**(2*j+1)) for j in range(m))
pilo=16*atan(5,10)-4*atan(239,5)
pihi=16*atan(5,11)-4*atan(239,4)
assert 3/pihi**2>F(303963,10**6)
assert 3/pilo**2<F(303964,10**6)
assert 3*G*G/pilo**2<F(303965,10**6) and pihi**2<F(987,100)
# From the ordinary160 transcript (upstream hypothesis). This checks only rescaling.
assert 3*G*G*F(1842323432599,560000000000)/pilo**2<1
# Clip triangles parametrized by (x,y,tau) at the three thresholds.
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
cum=[F(0)]*3
for i in range(K):
    for j in range(K):
        if not H[i][j] or min(corners(i,j))>=cut:continue
        for u,v in [(1,0),(0,1)]:
            P=[(i+x,j+y,T[i+x][j+y]) for x,y in [(0,0),(u,v),(1,1)]]
            E=clip(P,lambda p:p[2]-cut)
            for k,h in enumerate([76,80,321]):
                cum[k]+=H[i][j]*area(clip(E,lambda p:p[0]+p[1]-h))
P=[(x-y)/(den*K*K) for x,y in zip(cum,[0]+cum)]
deltas=[F(x,2000) for x in (461,273,143,0)]
charge=2*sum(x*y for x,y in zip(P,deltas))
print("Tier masses floor x 1e9",*[int(x*10**9) for x in P])
print("Charge ceil x 1e9",-(-charge*10**9//1))
# Only the weaker d/3 is needed for triples with three different labels.
def rate(i,j,v):
    return min(deltas[i],deltas[j])/len({i,j,v})
def determinant(M):
    if not M:return 1
    return sum((-1)**j*a*determinant([row[:j]+row[j+1:] for row in M[1:]]) for j,a in enumerate(M[0]))
def positive(M):
    assert all(M[i][j]==M[j][i] for i in range(len(M)) for j in range(len(M)))
    assert all(determinant([row[:i] for row in M[:i]])>0 for i in range(1,len(M)+1))
eta=F(1,10**7)
for v,(lim,low) in enumerate([(699000,230400),(802750,96000),(902000,51000)]):
    low=F(low,10**6)
    positive([[rate(i,j,v)-low for i in range(v+1)] for j in range(v+1)])
    margin=1-2*deltas[v]-S**2*F(lim,10**6)*(1-low+eta)
    print("Tier",v+1,"margin floor x 1e9",int(margin*10**9))
    assert margin>F(1,10000)
assert S**2*(F(1,6000)-eta)>F(1,6000)
assert F(5,10**8)/3>F(1,10**8)
print("PASS exact matrix and triple tests",flush=True)
assert mass==F(7888708830073629015869,5019526835000000000000)>F("1.5716")
with tempfile.TemporaryDirectory() as tmp:
    for name in ('early','late'):
        out=Path(tmp)/name
        cmd=[os.getenv('CXX','g++'),'-std=c++17','-O3','-fsanitize=signed-integer-overflow','-fno-sanitize-recover=all']
        if os.environ.get('OMP','1')!='0': cmd.append('-fopenmp')
        subprocess.run(cmd+[str(base/(name+'.cpp')),'-o',str(out)],check=True)
        with src.open('rb') as f:
            p=subprocess.run([str(out)]+([str(base/"delta.dat")] if name=="late" else []),stdin=f,env={**os.environ,'OMP_NUM_THREADS':os.environ.get('OMP_NUM_THREADS','3')},check=True)
        assert p.returncode==0


print("PASS angular replay, before final scaling",mass,float(mass),flush=True)
subprocess.run([sys.executable,"-B","-S",str(base/"audit.py")],check=True)
