"""Certified integral for a dihedrally symmetric grid. Python 3, ./chords nearby."""
from fractions import Fraction as F
import subprocess,sys
def ataninv(k,n):
    return sum(F((-1)**i,(2*i+1)*k**(2*i+1)) for i in range(n))
pl=16*ataninv(5,14)-4*ataninv(239,7)
ph=16*ataninv(5,15)-4*ataninv(239,6)
assert F('9.869604401') < pl**2 < ph**2 < F('9.869604402')

def bound(filename):
    raw=open(filename,'rb').read()
    K,S,*v=map(int,raw.split())
    assert 2<=K<=256 and 1<=S<=10000000 and len(v)==K*K
    f=[v[j*K:(j+1)*K] for j in range(K)]
    assert min(v)>=0 and max(v)<=6*S
    assert f==f[::-1] and f==[list(col) for col in zip(*f)]
    mass=F(sum(v),S*K*K)
    axis=F(max(map(sum,f)),S*K)
    # For h=1,2, along h*y-x=l on the scaled square [0,K]^2.
    def cap(h):
        return F(max(sum(f[(x+l)//h][x] for x in range(K) if 0<=x+l<h*K)
               for l in range(-K,h*K+1)),S*K*h)
    caps=[axis,cap(1),cap(2)]
    assert max(caps)<=2
    result=subprocess.run(['./chords'],input=raw,capture_output=True,check=True)
    total=0
    last=0
    unit=10**22
    for row in result.stdout.splitlines():
        a,b,c,d,mm,m,p0,p,pp=map(int,row.split())
        assert b<=K and d<=K and b+d>K and c*b-a*d==1 and b>0 and d>0
        x,y=F(a,b),F(c,d)
        assert last==x and x<y<=1
        last=y
        p4=F(pp+mm-4*p-4*m+6*p0,24)
        p3=F(pp-mm-2*p+2*m,12)
        p2=F(p+m,2)-p0-p4
        p1=F(p-m,2)-p3
        val=p3*(y-x)+p4*(y*y-x*x)/2
        if x==0:
            assert p0==p1==p2==0
        else:
            val+=p0*(1/x**2-1/y**2)/2+p1*(1/x-1/y)
            z=(y-x)/(y+x)
            assert 0<z<=F(1,3)
            ell=0
            for j in reversed(range(16)):
                ell=F(2,2*j+1)+z*z*ell
            val+=p2*z*ell
            if p2>0:val+=p2*2*z**33/(33*(1-z*z))
        v=val*unit/(K**4*S**3)
        total-=(-v.numerator)//v.denominator
    assert last==1
    energy=F(total,unit)/pl**2
    print(filename,'mass =',float(mass),'T <=',float(energy),'projections',list(map(float,caps)),flush=True)
    return mass,energy
if __name__=='__main__':
    for file in sys.argv[1:]:
        bound(file)

