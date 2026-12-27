"""Exact checks for ntl_lean_reduction_ja.md. Python 3.10+, standard library.
    python -B -S check_ntl_lean.py
    python -B -S check_ntl_lean.py extended/candidate.npz
The optional input test reads only W.npy (little endian signed 64-bit).
No geometric enclosure, asymptotic argument or Lean proof is checked here.
"""
from fractions import Fraction as F
from itertools import product
from math import gcd
from struct import unpack
from zipfile import ZipFile
import sys


def constants():
    def R(k):
        return F(1,k)+F(1,2*k**2)+F(1,6*k**3)-F(1,30*k**5)
    q0=F(314159265358979,10**14)**2/6
    q1=F(164493406,10**8)
    gamma=F(1,2*10**9)
    lo=sum(F(1,k*k) for k in range(1,9))+R(9)-R(10**9+1)
    assert lo>q1
    slack=(1-q0/(q1*(1+F(1,10**8))))/8
    assert slack>gamma
    assert max(F(39992290621767,20000000000000), F(319938318399637,160000000000000),
               F(219915393769,150000000000)) < 2-gamma
    print("F lower bound minus Q1 =", float(lo-q1), "slack >=", float(slack))
    # Four numbers from Part F are enough. No width array needed.
    A=F(872520289284,2*10**12)
    assert 2*A < F(7,8)
    gaps=[]
    for m in (282290133630,142684321059,61573245873,57316299029):
        l=F(m,10**12)
        gaps.append((A-l)/3)
        A=(2*A+l)/3
    gap=F(81,1000)
    assert max(gaps)<gap
    print("D3 bounds on a-w", [float(g) for g in gaps])
    k=F(1,10)
    t=F(1,250)
    powers=[F(1,8)-k-2*t, F(1,8)-3*t, k-gap-3*t]
    assert min(powers)>t
    print("D3 worst decay exponents", [float(x) for x in powers])
    for k in range(1,20):
        assert F(1,k*k)-R(k)+R(k+1)==F(5*k*k+5*k+1,30*k**5*(k+1)**5)
    for a,b in [(F(-2,7),F(4,5)),(F(1,5),F(8,7))]:
        for d in range(3):
            assert (b-a)*(4*((3*a+b)/4)**d+3*((a+5*b)/6)**d)/7 == (b**(d+1)-a**(d+1))/(d+1)


def counts(N,r,s):
    # Integer counts, indexed by w modulo N. Multiplicity is intentional.
    out=[0]*N
    for x,y in product(range(-r,r), range(-s,s)):
        out[(x-y)%N]+=1
    return out


def overlap():
    checked=0
    for N,r,s in product(range(1,10),range(1,9),range(1,9)):
        tab=counts(N,r,s)
        assert sum(tab)==4*r*s
        for w,c in enumerate(tab):
            assert abs(c*N-4*r*s)<=2*min(r,s)*N
            if (2*r)%N==0 or (2*s)%N==0:
                assert c*N==4*r*s
            if c: assert min(w,N-w)<=r+s
        for p in (2,3,5):
            high=counts(p*N,r,s)
            for w,c in enumerate(tab):
                assert sum(high[w::N])==c
            if (2*r)%N==0 or (2*s)%N==0:
                assert all(sum(high[w::N])*N==4*r*s for w in range(N))
        checked+=1
    print("C integer kernels",checked)


