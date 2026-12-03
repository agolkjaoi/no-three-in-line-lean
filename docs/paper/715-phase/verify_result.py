"""Audit a portable proof supplement with Python 3.10+ (standard library)."""
import argparse
import csv
import hashlib
import json
import struct
from collections import Counter
from fractions import Fraction as F
from math import gcd, isqrt, prod
from pathlib import Path

SIEVE_BOUND=F(30397,50000)
RISK_UNIT=SIEVE_BOUND/(24*10**12)
THRESHOLD=F(49997,50000)
UNITS=F(249,250*10**8)
STOP_BUDGET=F(1,200000)

def capacity(u):
    largest=[F(0),F(0)]
    rows=0
    for dx in range(8):
        for dy in range(-7,8):
            if (dx==0 and dy<=0) or gcd(dx,abs(dy))!=1:continue
            h=max(dx,abs(dy));swap=abs(dy)>dx
            a,b=(dy,dx) if swap else (dx,dy)
            if a<0:a,b=-a,-b
            shift=dx%2+2*(dy%2)
            totals=[0]*4
            knots=sorted({a*j-b*i for i in range(17) for j in range(17)}) if b else range(16)
            denom=32*h*max(1,abs(b))
            for knot in knots:
                val=[0]*4
                for j in range(16):
                    if b:
                        lo,hi=sorted(((a*j-knot)*(1 if b>0 else -1),(a*(j+1)-knot)*(1 if b>0 else -1)))
                    elif j!=knot:continue
                    for i in range(16):
                        length=max(0,min(abs(b)*(i+1),hi)-max(abs(b)*i,lo)) if b else 1
                        if length:
                            cell=16*j+i if swap else 16*i+j
                            for t in range(4):val[t]+=length*u[t*256+cell]
                for t in range(4):totals[t]=max(totals[t],val[t]+val[t^shift])
            for t in range(4):
                s=t^shift
                if s>=t:continue
                cap=UNITS*totals[t]/denom
                largest[int(h>3)]=max(largest[int(h>3)],cap);rows+=1
    assert rows==144
    tail=UNITS*max(u[t*256+k]+u[s*256+k] for t in range(4) for s in range(t) for k in range(256))/16
    return largest+[tail]

