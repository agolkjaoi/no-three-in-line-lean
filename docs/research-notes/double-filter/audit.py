"""Independent arithmetic checks. Uses the same archived angular bounds."""
from pathlib import Path
from fractions import Fraction as F
from math import gcd, isqrt, lcm

if not __debug__:raise ValueError("Run without -O")
root=Path(__file__).resolve().parent
def ints(file):
    return list(map(int,(root/file).read_text(encoding="ascii").split()))
def table(file):
    for row in (root/file).read_text(encoding="ascii").splitlines():
        yield tuple(map(int,row.split()))
K,*v=ints("../layered-15716/base/r2040000_500.dat")
assert K==160
H,T=v[:K*K],v[K*K:]
D=ints("../layered-15716/delta.dat")
Z=ints("late/mask.dat")
assert len(H)==len(D)==len(Z)==K*K and len(T)==(K+1)**2
def vertex(i,j):
    return T[(K+1)*i+j]
def clock(x,y,S):
    # Piecewise affine interpolation, with a rising diagonal.
    i,j=min(K-1,x//S),min(K-1,y//S)
    a,b=x-i*S,y-j*S
    linear=(S-max(a,b))*vertex(i,j)+min(a,b)*vertex(i+1,j+1)
    return linear+abs(a-b)*vertex(i+(a>b),j+(a<b))
def corners(i,j,S):
    return [clock(i+u,j+w,S) for u in range(2) for w in range(2)]
gamma=F(25097652704,25097634175)
r,s,a,u=map(F,('1.0000024','1.000475','1.000003','.000066'))
m=F(0)
mass0=F(0)
mass1=F(0)
mass2=F(0)
W=[]
late=set()
cells=0
for k,h in enumerate(H):
    i,j=divmod(k,K)
    t=corners(i,j,1)
    g=r*(s*gamma*h+D[k])/100000
    y=(52<=min(i,j) and max(i,j)<=153 and 1450000<=min(t)<1950000 and h>0)
    cells+=y
    W.append(a*g*(1+u*y))
    mass0+=g
    mass1+=g*(1+u*y/2)
    mass2+=W[-1]
    if not h: continue
    if max(t)>=1450000 and i>=j:late.add((i,j))
    assert i+j>=57
    if i+j<66:
        assert max(t)<915000
        m+=g*(1 if i+j<=64 else F(1,2))
mass0,mass1,mass2,m=[x/K**2 for x in (mass0,mass1,mass2,m)]
assert cells==7794
assert mass2==F(78888397687207421244749920636938973466837,50195268350000000000000000000000000000000)
m0=F('.062945365625')
assert m>=m0
print('masses',*[float(x) for x in (mass0,mass1,mass2)])
print('gain over 52 layers',float(mass2-mass0),'A mass before dilation',float(m))
# Explicit subdivision of intercepts, not summing knot contributions per cell.
assert all(x==W[(k%K)*K+k//K] for k,x in enumerate(W))
b0=lcm(*(x.denominator for x in W))
w=[int(x*b0) for x in W]
top=max((F(sum(w[j*K:(j+1)*K]),b0*K),0,1,j) for j in range(K))
for den in range(1,5):
    for num in range(-den,den+1):
        if num==0 or gcd(num,den)!=1:continue
        h=abs(num)
        for c in range(min(0,-num*K),den*K+max(0,-num*K)+1):
            # All grid crossings are at x in (1/h) times the integers.
            val=0
            for x in range(K*h):
                j=((2*x+1)*num+2*h*c)//(2*h*den)
                if 0<=j<K:val+=w[(x//h)*K+j]
            top=max(top,(F(val,den*K*h*b0),num,den,c))
assert max(W)/5<top[0]<F('1.99999975238088')
print('line peak',float(top[0]),'direction / knot or row',top[1:])
def benefit(t):
    return F(961,60000)*F('.303963')*(K*m0)**2/(66*t-57**2)
def up(y):
    return F(isqrt(y*10**9-1)+1,10**9) if y else F()
cost=1-1/a**2
assert benefit(320)>cost
slack=[]
for i,j,t,c,b,e in table('late/bounds.txt'):
    late.remove((i,j))
    assert max(corners(i,j,1))==t
    assert 2*r*(s+up(e))+u*up(b)<F('2.016')
    slack.append((benefit(i+j+2)+F(c-60,10**9)-cost-F('2.016')*u*up(b),i,j))
assert not late and len(slack)==4861 and min(slack)[0]>F('.00000018')
print('late slack before dilation',float(min(slack)[0]),min(slack)[1:])
# Independent count on both halves of the square, without truncating contributions.
saved=[F() for _ in range(4)]
count=[0]*4
rows=list(table('prefix.dat'))
ub={(i,j):q for i,j,q in rows}
assert len(ub)==len(rows)==58780
alpha=list(map(F,('.2124','.539','.727','.857')))
mu=list(map(F,('.2304','.2304','.096','.051')))
coeff=[(1-x+F('1e-8'))*(a*r*s)**2/10**6 for x in mu]
used=set()
for k,h in enumerate(H):
    i,j=divmod(k,K)
    if not h or min(corners(i,j,1))>=915000: continue
    for x in range(8*i,8*i+8):
        for y in range(8*j,8*j+8):
            ts=corners(x,y,8)
            if min(ts)>=8*915000:continue
            key=max(x,y),min(x,y)
            used.add(key)
            if max(ts)>8*915000:continue
            for shift in (2,4): # centroids of the anti-diagonal halves, times 3
                t=3*(x+y)+shift
                v=sum(t>24*q for q in (66,76,80))
                count[v]+=1
                saved[v]+=W[k]*max(0,alpha[v]-coeff[v]*ub[key])
assert used==set(ub)
assert count==[58240,90496,38272,44690]
lower=sum(saved)/(2*(K*8)**2)-(mass2-F('1.57163016'))
print('half boxes',count,'entropy exponent before o(1), no intermediate rounding',float(lower))
assert lower>F('.03312167')
print('PASS second arithmetic check')
