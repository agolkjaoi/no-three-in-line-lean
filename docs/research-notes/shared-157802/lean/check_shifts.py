"""Small exact tests for D5. All calculations are finite integer or rational.

The tests exercise the formulas in SHIFTS.md. They do not sample the
corrected table or estimate a missing asymptotic probability.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import product
from math import gcd, lcm


def near(t, g, r):
    return (t + r) % g <= 2*r


def hit(t, g, r):
    return (t + r) % g < 2*r


def ticks():
    cases = 0
    for v, g, r in product(range(1, 6), range(1, 15), range(1, 9)):
        for d in range(-r, r+1):
            if d == 0:
                continue
            for c in range(g):
                size = sum(near(d*z+c, g, r) for z in range(-v, v))
                assert size <= 9*(F(v*r, g)+F(r, abs(d)))
                cases += 1
    print(f"PASS {cases} signed tick counts")


def witnesses(m, base, a, q, x, y, r):
    g = m * base
    options = {}
    for u, v in product(range(-a, a+1), repeat=2):
        e = q*(u*x-v*y)
        for j in range(m):
            c = (e+base*j+g//2) % g - g//2
            if abs(c) <= 2*base*r:
                options.setdefault(j, (q*u, q*v, c))
    return options


def variance(m, base, a, q, r, v, x0, y0, x, y):
    # All coefficients are in ticks. A column is half-open for the
    # variance calculation and the derived displacement is closed.
    g, h = base*m, 2*r
    assert a <= m and 0 < h <= m and abs(q)*a <= base*r
    assert (x-y) % m != 0 and q % m
    ids = list(product(range(a), repeat=2))
    freq = {i:q*(i[0]*x-i[1]*y) % m for i in ids}
    mu = F(a*a*h, m)
    fail = sparse = sq = 0
    collision = Counter()
    for z in range(-v, v):
        cols = {i:{j for j in range(m)
                   if hit(q*(i[0]*(x0+z)-i[1]*(y0+z))+base*j, g, base*r)} for i in ids}
        for i in ids:
            assert len(cols[i]) == h
            for k in ids:
                if i != k and freq[i] == freq[k]:
                    collision[i,k] += len(cols[i] & cols[k])
        for theta in range(m):
            X, Y = x0+z+base*x*theta, y0+z+base*y*theta
            row = [sum(hit(q*(b*X-i*Y)+base*j, g, base*r) for b,i in ids)
                   for j in range(m)]
            assert sum(row) == mu*m
            error = sum((val-mu)**2 for val in row)
            sq += error
            small = 2*sum(val > 0 for val in row) <= m
            if small:
                sparse += 1
                assert error >= m*mu**2
            if len(witnesses(m, base, a, q, X, Y, r)) != m:
                assert small
                fail += 1
    harmonic = sum(F(1,j) for j in range(1, 2*a+1))
    charge = 9*h*h*(F(a*v,m)+2*base*harmonic)
    for (i,k), count in collision.items():
        d = abs(i[0]-i[1]-k[0]+k[1])
        assert 0 < d <= 2*a
        assert count <= 9*h*h*(F(v,m)+F(base,d))
    for i in ids:
        assert sum(collision[i,k] for k in ids) <= charge
    assert fail*m*mu**2 <= sparse*m*mu**2 <= sq <= a*a*m*(2*v*h+charge)
    assert F(fail,2*v*m) <= F(m,a*a*h) + F(9,2*a) + F(9*base*m,a*a*v)*harmonic
    print(f"PASS mixed M={m}, A={a}, failures {fail}, minority rows {sparse} of {2*v*m}")
    return fail


def kernel(g, r, s, w):
    # Sum over residues even when the two widths are very large.
    def multiplicity(t, j):
        return (t-1-j)//g - (-t-1-j)//g
    count = sum(multiplicity(r,j)*multiplicity(s,j-w) for j in range(g))
    return F(g*count, 4*r*s)


def direct():
    for g, r, s in product(range(1,9), range(1,10), range(1,8)):
        counts = Counter((u-v) % g for u in range(-r,r) for v in range(-s,s))
        for w in range(g):
            assert kernel(g,r,s,w) == F(g*counts[w],4*r*s)
    print("PASS integer kernel against direct half-open enumeration")

def domain(m, base, a, q, d, h, t, l, x, y, length, eta=None):
    g, E = m*base, 2*q*a
    n, r = h+length+E, a*max(t,l)//base
    assert t % base == l % base == 0 and all(q % j == 0 for j in range(1,d+1))
    def inside(i,j):
        return h <= j <= i <= h+length
    s = {(i,j) for i in range(h,h+length+1) for j in range(h,i+1) if gcd(i,j)==1}
    moves = list(product(range(-E,E+1,q),repeat=2))
    zone = {(i+u,j+v) for i,j in s for u,v in moves}
    edge = {p for p in zone if not inside(*p)}
    interior = zone - edge - s
    assert len(edge) <= 6*E*(2*n+1)
    assert all(gcd(*p)>d for p in interior)
    assert d*len(interior) <= 4*n*n
    fac = (1+F(3*E,h))**2
    for sign in (1,-1):
        source = {p:kernel(g,p[0]*t,p[1]*l,p[0]*x-p[1]*sign*y) for p in s}
        images = set()
        ws = witnesses(m,base,a,q,x,y,r)
        assert len(ws) == m
        for j,(u,v,c) in ws.items():
            v *= sign
            for i,k in s:
                b,z = i+u,k+v
                assert (b,z) in zone
                assert (b*x-z*sign*y+base*j-(i*x-k*sign*y+c)) % g == 0
                images.add((b,z))
                after = kernel(g,(abs(b)+2*E)*t,(abs(z)+2*E)*l,b*x-z*sign*y+base*j)
                assert source[i,k] <= fac*after
        # Averaging can use the union of just the images actually chosen.
        for b,z in images:
            assert sum(kernel(g,(abs(b)+2*E)*t,(abs(z)+2*E)*l,b*x-z*sign*y+base*j)
                       for j in range(m)) == m
        assert sum(source.values()) <= fac*len(images) <= fac*len(zone)
        if eta is not None:
            assert 64*E <= eta*h and 64 <= eta*d
            assert fac*(len(s)+6*E*(2*n+1)+F(4*n*n,d)) <= len(s)+eta*n*n
    print(f"PASS both signs, M={m}, {len(s)} primitive, {len(edge)} boundary, "
          f"{len(interior)} interior additions")
    return len(interior)


def charges():
    # Each phase rule is paid once per sample. Multiple pieces may use it.
    cases = 0
    for width in (F(1,3), F(1)):
        for risk, good, selected in product(range(4), range(2), range(4)):
            pieces = [F(selected, 2)]*5
            budget = 5 if good else 3
            if good and sum(pieces)>budget:
                continue
            room = F(3,2)
            gap = (risk-sum(pieces))-(room-budget)
            raw = 1+gap/width
            cap = min(1,max(0,raw))
            assert (risk>room) <= cap+(1-good)
            assert cap <= max(F(0),gap+width)/width
            cases += 1
    print(f"PASS {cases} clipped residuals with shared fee")


if __name__ == "__main__":
    ticks()
    assert variance(31,3,3,2,2,4,1,-2,2,1) > 0
    variance(17,5,4,3,4,5,-10,4,0,-1)
    direct()
    assert domain(19,3,2,6,3,12,3,6,11,5,15)>0
    q = lcm(*range(1,129))
    inv = pow(q,-1,137)
    domain(137,1,4,q,128,128*8*q,3,6,7*inv,31*inv,5,F(1,2))
    charges()
