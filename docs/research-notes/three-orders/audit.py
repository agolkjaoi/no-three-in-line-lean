"""Check the list of certified boxes against the full support and the weight comparison.
Run python audit.py v.dat dnew.dat delta.dat [weighted.dat|strong.dat ...]"""
from pathlib import Path
from fractions import Fraction as Q
from collections import Counter
import sys
if not __debug__:raise RuntimeError("Do not use -O")
def read(path):return list(map(int,Path(path).read_text().split()))
V,D0,D1=map(read,sys.argv[1:4])
K=160
assert V[0]==K and len(V)==1+K*K+(K+1)**2 and len(D0)==len(D1)==K*K
H=V[1:1+K*K]
gamma=Q(25097652704,25097634175)
s=Q('1.000475')
r=Q('1.0000024')
a=Q('1.00010')
eta=Q('1e-8')
assert s*gamma<Q('1.001')
for i,(h,d,e) in enumerate(zip(H,D0,D1)):
    if sum(divmod(i,K))>=80:continue
    assert e<=d<=0
    assert 0<=s*gamma*h+e<=s*gamma*(h-((-d*1000)//1001))
assert Q('.68')-(1+eta/Q('.84'))*(a*r*s)**2*Q('.679100')>Q('.0001154')
delta=Q('.1523')
mu=Q('.11124')
assert (Q('.2825')/2-mu)*(delta-mu)-(delta/2-mu)**2==Q(361,400000000)
assert 1-2*delta-(1-mu+eta)*(a*r*s)**2*Q('.781500')>Q('.0000316')
for path in sys.argv[4:]:
    target={'weighted.dat':679100,'strong.dat':781500}[Path(path).name]
    leaf=set()
    for row in Path(path).read_text().splitlines():
        D,x,y,risk=map(int,row.split())
        assert 0<=risk<=target and (D,x,y) not in leaf
        leaf.add((D,x,y))
    cnt=Counter()
    def visit(D,x,y):
        if y>x or x+y+2<=76*D or x+y>=80*D:return
        assert D<=32
        cnt[D]+=1
        if (D,x,y) in leaf:leaf.remove((D,x,y));return
        for b in range(2):
            for e in range(2):visit(2*D,2*x+b,2*y+e)
    for i,h in enumerate(H):
        if h:
            x,y=divmod(i,K)
            for b in range(4):
                for e in range(4):visit(4,4*x+b,4*y+e)
    assert not leaf
    print(path,sorted(cnt.items()))
