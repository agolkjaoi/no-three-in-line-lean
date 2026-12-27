"""Adversarial checks of the two cases and determinant packing in FOUR_POINTS.md."""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product
from math import gcd
from check_counts import norm, cross


def projective(v, p):
    t = next(x for x in v if x % p)
    return tuple(x * pow(t, -1, p) % p for x in v)


def exception_by_polynomial(v, p):
    a, b, c = sorted((x % p for x in v))
    assert c
    return not any(t % p for t in (a*(a+c), 2*a*b, b*(b+c)))


def check():
    tallies = Counter()
    rays = ((1, 0, 0), (0, 1, 0), (0, 0, 1), (1, -1, 0), (1, 0, -1), (0, 1, -1))
    for p in (3, 5, 7, 11):
        exc = {projective(v, p) for v in rays}
        for v in product(range(p), repeat=3):
            if any(v):
                assert exception_by_polynomial(v, p) == (projective(v, p) in exc)
                tallies["field normals"] += 1
        B, K = 4, 6
        for l in product(range(-K, K+1), repeat=3):
            if gcd(*l) != 1 or l < (0, 0, 0):
                continue
            h = norm(l)
            axis = next(j for j in range(3) if abs(l[j]) == h)
            leftover = [j for j in range(3) if j != axis]
            exceptional = projective(l, p) in exc
            slopes = defaultdict(dict)
            for u, v in product(range(-2*B+1, 2*B), repeat=2):
                z, rem = divmod(-u*l[leftover[0]]-v*l[leftover[1]], l[axis])
                if rem or not B <= max(abs(u), abs(v), abs(z)) < 2*B:
                    continue
                if len({u, v, z, 0}) < 4 or gcd(u, v, z) > 1:
                    continue
                r = [u, v]
                r.insert(axis, z)
                if sum(x*y*y for x, y in zip(l, r)) % p:
                    continue
                key = projective(r, p)
                chart = int(abs(u) < abs(v))
                num, den = (u, v) if chart else (v, u)
                slope = Fraction(num, den)
                bucket = slopes[key, chart]
                if slope in bucket:
                    assert tuple(-a for a in r) == bucket[slope]
                else:
                    bucket[slope] = tuple(r)
                assert not exceptional or 2*h >= p
                tallies["exceptional incidences" if exceptional else "ordinary incidences"] += 1
            if not exceptional:
                assert len({key for key, _ in slopes}) <= 2
            for bucket in slopes.values():
                order = sorted(bucket)
                for s, t in zip(order, order[1:]):
                    D = abs(cross(bucket[s], bucket[t])[axis])
                    assert D > 0 and D % (p*h) == 0
                    assert (t-s)*4*B*B >= p*h
                    tallies["adjacent pairs"] += 1
                    if h % p == 0:
                        tallies["dropped maximum divisible by prime"] += 1
    assert len(tallies) == 5 and min(tallies.values()) > 0, tallies
    print("Fixed-prime determinant checks", dict(tallies))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization.")
    check()
