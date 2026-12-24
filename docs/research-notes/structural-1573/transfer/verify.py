"""Exact mass, capacity and early scalar inequalities for the eight-layer field."""
from math import gcd
from collections import defaultdict
from pathlib import Path
from setup_data import *

if not __debug__:
    raise ValueError('run without -O')
bands=range(55,126,10)
eta=F('1e-8')
assert min(D)>3*eta and max(D)<F(1,3)
assert all(D[i]>=D[i+1]for i in range(12))
ex=[F('.297'),F('.181'),*D[2:]]
assert ex[0]-D[0]>F('.039850') and ex[1]-D[1]>F('.011460')
assert F('3.1415926')**2*F('.303964')>3>F('3.1415927')**2*F('.303963')
def det(A):
    return sum((-1)**i*x*det([r[:i]+r[i+1:]for r in A[1:]])for i,x in enumerate(A[0])) if A else 1
w=[F('.82'),F('-.18'),F('-.18')]
A=[[min(ex[i],ex[j])/len({2,i,j})-F('.0756')-F('.07')*w[i]*w[j]for j in range(3)]for i in range(3)]
assert all(det([r[:m]for r in A[:m]])>0 for m in (1,2,3))
assert 2*ex[0]+(1-ex[0]+eta)*F('.577400')<1
assert 2*ex[1]+(1+eta/F('.819'))*F('.637900')<1
assert 2*ex[2]+(1+eta/F('.85'))*F('.765700')<1
assert 1-ex[0]/2>=F('.85')
assert K==160 and len(T)==(K+1)**2
assert min(H)==0 and max(H)<10**7 and max(P)<10**6 and min(R)>-2**31 and max(R)<2**31
assert all((x>0)==(h>0) for x,h in zip(arr(G),H))
assert all(T[(K+1)*i+j]==T[(K+1)*j+i]for i in range(K+1)for j in range(K+1))
u={b:F(K*K,50000*(104**2-(154-b)**2)) for b in bands}
gt=[]
allg=set()
rset=set()
for i in range(K):
    for j in range(K):
        t=[T[(K+1)*(i+a)+j+b]for a in (0,1)for b in (0,1)]
        s=[S[i+a][j+b]for a in (0,1)for b in (0,1)]
        lo,hi=map(lambda f:round(f(s)*10**9),(min,max))
        g=G[i][j]
        assert g==G[j][i] and g>=0
        if g:
            assert not (s[0]==s[3] and s[0] in s[1:3])
            r=[round(x*10**9) for x in s]
            assert not (r[0]==r[3] and r[0] in r[1:3])
            if min(t)<=915000:assert all(x*10**6==z for x,z in zip(s,t))
            else:assert min(s)>F(".915") and min(r)>915000000
            if i+j<80:assert max(t)<915000
            if i>=j and i+j>=80:allg.add((i,j))
            if i>=j and hi>=10**9:rset.add((i,j))
        if min(i,j)>=50 and max(i,j)<154 and min(i,j)<125:
            assert min(t)>915000 and lo>10**9 and g>0
            g+=sum(u[b] for b in bands if min(i,j)<b)
        gt.append(g)
assert rset<=allg
m0=sum(arr(G))/(K*K)
mass=sum(gt)/(K*K)
assert mass==m0+F('.00016') and mass>F('1.57300827')
print('Mass',mass,float(mass),'added',mass-m0)
U=lcm(*(e.denominator for e in gt))
V=[int(g*U)for g in gt]
peaks=[]
for b in range(1,5):
    peak=F()
    for a in range(-b,b+1):
        if gcd(a,b)!=1:continue
        if a==0:
            peak=max(peak,F(max(sum(V[i*K:i*K+K])for i in range(K)),K*U))
            continue
        col=defaultdict(int);h=abs(a)
        for n,x in enumerate(V):
            if not x:continue
            i,j=divmod(n,K)
            l=b*j-a*i-max(0,a)
            for k in range(1,b+h):
                col[l+k]+=min(k,b,h,b+h-k)*x
        peak=max(peak,F(max(col.values()),K*b*h*U))
    peaks.append(peak)
peaks.append(max(gt)/5)
print('Capacity bounds by primitive height',list(map(float,peaks)))
assert max(peaks)<2
print("PASS mass, capacity and scalar checks using the three early targets")
