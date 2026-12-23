"""Exact finite comparisons for the two designs. No numerical packages needed."""
import math, runpy
from pathlib import Path
from fractions import Fraction as Q
from collections import defaultdict
from math import isqrt,gcd
base=Path(__file__).resolve().parent
if not __debug__:raise RuntimeError("Do not disable assertions")
from hashlib import sha256
for name,expected in [('delta.dat','1ef68f35b0431914737ea5c3e677c47b16be4aed3bb2f77752e13afb5f0432e5'),('tiers.dat','258e44669da3df103e038b17b362ee0ef0f48a57dddf2f6fa5293343a7a633fa')]:
 assert sha256((base/name).read_bytes().replace(b'\r\n',b'\n')).hexdigest()==expected
data=runpy.run_path(str(base/'entropy'/'verify.py'))
g0,K,H,T,D,gamma,pi_l,pi_u,eta,corners=(data[k] for k in ('g','K','H','T','D','gamma','pi_l','pi_u','eta','corners'))
r=Q('1.0000024'); s=Q('1.000475')
assert Q('.303963')<3/pi_u**2<3/pi_l**2<Q('.303964') and pi_u**2<Q('9.87')
assert gamma*s<Q('1.001') and 3*gamma**2/pi_l**2<Q('.303965')
assert (gamma-1)*max(H)<1
u=Q('.0000387')
ds=[Q('.2825'),Q('.152'),Q('.080')]
coarse=[565,304,160]
assert ds==[Q(z,2000) for z in coarse]
late=set()
W=[]
for n,h in enumerate(H):
 i,j=divmod(n,K)
 a,b,c,d=corners(i,j)
 assert a!=d or (a!=b and a!=c)
 assert h+D[n]>=0 and abs(D[n])<=8000 and (h or not D[n])
 assert (h>0)==(g0[n]>0)
 assert H[n]==H[j*K+i] and T[i][j]==T[j][i] and D[n]==D[j*K+i]
 if min(a,b,c,d)<915000:assert D[n]<=0
 if h and i+j<80:assert max(a,b,c,d)<915000
 if h and i>=j and max(a,b,c,d)>=1250000:late.add((i,j))
 W.append(bool(h and 52<=i<=153 and 52<=j<=153 and min(a,b,c,d)>=1250000))
assert sum(W)==9880
loss=Q('.0192')
assert g0[45*K+45]>loss
trim=loss/K**2
midg=g0.copy()
midg[45*K+45]-=loss
newg=[x+u*on for x,on in zip(midg,W)]
mass=sum(newg)/K**2
print("Final mass",mass,float(mass))
assert mass>Q('1.572234')
def det(A):
 if len(A)==1:return A[0][0]
 return sum((-1)**j*x*det([row[:j]+row[j+1:] for row in A[1:]]) for j,x in enumerate(A[0]))
for i,(b,mu) in enumerate([('.605550','.28249'),('.781500','.1110'),('.889000','.05729')]):
 for k in range(1,i+2):
  assert det([[min(ds[b],ds[c])/len({b,c,i})-Q(mu) for c in range(k)] for b in range(k)])>0
 gap=1-2*ds[i]-(1-Q(mu)+eta)*(r*s)**2*Q(b)
 print('Early margin',i+1,float(gap))
 assert gap>Q('.00005')
e1,e2=Q('.285'),Q('.160')
assert 1-2*e1-(1-e1+eta)*(r*s)**2*Q('.6007')>Q('.000089')
assert 1-2*e2-(1+eta/Q('.84'))*(r*s)**2*Q('.6791')>Q('.00025')
assert (e1-ds[0])/2==Q(15,12000)
assert (e2-ds[1])*2/3==Q(64,12000)
assert (e2-ds[1])/2==Q(48,12000)
zs=list(range(1,49))+coarse
for i in zs:
 for j in zs:
  assert s*s*(Q(min(i,j),2000*(2 if i==j else 3))-Q(1,10**7))>=Q(2*min(i,j)+(i==j)*i,12000)
for z in range(49):
 alpha=1-(Q(z,1000) if z else Q(1,10**7))
 assert alpha-r*r*(Q('.999995')-Q(z,1000))>Q('0.0000001')
assert Q(1,2*10**7)>3*eta
dmax=Q(sum(max(0,max(D[i*K:i*K+K])) for i in range(K)),K*100000)
print("Maximal chord by row maxima",float(dmax))
assert Q('1.103')**2>4*Q('.303964')
assert Q('1.103')*Q(102,160)<1
assert 2*r*(s+Q('1.103')*dmax)+u<Q('2.078')
rows=(base/'strongmix.log').read_text().splitlines()[:-1]
inc=(base/'increment.log').read_text().splitlines()
slack=[]
for row,row2 in zip(rows,inc,strict=True):
 i,j,h=map(int,row.split());x,y,k=map(int,row2.split())
 assert (i,j)==(x,y)
 late.remove((i,j))
 sq=Q('.303964')*k/(160**2*128)
 assert 0<=sq<1
 a=isqrt((sq*10**18).__floor__())
 upper=Q(a+1,10**9)
 assert sq<=upper**2
 slack.append((Q(h,10**9)-Q('2.078')*u*upper,i,j))
assert not late and len(slack)==7504
gap,i,j=min(slack)
print('Local addition, residual',float(gap),i,j)
assert gap>0
def capacity(g):
 unit=math.lcm(*(v.denominator for v in g))
 gs=[int(v*unit) for v in g]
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
 assert max(peaks)<Q('2')
capacity(newg)
assert sum(midg)/K**2>Q('1.572219')
assert (base/'witness.log').read_text().splitlines()==[
 'layer=1 pivot=(52,24) B_lower=693512 R_lower=494224',
 'layer=2 pivot=(65,15) B_lower=795444 R_lower=694422',
 'layer=3 pivot=(82,5) B_lower=892453 R_lower=821845']
leaves=set()
for row in (base/'first.dat').read_text().splitlines():
 d,x,y,w=map(int,row.split())
 assert (d,x,y) not in leaves and 0<=w<=600700
 leaves.add((d,x,y))
def cover_first(d,x,y):
 if x<y or x+y>=76*d:return
 assert d<=32
 if (d,x,y) in leaves:
    leaves.remove((d,x,y))
    return
 for a in range(2):
    for b in range(2):cover_first(d*2,x*2+a,y*2+b)
for n,h in enumerate(H):
 if h:
    i,j=divmod(n,K)
    for a in range(4):
        for b in range(4):cover_first(4,4*i+a,4*j+b)
assert not leaves
assert Q('2.000119501')<sum(g0[i*K+90-i] for i in range(91))/K<Q('2.000119502')
print('PASS first-layer cover, witness values and untrimmed diagonal')
print('Comparison mass',float(sum(midg)/K**2))
assert Q('.694422')*Q('.84')/Q('.848')>Q('.6878')
assert Q('.494224')*Q('.715')/Q('.7175')>Q('.4924')
C,credit,cost,P=(data[k] for k in ('C','credit','cost','P'))
# Prior to the terminal region the exponents increase only in E1,E2.
A=cost+2*((e1-ds[0])*P[0]+(e2-ds[1])*P[1])+Q('1e-7')*(mass+trim-data['mass'])
# In the terminal region the net angular risk does not increase. Bound it by 1 for added mass.
ex=Q('1.572234')-A-(1+eta)*C+credit-(mass+trim-data['mass'])
print('Cost',float(A),'new coefficient',float(ex))
assert ex>Q('.05101535')
print("PASS exact comparisons")