def load(directory):
    units=list(map(int,(directory/'field_units.txt').read_text().split()))
    assert len(units)==1024 and 0<=min(units) and max(units)<=10**9
    rank=struct.unpack('<262144i',(directory/'full_rank.bin').read_bytes())
    assert min(rank)==-1
    for k,j in enumerate(rank):
        t,xy=divmod(k,65536);x,y=divmod(xy,256)
        coarse=t*256+16*(x//16)+y//16
        assert (units[coarse]>0)==(j>=0)
        assert j==rank[(t*256+y)*256+x]==rank[(t*256+255-x)*256+255-y]
        assert units[coarse]==units[t*256+(y//16)*16+x//16]==units[t*256+(15-x//16)*16+15-y//16]
    covered=bytearray(len(rank))
    rows=[];resolution=Counter()
    with (directory/'certificate.csv').open() as f:
        for row in csv.DictReader(f):
            phase,t,x,y,upper,s,b=map(int,[row[k] for k in ('phase','type','x','y','upper_units','split','bins')])
            assert 0<=t<4 and 0<=x<=y<256-x and rank[(t*256+x)*256+y]==phase and phase>=0
            assert upper>=0 and s in (1,2,4,8,16) and 256<=b<=16384 and 2*b%(256*s)==0
            orbit={(x,y),(y,x),(255-x,255-y),(255-y,255-x)}
            for a,c in orbit:
                k=(t*256+a)*256+c
                assert not covered[k] and rank[k]==phase
                covered[k]=1
            rows.append((upper,len(orbit)*units[t*256+16*(x//16)+y//16],len(orbit),phase))
            resolution[f'{s}x{s}, {b} bins']+=1
    assert all(bool(c)==(j>=0) for c,j in zip(covered,rank))
    assert set(rank)==set(range(-1,max(rank)+1))
    assert sum(w for _,w,_,_ in rows)==256*sum(units)
    return units,rank,rows,dict(resolution)

def mass_at(rows,factor):
    limit=int(THRESHOLD/(RISK_UNIT*factor**2))
    kept=[item for item in rows if item[0]<=limit]
    if not kept:return F(0),0,0,F(0)
    A=factor*UNITS*sum(x[1] for x in kept)/(4*256**2)
    return A,len(kept),sum(x[2] for x in kept),factor**2*RISK_UNIT*max(x[0] for x in kept)

def evaluate(directory,factor,claimed):
    units,rank,rows,resolution=load(directory)
    A,count,cells,U=mass_at(rows,factor)
    bounds=[factor*c for c in capacity(units)]
    K=F(399,200);lam=F(4,5);rho=F(1,8);d=F(19999,20000)
    assert bounds[0]<K<2 and max(bounds[1:])<lam<1-rho and U<=THRESHOLD<d
    primes=[p for p in range(3,5001,2) if all(p%k for k in range(2,isqrt(p)+1))]
    sieve_product=F(3,4)*prod(F(p*p-1,p*p) for p in primes)
    sieve_upper=F(-(-sieve_product*10**15//1),10**15)
    assert len(primes)==668 and primes[-1]==4999 and sieve_product<=sieve_upper<SIEVE_BOUND
    assert 1-d-3*F(1,10**6)>0 and d<F(39999,40000)<1
    duration=[0]*(max(rank)+1)
    for k,j in enumerate(rank):
        if j>=0:
            t,xy=divmod(k,65536);x,y=divmod(xy,256)
            duration[j]=max(duration[j],units[t*256+16*(x//16)+y//16])
    assert min(duration)>0
    T=factor*UNITS*sum(duration)
    # Empty/partly pruned phases may keep their reference time slots.
    e=(1-rho-lam)/(4*T*1024); btag=-(-2//e)
    ktag=0
    while F(16*1024,2**ktag)/e**2>=F(1,2000000):ktag+=1
    mtag=btag*ktag+3
    assert btag*e>=2 and 1-(1-d)*(mtag-1)<0
    h=(d-THRESHOLD)/4
    cap_ratio=(THRESHOLD+h/2)/(THRESHOLD+h)
    cap_block=-(-1//(1/cap_ratio-1))
    cap_order=2**25
    assert cap_block*(1/cap_ratio-1)>=1 and 26*cap_block<=cap_order
    assert F(1,2**26)+F(1,2000000)<F(1,1000000)
    # Reuse the generic loss bound (or the A-o(1) theorem). For the fixed
    # budget, choose n sufficiently large for all five per-root estimates.
    retained=(1-STOP_BUDGET)*A*(1-F(512,2**30))**2
    assert retained>claimed
    return dict(factor=str(factor),claimed=str(claimed),reference_representatives=len(rows),
        reference_cells=sum(x[2] for x in rows),reference_phases=len(duration),
        kept_representatives=count,kept_cells=cells,omitted_cells=sum(x[2] for x in rows)-cells,
        reference_mass=str(UNITS*sum(units)/1024),adopted_mass=str(A),decimal_mass=float(A),
        max_kept_angular_risk=str(U),max_kept_angular_risk_decimal=float(U),
        heavy_capacity_upper=str(bounds[0]),ordinary_capacity_upper=str(bounds[1]),tail_upper=str(bounds[2]),
        K=str(K),lambda_cap=str(lam),reference_duration=str(T),tag_moment_order=mtag,
        angular_threshold=str(THRESHOLD),sieve_bound=str(SIEVE_BOUND),sieve_primes=len(primes),
        sieve_largest_prime=primes[-1],sieve_product_upper=str(sieve_upper),
        cap_ratio=str(cap_ratio),cap_bernoulli_block=cap_block,cap_moment_order=cap_order,
        stopping_budget=str(STOP_BUDGET),
        coefficient_after_fixed_losses=str(retained),coefficient_after_fixed_losses_decimal=float(retained),
        resolution_counts=resolution)

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('directory',nargs='?',type=Path,default=Path(__file__).resolve().parent)
    a=p.parse_args();directory=a.directory
    receipt=json.loads((directory/'result.json').read_text())
    result=evaluate(directory,F(receipt['factor']),F(receipt['claimed']))
    assert receipt==result
    print(json.dumps(result,indent=2))