def mesh_injection():
    # A and B are integer ticks in period N. Linear coefficients are a,b.
    checked=0
    for M,N in [(5,5),(5,10),(7,21),(11,11),(13,26)]:
        for a,b in product((-4,-3,-2,-1,1,2,3,4),range(1,5)):
            if gcd(a,b)!=1: continue
            step=abs(a)*b*(N//M)
            for t,u in [(1,1),(1,(N-1)//2),((N-1)//2,1),(N//3,N//3)]:
                r,s=b*t,abs(a)*u
                big=counts(N,r+step,s+step)
                for A,B in product(range(N),repeat=2):
                    image=set()
                    good=0
                    for j in range(M):
                        x=(a*j*(N//M)+A+t)%N-t
                        y=(b*j*(N//M)+B+u)%N-u
                        if x>=t or y>=u: continue
                        good+=1
                        for h in range(step):
                            X,Y=b*x+h,a*y+h
                            assert -r-step<=X<r+step and -s-step<=Y<s+step
                            assert (X-Y-b*A+a*B)%N==0
                            image.add((X,Y))
                    assert good*step==len(image)<=big[(b*A-a*B)%N]
                    checked+=1
    print("C tilted mesh injections",checked)


def shift():
    # G=B0*M, all quantities in ticks. The half-open windows matter.
    checked=0
    for M in (7,11,17):
        B0=5
        G=M*B0
        for (a,b),Q,A in product([(0,0),(1,1),(0,1),(1,-1),(2,1)],(1,2),(2,3)):
            H=B0
            for s,T in product(range(-2,2),range(M)):
                X,Y=a*B0*T+M+s,b*B0*T+2*M+s
                U=list(product(range(A), repeat=2))
                hit={}
                for u,v in U:
                    shift=Q*(u*X-v*Y)
                    for h in range(-H,H):
                        hit[(h-shift)%G]=(u,v)
                if len(hit)*2>G:
                    for z in range(G):
                        x=next(x for x in hit if (x+z)%G in hit)
                        u1,v1=hit[x]
                        u2,v2=hit[(x+z)%G]
                        u,v=Q*(u2-u1),Q*(v2-v1)
                        assert max(abs(u),abs(v))<Q*A
                        e=(u*X-v*Y+z)%G
                        assert min(e,G-e)<=2*H
                checked+=1
            # All distinct frequency pairs are exactly uncorrelated at fixed s.
            for (u,v),(u1,v1) in product(U,repeat=2):
                dm=Q*(a*(u-u1)-b*(v-v1))
                if dm%M==0: continue
                cnt=0
                for T in range(M):
                    X,Y=a*B0*T+M+1,b*B0*T+2*M+1
                    w=Q*((u-u1)*X-(v-v1)*Y)
                    cnt+=sum((h+w+H)%G<2*H for h in range(-H,H))
                assert cnt*G==M*(2*H)**2
    print("D5 finite phase examples",checked)


def fixed_normal():
    # Fix r3=B and the three components l=(a,b,c) of the normal.
    # Count distinct r1; r2 is determined by the plane.
    checks=0
    for p,B in product((3,5,7,11),range(1,14)):
        if B%p==0: continue
        for a,b,c in product(range(-4,5),repeat=3):
            if not a%p or not b%p or not c%p or abs(a)>abs(b): continue
            d=gcd(a,b)
            mod=abs(b)//d
            xs=[]
            for x in range(-B,B+1):
                q=-c*B-a*x
                if q%b: continue
                y=q//b
                if (a*x*x+b*y*y+c*B*B)%p: continue
                xs.append(x)
            assert len(set(x%mod for x in xs))<=1
            assert len(set(x%p for x in xs))<=2
            assert len(xs)<=2*(1+2*B//(p*mod))
            checks+=1
    print("D3 fixed-normal checks",checks)


def check_widths(path):
    with ZipFile(path) as z:
        a=z.read("W.npy")
    assert a[:8]==b'\x93NUMPY\x01\x00' and b"'<i8'" in a[:128] and b"(21,)" in a[:128]
    W=unpack("<21q",a[10+int.from_bytes(a[8:10],"little"):])
    assert sorted(W,reverse=True)==list(W) and W[-1]>0
    assert 2*W[0]==872520289284
    assert [3*W[i+3]-2*W[i] for i in range(0,16,4)]==[282290133630,142684321059,61573245873,57316299029]
    I=list(range(21))
    C=[i//4 if i<16 else i-12 for i in I]
    assert all(2*W[C.index(C[i])]<=3*W[i] for i in I)
    checks=0
    for v in I:
        def discount(i,j):
            t=min(W[i],W[j])
            if C[i]!=C[j]: return max(2*t,3*min(t,W[v]))
            if C[i]!=C[v]: return 3*t
            return max(3*t,6*min(t,W[v]))
        b=[max(2*t,3*min(t,W[v])) for t in W]
        d=[discount(i,i)-b[i] for i in I]
        masks=[]
        for ids,z in [(I,b)]+[([i for i in I if C[i]==c],d) for c in range(9)]:
            for k,i in enumerate(ids):
                diff=z[i]-(z[ids[k+1]] if k+1<len(ids) else 0)
                assert diff>=0
                masks.append((diff,set(ids[:k+1])))
        assert len(masks)==42
        for i,j in product(I,repeat=2):
            assert discount(i,j)==sum(x for x,S in masks if i in S and j in S)
            checks+=1
    print("Optional W only, integer mask identities",checks)


if __name__=="__main__":
    if not __debug__: raise RuntimeError("Python asserts must be enabled")
    constants()
    overlap()
    mesh_injection()
    shift()
    fixed_normal()
    if len(sys.argv)>1: check_widths(sys.argv[1])
    print("PASS")
